from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import os

app = FastAPI(
    title="NIBLAN AI Service",
    description="AI-powered content analysis, recommendations, and generation",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class HealthResponse(BaseModel):
    status: str
    service: str
    version: str

class ChatRequest(BaseModel):
    message: str
    context: Optional[str] = None

class ChatResponse(BaseModel):
    response: str
    confidence: float

class SummaryRequest(BaseModel):
    text: str
    max_length: Optional[int] = 200

class SummaryResponse(BaseModel):
    summary: str
    original_length: int
    summary_length: int

class QuizRequest(BaseModel):
    content: str
    num_questions: Optional[int] = 5

class QuizQuestion(BaseModel):
    question: str
    options: List[str]
    correct_answer: int

class QuizResponse(BaseModel):
    questions: List[QuizQuestion]

class EffectRequest(BaseModel):
    content_type: str
    mood: Optional[str] = "neutral"

class EffectResponse(BaseModel):
    effects: List[str]
    confidence: float

class MoodDetectionRequest(BaseModel):
    text: str

class MoodDetectionResponse(BaseModel):
    mood: str
    confidence: float

@app.get("/api/v1/health", response_model=HealthResponse)
async def health_v1():
    return HealthResponse(
        status="healthy",
        service="niblan-ai",
        version="1.0.0"
    )

@app.get("/health", response_model=HealthResponse)
async def health():
    return HealthResponse(
        status="healthy",
        service="niblan-ai",
        version="1.0.0"
    )

@app.get("/")
async def root():
    return {
        "service": "NIBLAN AI Service",
        "version": "1.0.0",
        "endpoints": [
            "/health",
            "/api/v1/chat",
            "/api/v1/summarize",
            "/api/v1/quiz",
            "/api/v1/effects",
            "/api/v1/mood",
            "/api/v1/embeddings",
            "/api/v1/search"
        ]
    }

@app.post("/api/v1/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    return ChatResponse(
        response=f"AI Response to: {request.message}",
        confidence=0.95
    )

@app.post("/api/v1/summarize", response_model=SummaryResponse)
async def summarize(request: SummaryRequest):
    summary = request.text[:request.max_length] + "..." if len(request.text) > request.max_length else request.text
    return SummaryResponse(
        summary=summary,
        original_length=len(request.text),
        summary_length=len(summary)
    )

@app.post("/api/v1/quiz", response_model=QuizResponse)
async def generate_quiz(request: QuizRequest):
    questions = []
    for i in range(request.num_questions):
        questions.append(QuizQuestion(
            question=f"Sample question {i+1} about the content?",
            options=["Option A", "Option B", "Option C", "Option D"],
            correct_answer=0
        ))
    return QuizResponse(questions=questions)

@app.post("/api/v1/effects", response_model=EffectResponse)
async def suggest_effects(request: EffectRequest):
    effects = ["reverb", "echo", "soften", "amplify"]
    return EffectResponse(
        effects=effects,
        confidence=0.88
    )

@app.post("/api/v1/mood", response_model=MoodDetectionResponse)
async def detect_mood(request: MoodDetectionRequest):
    moods = ["happy", "sad", "neutral", "excited", "calm"]
    import random
    mood = random.choice(moods)
    return MoodDetectionResponse(
        mood=mood,
        confidence=0.82
    )

@app.post("/api/v1/embeddings")
async def generate_embeddings(text: str):
    import random
    embedding = [random.random() for _ in range(128)]
    return {"embedding": embedding, "dimensions": 128}

@app.post("/api/v1/search")
async def semantic_search(query: str, top_k: Optional[int] = 5):
    return {
        "query": query,
        "results": [
            {"id": 1, "title": "Result 1", "score": 0.95},
            {"id": 2, "title": "Result 2", "score": 0.88},
        ],
        "total": top_k
    }

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8000"))
    uvicorn.run(app, host="0.0.0.0", port=port)
