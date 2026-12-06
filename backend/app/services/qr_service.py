import json
from urllib.parse import parse_qs, urlparse
from bson import ObjectId
from bson.errors import InvalidId
from fastapi import HTTPException, status

from app.repositories.farm_repository import FarmRepository
from app.schemas.qr_code import QrPayloadResponse, QrResolveResponse


class QrService:
    def __init__(self, db):
        self.db = db
        self.farm_repository = FarmRepository(db)

    async def generate_qr_data(
        self, user_id: str, qr_type: str, target_id: str
    ) -> QrPayloadResponse:
        qr_type_lower = qr_type.lower().strip()

        if qr_type_lower == "farm":
            farm = await self.farm_repository.find_for_user(user_id, target_id)
            if not farm:
                # Check if it exists at all to differentiate 403 vs 404
                try:
                    raw_farm = await self.db.farms.find_one({"_id": ObjectId(target_id)})
                    if raw_farm:
                        raise HTTPException(
                            status_code=status.HTTP_403_FORBIDDEN,
                            detail="You do not have permission to generate QR for this farm",
                        )
                except (InvalidId, TypeError):
                    pass
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="Farm not found",
                )

            crop_variety = farm.get("crop_variety", "")
            variety_str = f" ({crop_variety})" if crop_variety else ""
            subtitle = f"{farm.get('crop_name', 'Crop')}{variety_str}"

            return QrPayloadResponse(
                qr_data=f"leaflens://qr?type=farm&id={target_id}",
                type="farm",
                target_id=target_id,
                title=farm.get("name", "Farm"),
                subtitle=subtitle,
                metadata={
                    "crop_name": farm.get("crop_name"),
                    "crop_variety": farm.get("crop_variety"),
                    "area": farm.get("area"),
                    "location": farm.get("location"),
                },
            )

        elif qr_type_lower == "diagnosis":
            try:
                oid = ObjectId(target_id)
            except (InvalidId, TypeError):
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Invalid diagnosis ID",
                )

            report = await self.db.diagnosis_history.find_one({"_id": oid})
            if not report:
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="Diagnosis report not found",
                )

            if str(report.get("user_id")) != user_id:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="You do not have permission to generate QR for this diagnosis report",
                )

            disease = str(report.get("disease", "Unknown disease")).replace("___", " - ").replace("_", " ")
            confidence = report.get("confidence", 0.0)
            severity = report.get("severity", "Unknown")

            return QrPayloadResponse(
                qr_data=f"leaflens://qr?type=diagnosis&id={target_id}",
                type="diagnosis",
                target_id=target_id,
                title=disease,
                subtitle=f"{severity} ({confidence:.1f}%)",
                metadata={
                    "disease": report.get("disease"),
                    "confidence": confidence,
                    "severity": severity,
                    "health_score": report.get("health_score"),
                    "filename": report.get("filename"),
                    "created_at": report.get("created_at").isoformat() if report.get("created_at") else None,
                },
            )

        else:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Unsupported QR type: {qr_type}",
            )

    def parse_qr_content(self, qr_content: str) -> tuple[str, str]:
        """Parses QR string from URI, JSON, or colon-separated formats."""
        content = qr_content.strip()

        # 1. Try URI format: leaflens://qr?type=...&id=...
        if "://" in content or content.startswith("leaflens:"):
            parsed = urlparse(content)
            qs = parse_qs(parsed.query)
            qr_type = qs.get("type", [""])[0]
            target_id = qs.get("id", [""])[0]
            if qr_type and target_id:
                return qr_type.lower(), target_id

            # Fallback path format: leaflens://qr/farm/<id>
            path_parts = [p for p in parsed.path.split("/") if p]
            if len(path_parts) >= 2:
                return path_parts[0].lower(), path_parts[1]

        # 2. Try JSON format: {"type": "farm", "id": "..."}
        if content.startswith("{") and content.endswith("}"):
            try:
                data = json.loads(content)
                qr_type = str(data.get("type", "")).lower()
                target_id = str(data.get("id") or data.get("target_id", ""))
                if qr_type and target_id:
                    return qr_type, target_id
            except Exception:
                pass

        # 3. Try format: farm:123 or diagnosis:123
        if ":" in content and not content.startswith("http"):
            parts = content.split(":", 1)
            if parts[0].lower() in ["farm", "diagnosis"]:
                return parts[0].lower(), parts[1].strip()

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unrecognized QR code format. Expected LeafLens QR code.",
        )

    async def resolve_qr_content(
        self, user_id: str, qr_content: str
    ) -> QrResolveResponse:
        qr_type, target_id = self.parse_qr_content(qr_content)

        if qr_type == "farm":
            try:
                oid = ObjectId(target_id)
            except (InvalidId, TypeError):
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Invalid farm ID format in QR code",
                )

            farm = await self.db.farms.find_one({"_id": oid})
            if not farm:
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="The farm linked to this QR code no longer exists or was deleted.",
                )

            if str(farm.get("user_id")) != user_id:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Access denied: This farm belongs to another farmer account.",
                )

            crop_variety = farm.get("crop_variety", "")
            variety_str = f" ({crop_variety})" if crop_variety else ""
            subtitle = f"{farm.get('crop_name', 'Crop')}{variety_str}"

            return QrResolveResponse(
                is_valid=True,
                type="farm",
                target_id=target_id,
                title=farm.get("name", "Farm"),
                subtitle=subtitle,
                details={
                    "id": target_id,
                    "name": farm.get("name"),
                    "location": farm.get("location"),
                    "crop_name": farm.get("crop_name"),
                    "crop_variety": farm.get("crop_variety"),
                    "area": farm.get("area"),
                    "planting_date": farm.get("planting_date"),
                    "expected_harvest_date": farm.get("expected_harvest_date"),
                    "notes": farm.get("notes"),
                    "created_at": farm.get("created_at").isoformat() if farm.get("created_at") else None,
                    "updated_at": farm.get("updated_at").isoformat() if farm.get("updated_at") else None,
                },
            )

        elif qr_type == "diagnosis":
            try:
                oid = ObjectId(target_id)
            except (InvalidId, TypeError):
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Invalid diagnosis ID format in QR code",
                )

            report = await self.db.diagnosis_history.find_one({"_id": oid})
            if not report:
                raise HTTPException(
                    status_code=status.HTTP_404_NOT_FOUND,
                    detail="The diagnosis report linked to this QR code was not found or was deleted.",
                )

            if str(report.get("user_id")) != user_id:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Access denied: This crop diagnosis belongs to another farmer account.",
                )

            disease = str(report.get("disease", "Unknown disease")).replace("___", " - ").replace("_", " ")
            confidence = report.get("confidence", 0.0)
            severity = report.get("severity", "Unknown")

            return QrResolveResponse(
                is_valid=True,
                type="diagnosis",
                target_id=target_id,
                title=disease,
                subtitle=f"{severity} ({confidence:.1f}%)",
                details={
                    "id": target_id,
                    "filename": report.get("filename"),
                    "disease": report.get("disease"),
                    "confidence": confidence,
                    "severity": severity,
                    "health_score": report.get("health_score"),
                    "created_at": report.get("created_at").isoformat() if report.get("created_at") else None,
                },
            )

        else:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Unsupported QR entity type: {qr_type}",
            )
