"""
AI Service Base Agent Implementation
Provides foundational functionality for all agents
"""
from abc import ABC, abstractmethod
from typing import Dict, Any, Optional
import logging

logger = logging.getLogger(__name__)


class BaseAgent(ABC):
    """Base class for all AI agents"""

    def __init__(self, name: str, config: Optional[Dict[str, Any]] = None):
        self.name = name
        self.config = config or {}
        self.logger = logger

    @abstractmethod
    async def process(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Process input and return output"""
        pass

    @abstractmethod
    async def validate(self, input_data: Dict[str, Any]) -> bool:
        """Validate input data"""
        pass

    async def execute(self, input_data: Dict[str, Any]) -> Dict[str, Any]:
        """Execute agent with validation"""
        if not await self.validate(input_data):
            raise ValueError(f"Invalid input for agent {self.name}")

        try:
            result = await self.process(input_data)
            return {
                "success": True,
                "agent": self.name,
                "result": result
            }
        except Exception as e:
            self.logger.error(f"Agent {self.name} failed: {str(e)}")
            return {
                "success": False,
                "agent": self.name,
                "error": str(e)
            }
