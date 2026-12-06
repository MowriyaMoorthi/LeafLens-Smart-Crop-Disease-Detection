from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.api.v1.endpoints import (
    admin,
    analytics,
    auth,
    chatbot,
    crop_recommendation,
    crop_growth,
    detection,
    farms,
    forum,
    history,
    irrigation,
    nutrient,
    notifications,
    qr_code,
    treatment_cost,
    weather,
    yield_prediction,
)
from app.config.database import (
    close_mongo_connection,
    connect_to_mongo,
    ping_database,
)
from app.config.firebase import initialize_firebase
from app.config.settings import settings
from app.middleware.error_handler import setup_error_handlers


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Connect to MongoDB when the application starts
    await connect_to_mongo()

    # Initialize Firebase Admin SDK
    initialize_firebase()

    yield

    # Close MongoDB connection when the application stops
    await close_mongo_connection()


app = FastAPI(
    title="AI-Powered Smart Crop Disease Detection and Treatment Recommendation API",
    version="1.0.0",
    description=(
        "Backend API for AI-powered crop disease detection "
        "and smart farming assistance."
    ),
    lifespan=lifespan,
)

# Register CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register global exception handlers
setup_error_handlers(app)



# Serve generated files such as Grad-CAM images
UPLOADS_DIR = Path(__file__).resolve().parent.parent / "uploads"
UPLOADS_DIR.mkdir(parents=True, exist_ok=True)

app.mount(
    "/uploads",
    StaticFiles(directory=str(UPLOADS_DIR)),
    name="uploads",
)


# Authentication
app.include_router(
    auth.router,
    prefix="/api/v1/auth",
    tags=["Authentication"],
)

# Disease Detection
app.include_router(
    detection.router,
    prefix="/api/v1/detection",
    tags=["Detection"],
)

# Diagnosis History
app.include_router(
    history.router,
    prefix="/api/v1/history",
    tags=["History"],
)

# Weather & Disease Risk
app.include_router(
    weather.router,
    prefix="/api/v1/weather",
    tags=["Weather"],
)

# Smart Irrigation Recommendation
app.include_router(
    irrigation.router,
    prefix="/api/v1/irrigation",
    tags=["Irrigation"],
)

# Crop Growth Monitoring
app.include_router(
    crop_growth.router,
    prefix="/api/v1/crop-growth",
    tags=["Crop Growth Monitoring"],
)

# Location-Based Crop Recommendation
app.include_router(
    crop_recommendation.router,
    prefix="/api/v1/crop-recommendations",
    tags=["Crop Recommendations"],
)

# AI Yield Prediction (transparent baseline until a validated yield model exists)
app.include_router(
    yield_prediction.router,
    prefix="/api/v1/yield-prediction",
    tags=["Yield Prediction"],
)

# Treatment Cost Estimation
app.include_router(
    treatment_cost.router,
    prefix="/api/v1/treatment-cost",
    tags=["Treatment Cost Estimation"],
)

# Nutrient Advisory
app.include_router(
    nutrient.router,
    prefix="/api/v1/nutrient",
    tags=["Nutrient Advisory"],
)

# Crop Health Analytics
app.include_router(
    analytics.router,
    prefix="/api/v1/analytics",
    tags=["Crop Health Analytics"],
)

# Chatbot
app.include_router(
    chatbot.router,
    prefix="/api/v1/chatbot",
    tags=["Chatbot"],
)

# Farm Management
app.include_router(
    farms.router,
    prefix="/api/v1/farms",
    tags=["Farm Management"],
)

# Notifications & Alerts
app.include_router(
    notifications.router,
    prefix="/api/v1/notifications",
    tags=["Notifications & Alerts"],
)

# Community Forum
app.include_router(
    forum.router,
    prefix="/api/v1/forum",
    tags=["Community Forum"],
)

# QR Code Integration
app.include_router(
    qr_code.router,
    prefix="/api/v1/qr",
    tags=["QR Code Integration"],
)

# Admin Dashboard & Moderation
app.include_router(
    admin.router,
    prefix="/api/v1/admin",
    tags=["Admin Dashboard"],
)




@app.get("/")
async def root():
    return {
        "message": "Smart Crop Farming Assistant API is running"
    }


@app.get("/health")
async def health_check():
    database_connected = await ping_database()

    return {
        "status": "healthy",
        "database": "connected" if database_connected else "disconnected",
    }
