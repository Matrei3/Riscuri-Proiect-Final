from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.schemas.app_settings import AppSettingsOut, AppSettingsUpdate
from app.controllers import report_controller as ctrl
from app.controllers.auth_controller import get_current_user

router = APIRouter(prefix="/api/settings", tags=["settings"])


@router.get("", response_model=AppSettingsOut)
def get_settings(db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.get_settings(db)


@router.patch("", response_model=AppSettingsOut)
def update_settings(data: AppSettingsUpdate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.update_settings(db, data)
