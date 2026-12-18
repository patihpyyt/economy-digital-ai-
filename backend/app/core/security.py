from enum import Enum


class UserRole(str, Enum):
    PEMBELI = "pembeli"
    PENJUAL = "penjual"
    SUPERADMIN = "superadmin"

