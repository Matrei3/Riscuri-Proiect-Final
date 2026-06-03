from typing import List
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from app.models.apartment import Apartment
from app.schemas.apartment import ApartmentCreate, ApartmentUpdate


def get_all(db: Session) -> List[Apartment]:
    return db.query(Apartment).order_by(Apartment.number).all()


def get_by_id(db: Session, apt_id: int) -> Apartment:
    apt = db.query(Apartment).filter(Apartment.id == apt_id).first()
    if not apt:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Apartamentul nu a fost gasit")
    return apt


def create(db: Session, data: ApartmentCreate) -> Apartment:
    existing = db.query(Apartment).filter(Apartment.number == data.number).first()
    if existing:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Numarul de apartament exista deja")
    apt = Apartment(**data.model_dump())
    db.add(apt)
    db.commit()
    db.refresh(apt)
    return apt


def update(db: Session, apt_id: int, data: ApartmentUpdate) -> Apartment:
    apt = get_by_id(db, apt_id)
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(apt, field, value)
    db.commit()
    db.refresh(apt)
    return apt


def delete(db: Session, apt_id: int):
    apt = get_by_id(db, apt_id)
    db.delete(apt)
    db.commit()


def count(db: Session) -> int:
    return db.query(Apartment).count()
