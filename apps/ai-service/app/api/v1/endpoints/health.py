"""
API V1 Endpoints - Health Check
Health check and status endpoints
"""
from fastapi import APIRouter
from typing import Dict, Any

router = APIRouter(prefix="/api/v1/health", tags=["health"])


@router.get("/status")
async def health_status() -> Dict[str, Any]:
    """
    Get service health status
    """
    return {
        "status": "healthy",
        "service": "ai-service",
        "version": "1.0.0"
    }


@router.get("/ready")
async def readiness_probe() -> Dict[str, Any]:
    """
    Readiness probe for Kubernetes
    """
    return {
        "ready": True,
        "service": "ai-service"
    }


@router.get("/live")
async def liveness_probe() -> Dict[str, Any]:
    """
    Liveness probe for Kubernetes
    """
    return {
        "alive": True,
        "service": "ai-service"
    }
