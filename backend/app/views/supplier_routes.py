from typing import List
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.schemas.supplier import SupplierCreate, SupplierUpdate, SupplierOut
from app.controllers import supplier_controller as ctrl
from app.controllers.auth_controller import get_current_user

router = APIRouter(prefix="/api/suppliers", tags=["suppliers"])


@router.get("", response_model=List[SupplierOut])
def list_suppliers(active_only: bool = Query(False), db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.get_all(db, active_only=active_only)


@router.post("", response_model=SupplierOut, status_code=201)
def create_supplier(data: SupplierCreate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.create(db, data)


@router.put("/{supplier_id}", response_model=SupplierOut)
def update_supplier(supplier_id: int, data: SupplierUpdate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.update(db, supplier_id, data)


@router.delete("/{supplier_id}", status_code=204)
def delete_supplier(supplier_id: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    ctrl.delete(db, supplier_id)
