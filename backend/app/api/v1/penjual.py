from fastapi import APIRouter, Depends, HTTPException, status

from app.api.deps import require_roles
from app.core.security import UserRole
from app.db.supabase import supabase_request
from app.models.user import User
from app.schemas.product_schema import (
    ProductCreate,
    ProductResponse,
    ProductUpdate,
)


router = APIRouter(prefix="/penjual", tags=["penjual"])


@router.get("/products", response_model=list[ProductResponse])
def list_seller_products(
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    return supabase_request(
        "GET",
        "rest/v1/products",
        access_token=current_user.access_token,
        params={
            "select": "id,seller_id,name,description,price,stock",
            "seller_id": f"eq.{current_user.id}",
            "order": "created_at.desc",
        },
    )


@router.post(
    "/products",
    response_model=ProductResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_product(
    payload: ProductCreate,
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    products = supabase_request(
        "POST",
        "rest/v1/products",
        access_token=current_user.access_token,
        payload={
            **payload.model_dump(),
            "seller_id": str(current_user.id),
        },
        prefer="return=representation",
    )
    if not isinstance(products, list) or not products:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Supabase tidak mengembalikan produk yang dibuat",
        )
    return products[0]


@router.patch("/products/{product_id}", response_model=ProductResponse)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    current_user: User = Depends(require_roles(UserRole.PENJUAL)),
):
    products = supabase_request(
        "PATCH",
        "rest/v1/products",
        access_token=current_user.access_token,
        params={
            "id": f"eq.{product_id}",
            "seller_id": f"eq.{current_user.id}",
        },
        payload=payload.model_dump(exclude_unset=True),
        prefer="return=representation",
    )
    if not isinstance(products, list) or not products:
        raise HTTPException(status_code=404, detail="Produk tidak ditemukan")

    return products[0]

