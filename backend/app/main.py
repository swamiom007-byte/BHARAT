import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_router

app = FastAPI(
    title="BHARAT AI API",
    version="0.1.0",
    description="Shared API foundation for the BHARAT AI web and Android clients.",
)

web_origins = [
    origin.strip().rstrip("/")
    for origin in os.getenv(
        "BHARAT_AI_WEB_ORIGINS",
        "http://localhost:3000,http://127.0.0.1:3000",
    ).split(",")
    if origin.strip()
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=web_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["Authorization", "Content-Type"],
)

app.include_router(api_router, prefix="/api/v1")
