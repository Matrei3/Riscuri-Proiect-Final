from sqlalchemy.orm import Session
from app.models.app_settings import AppSettings
from app.schemas.app_settings import AppSettingsUpdate


def get_settings(db: Session) -> AppSettings:
    s = db.query(AppSettings).first()
    if not s:
        s = AppSettings()
        db.add(s)
        db.commit()
        db.refresh(s)
    return s


def update_settings(db: Session, data: AppSettingsUpdate) -> AppSettings:
    s = get_settings(db)
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(s, field, value)
    db.commit()
    db.refresh(s)
    return s
