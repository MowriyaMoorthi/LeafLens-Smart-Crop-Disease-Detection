from datetime import datetime

from pydantic import BaseModel


class DiagnosisHistoryCreate(BaseModel):
    filename: str
    disease: str
    confidence: float
    severity: str
    health_score: int


class DiagnosisHistoryResponse(BaseModel):
    id: str
    filename: str
    disease: str
    confidence: float
    severity: str
    health_score: int
    created_at: datetime