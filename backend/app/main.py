"""FastAPI application entrypoint for AksharaPlay."""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import get_settings
from app.core.errors import register_exception_handlers
from app.modules.analytics.router import router as analytics_router
from app.modules.auth.router import router as auth_router
from app.modules.content.router import router as learning_router
from app.modules.profiles.router import router as profiles_router
from app.modules.sync.router import router as sync_router

settings = get_settings()

app = FastAPI(
    title=settings.APP_NAME,
    version="0.1.0",
    description=(
        "Backend API for AksharaPlay — an offline-first, gamified, multilingual learning MVP "
        "for children aged 5–10 (English, Tamil, Hindi). Educational support only; never medical diagnosis."
    ),
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_exception_handlers(app)

app.include_router(auth_router)
app.include_router(profiles_router)
app.include_router(learning_router)
app.include_router(analytics_router)
app.include_router(sync_router)


@app.get("/health", tags=["Health"])
def health_check() -> dict:
    return {
        "status": "ok",
        "app": settings.APP_NAME,
        "env": settings.APP_ENV,
        "languages": ["en", "ta", "hi"],
    }
