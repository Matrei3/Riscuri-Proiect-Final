from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.database import engine, SessionLocal, settings
from app.models import *  # noqa – registers all models with Base
from app.database import Base
from app.controllers.auth_controller import ensure_admin_exists
from app.controllers.report_controller import get_settings
from app.utils.scheduler import start_scheduler, stop_scheduler
from app.views.auth_routes import router as auth_router
from app.views.apartment_routes import router as apartment_router
from app.views.supplier_routes import router as supplier_router
from app.views.invoice_routes import router as invoice_router
from app.views.settings_routes import router as settings_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        ensure_admin_exists(db)
        get_settings(db)
    finally:
        db.close()
    start_scheduler()
    yield
    stop_scheduler()


app = FastAPI(
    title="Gestiune Bloc API",
    description="Backend pentru aplicatia de gestiune intretinere bloc",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router)
app.include_router(apartment_router)
app.include_router(supplier_router)
app.include_router(invoice_router)
app.include_router(settings_router)


@app.get("/")
def root():
    return {"status": "ok", "app": "Gestiune Bloc API"}
