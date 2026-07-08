"""
API V1 Endpoints - Agents
Endpoints for agent operations
"""
from fastapi import APIRouter, HTTPException
from typing import Dict, Any

from app.agents.agent_registry import agent_registry
from app.models.request_models import AgentRequest
from app.models.response_models import AgentResponse

router = APIRouter(prefix="/api/v1/agents", tags=["agents"])


@router.post("/execute", response_model=AgentResponse)
async def execute_agent(request: AgentRequest) -> AgentResponse:
    """
    Execute an agent with the given input
    """
    agent = agent_registry.get(request.agent_name)
    if not agent:
        raise HTTPException(status_code=404, detail=f"Agent {request.agent_name} not found")

    result = await agent.execute(request.input_data)
    return AgentResponse(
        agent=result.get("agent"),
        success=result.get("success"),
        result=result.get("result"),
        error=result.get("error")
    )


@router.get("/list")
async def list_agents() -> Dict[str, Any]:
    """
    List all available agents
    """
    return {
        "agents": agent_registry.list_agents(),
        "count": len(agent_registry.list_agents())
    }


@router.get("/{agent_name}")
async def get_agent_info(agent_name: str) -> Dict[str, Any]:
    """
    Get information about a specific agent
    """
    agent = agent_registry.get(agent_name)
    if not agent:
        raise HTTPException(status_code=404, detail=f"Agent {agent_name} not found")

    return {
        "name": agent.name,
        "config": agent.config,
        "available": True
    }
