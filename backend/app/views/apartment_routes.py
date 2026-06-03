from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.schemas.apartment import ApartmentCreate, ApartmentUpdate, ApartmentOut
from app.controllers import apartment_controller as ctrl
from app.controllers.auth_controller import get_current_user

router = APIRouter(prefix="/api/apartments", tags=["apartments"])


@router.get("", response_model=List[ApartmentOut])
def list_apartments(db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.get_all(db)


@router.post("", response_model=ApartmentOut, status_code=201)
def create_apartment(data: ApartmentCreate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.create(db, data)


@router.put("/{apt_id}", response_model=ApartmentOut)
def update_apartment(apt_id: int, data: ApartmentUpdate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.update(db, apt_id, data)


@router.delete("/{apt_id}", status_code=204)
def delete_apartment(apt_id: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    ctrl.delete(db, apt_id)
