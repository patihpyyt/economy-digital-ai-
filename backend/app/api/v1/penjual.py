from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import require_roles
from app.core.security import UserRole
from app.db.database import get_db
from app.models.product import Product
from app.models.user import User
from app.schemas.product_schema import (
    ProductCreate,
    ProductResponse,
    ProductUpdate,
)


router = APIRouter(prefix="/penjual", tags=["penjual"])


@router.get("/products", response_model=list[ProductResponse])
def list_seller_products(
    db: Session = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    return (
        db.query(Product)
        .filter(Product.seller_id == current_user.id)
        .all()
    )


@router.post(
    "/products",
    response_model=ProductResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_product(
    payload: ProductCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    product = Product(seller_id=current_user.id, **payload.model_dump())
    db.add(product)
    db.commit()
    db.refresh(product)
    return product


@router.patch("/products/{product_id}", response_model=ProductResponse)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    product = db.get(Product, product_id)
    if product is None or product.seller_id != current_user.id:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(product, field, value)
    db.commit()
    db.refresh(product)
    return product

