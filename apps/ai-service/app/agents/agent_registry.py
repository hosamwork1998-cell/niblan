"""
Agent Registry - Central registry for all available agents
"""
from typing import Dict, Optional
from app.agents.base_agent import BaseAgent


class AgentRegistry:
    """Registry for managing all available agents"""

    def __init__(self):
        self._agents: Dict[str, BaseAgent] = {}

    def register(self, agent: BaseAgent) -> None:
        """Register an agent"""
        self._agents[agent.name] = agent

    def get(self, name: str) -> Optional[BaseAgent]:
        """Get agent by name"""
        return self._agents.get(name)

    def list_agents(self) -> list:
        """List all registered agents"""
        return list(self._agents.keys())

    def unregister(self, name: str) -> None:
        """Unregister an agent"""
        if name in self._agents:
            del self._agents[name]


# Global registry instance
agent_registry = AgentRegistry()
