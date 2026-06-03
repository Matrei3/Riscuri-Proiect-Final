from pydantic import BaseModel, EmailStr
from typing import Optional


class ApartmentBase(BaseModel):
    number: str
    owner_name: str
    phone: Optional[str] = None
    email: Optional[str] = None
    persons_count: int = 1


class ApartmentCreate(ApartmentBase):
    pass


class ApartmentUpdate(BaseModel):
    number: Optional[str] = None
    owner_name: Optional[str] = None
    phone: Optional[str] = None
    email: Optional[str] = None
    persons_count: Optional[int] = None


class ApartmentOut(ApartmentBase):
    id: int

    class Config:
        from_attributes = True
