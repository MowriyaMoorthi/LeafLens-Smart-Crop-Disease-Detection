from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, File, Header, HTTPException, Query, UploadFile, status

from app.services.ai_service import (
    predict_disease,
    generate_gradcam,
)
from app.services.treatment_service import get_treatment_recommendation
from app.services.disease_service import get_disease_details
from app.services.severity_service import calculate_severity
from app.services.leaf_validation_service import validate_leaf_image
from app.utils.localization import normalize_language


router = APIRouter()

UPLOAD_DIR = Path("uploads")
GRADCAM_DIR = UPLOAD_DIR / "gradcam"

UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
GRADCAM_DIR.mkdir(parents=True, exist_ok=True)

ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
MAX_FILE_SIZE = 10 * 1024 * 1024


@router.post("/upload")
async def upload_leaf_image(file: UploadFile = File(...)):
    extension = Path(file.filename or "").suffix.lower()

    if extension not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Only JPG, JPEG, PNG and WEBP images are allowed",
        )

    file_content = await file.read()

    if not file_content:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded image is empty",
        )

    if len(file_content) > MAX_FILE_SIZE:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image size must be less than 10 MB",
        )

    # ---------------------------------------------------------
    # LEAF VALIDATION
    # ---------------------------------------------------------

    is_leaf, validation_message = validate_leaf_image(
        file_content
    )

    if not is_leaf:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=validation_message,
        )

    # ---------------------------------------------------------
    # SAVE IMAGE
    # ---------------------------------------------------------

    filename = f"{uuid4().hex}{extension}"
    file_path = UPLOAD_DIR / filename

    file_path.write_bytes(file_content)

    return {
        "message": "Leaf image uploaded successfully",
        "filename": filename,
        "size": len(file_content),
        "status": "uploaded",
    }


@router.post("/predict")
async def predict_leaf_disease(
    file: UploadFile = File(...),
    lang: str | None = Query(default=None, description="Preferred language (en, ta, hi)"),
    accept_language: str | None = Header(default=None, alias="Accept-Language"),
):
    effective_lang = normalize_language(lang or accept_language)
    extension = Path(
        file.filename or ""
    ).suffix.lower()

    if extension not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Only JPG, JPEG, PNG and WEBP images are allowed",
        )

    file_content = await file.read()

    if not file_content:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded image is empty",
        )

    if len(file_content) > MAX_FILE_SIZE:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image size must be less than 10 MB",
        )

    # ---------------------------------------------------------
    # ADVANCED FEATURE 1:
    # LEAF / NON-LEAF VALIDATION
    # ---------------------------------------------------------

    is_leaf, validation_message = validate_leaf_image(
        file_content
    )

    if not is_leaf:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=validation_message,
        )

    # ---------------------------------------------------------
    # SAVE ORIGINAL IMAGE
    # ---------------------------------------------------------

    filename = f"{uuid4().hex}{extension}"
    file_path = UPLOAD_DIR / filename

    file_path.write_bytes(file_content)

    # Grad-CAM filename
    gradcam_filename = (
        f"{Path(filename).stem}_gradcam.jpg"
    )

    gradcam_path = (
        GRADCAM_DIR / gradcam_filename
    )

    try:
        # -----------------------------------------------------
        # AI DISEASE PREDICTION
        # -----------------------------------------------------

        prediction = predict_disease(
            str(file_path)
        )

        # -----------------------------------------------------
        # ADVANCED FEATURE 2:
        # GRAD-CAM EXPLAINABLE AI
        # -----------------------------------------------------

        gradcam = generate_gradcam(
            str(file_path),
            str(gradcam_path),
            prediction["class_index"],
        )

        # -----------------------------------------------------
        # TREATMENT
        # -----------------------------------------------------

        treatment = get_treatment_recommendation(
            prediction["disease"],
            lang=effective_lang,
        )

        # -----------------------------------------------------
        # DISEASE DETAILS
        # -----------------------------------------------------

        disease_details = get_disease_details(
            prediction["disease"],
            lang=effective_lang,
        )

        # -----------------------------------------------------
        # SEVERITY
        # -----------------------------------------------------

        severity = calculate_severity(
            prediction["disease"],
            prediction["confidence"],
        )

    except Exception as exc:

        file_path.unlink(
            missing_ok=True
        )

        gradcam_path.unlink(
            missing_ok=True
        )

        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"AI prediction failed: {exc}",
        ) from exc

    # ---------------------------------------------------------
    # RESPONSE
    # ---------------------------------------------------------

    return {
        "message": "Disease prediction completed",

        "filename": filename,

        "validation": {
            "is_leaf": True,
            "message": validation_message,
        },

        "prediction": prediction,

        "gradcam": {
            "enabled": True,
            "filename": gradcam_filename,
            "layer": gradcam["gradcam_layer"],
            "feature_map_shape": gradcam[
                "feature_map_shape"
            ],
            "heatmap_generated": gradcam[
                "heatmap_generated"
            ],
        },

        "treatment": treatment,

        "severity": severity,

        "disease_details": disease_details,
    }