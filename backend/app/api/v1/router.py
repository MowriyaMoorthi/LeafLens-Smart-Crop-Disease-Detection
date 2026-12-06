from fastapi import APIRouter
from app.api.v1.endpoints import auth
from app.api.v1.endpoints import detection
from app.api.v1.endpoints import farms
from app.api.v1.endpoints import history
from app.api.v1.endpoints import irrigation
from app.api.v1.endpoints import weather


api_router = APIRouter()


api_router.include_router(
    auth.router,
    prefix="/auth",
    tags=["Authentication"],
)


api_router.include_router(
    detection.router,
    prefix="/detection",
    tags=["Disease Detection"],
)


api_router.include_router(
    history.router,
    prefix="/history",
    tags=["History"],
)

api_router.include_router(
    weather.router,
    prefix="/weather",
    tags=["Weather"],
)

api_router.include_router(
    irrigation.router,
    prefix="/irrigation",
    tags=["Irrigation"],
)

api_router.include_router(
    farms.router,
    prefix="/farms",
    tags=["Farm Management"],
)