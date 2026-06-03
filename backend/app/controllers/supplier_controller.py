from typing import List
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from app.models.supplier import Supplier
from app.schemas.supplier import SupplierCreate, SupplierUpdate


def get_all(db: Session, active_only: bool = False) -> List[Supplier]:
    q = db.query(Supplier)
    if active_only:
        q = q.filter(Supplier.active == True)
    return q.order_by(Supplier.name).all()


def get_by_id(db: Session, supplier_id: int) -> Supplier:
    s = db.query(Supplier).filter(Supplier.id == supplier_id).first()
    if not s:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Furnizorul nu a fost gasit")
    return s


def create(db: Session, data: SupplierCreate) -> Supplier:
    s = Supplier(**data.model_dump())
    db.add(s)
    db.commit()
    db.refresh(s)
    return s


def update(db: Session, supplier_id: int, data: SupplierUpdate) -> Supplier:
    s = get_by_id(db, supplier_id)
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(s, field, value)
    db.commit()
    db.refresh(s)
    return s


def delete(db: Session, supplier_id: int):
    s = get_by_id(db, supplier_id)
    db.delete(s)
    db.commit()


def total_active_monthly(db: Session) -> float:
    suppliers = get_all(db, active_only=True)
    return sum(s.monthly_amount for s in suppliers)
