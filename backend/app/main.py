from fastapi import FastAPI
from backend.app.routers import search, auth, catalogue


# Initialize the main FastAPI application.
app = FastAPI(title="MarketExplorer", version="0.1.0")


# Register each module's API endpoints.
app.include_router(search.router)
app.include_router(auth.router)
app.include_router(catalogue.router)


# Basic endpoint to confirm that the backend is running.
@app.get("/")
def root():
    return {"message": "MarketExplorer API is running"}