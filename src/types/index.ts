/**
 * Core domain types shared across the marketplace.
 * Database-level types live in `@/types/database`.
 */

export type Role = "CUSTOMER" | "SELLER" | "ADMIN" | "SUPER_ADMIN";

export type StoreStatus = "PENDING" | "ACTIVE" | "SUSPENDED" | "CLOSED";

export type StoreVerificationStatus =
  | "UNVERIFIED"
  | "PENDING"
  | "VERIFIED"
  | "REJECTED";

export type ProductStatus =
  | "DRAFT"
  | "PENDING"
  | "ACTIVE"
  | "ARCHIVED"
  | "REJECTED";

export type ProductStockStatus = "IN_STOCK" | "LOW_STOCK" | "OUT_OF_STOCK";

export type OrderStatus =
  | "PENDING"
  | "PAYMENT_PENDING"
  | "PAID"
  | "PROCESSING"
  | "SHIPPED"
  | "OUT_FOR_DELIVERY"
  | "DELIVERED"
  | "CANCELLED"
  | "REFUNDED"
  | "RETURN_REQUESTED"
  | "RETURNED"
  | "FAILED";

export type PaymentStatus =
  | "PENDING"
  | "PROCESSING"
  | "COMPLETED"
  | "FAILED"
  | "REFUNDED"
  | "CANCELLED";

export type PaymentMethod =
  | "CARD"
  | "MOBILE_MONEY"
  | "BANK_TRANSFER"
  | "CASH_ON_DELIVERY"
  | "WALLET";

export type PaymentProvider =
  | "FLUTTERWAVE"
  | "STRIPE"
  | "PAYPAL"
  | "PAYSTACK"
  | "MANUAL";

export type InventoryMovementType =
  | "SALE"
  | "RETURN"
  | "RESTOCK"
  | "ADJUSTMENT"
  | "RESERVATION"
  | "RELEASE";

export type ReviewStatus = "PENDING" | "APPROVED" | "HIDDEN" | "REPORTED";

export type SupportTicketStatus =
  | "OPEN"
  | "IN_PROGRESS"
  | "WAITING"
  | "RESOLVED"
  | "CLOSED";

export type SupportTicketPriority = "LOW" | "MEDIUM" | "HIGH" | "URGENT";

export type SupportTicketCategory =
  | "ORDER"
  | "PAYMENT"
  | "SHIPPING"
  | "REFUND"
  | "PRODUCT"
  | "SELLER"
  | "ACCOUNT"
  | "OTHER";

export type NotificationType =
  | "ORDER"
  | "PAYMENT"
  | "SHIPPING"
  | "DELIVERY"
  | "REFUND"
  | "REVIEW"
  | "SELLER"
  | "PRODUCT"
  | "PROMOTIONAL"
  | "SECURITY"
  | "SYSTEM";

export type CouponType = "PERCENTAGE" | "FIXED";

export type PayoutStatus =
  | "PENDING"
  | "PROCESSING"
  | "PAID"
  | "FAILED"
  | "CANCELLED";

export type AiMessageRole = "USER" | "ASSISTANT" | "SYSTEM";

export type UserActivityType =
  | "PRODUCT_VIEW"
  | "SEARCH"
  | "ADD_TO_CART"
  | "WISHLIST"
  | "ORDER"
  | "REVIEW"
  | "LOGIN"
  | "LOGOUT";

export type AuditAction =
  | "CREATE"
  | "UPDATE"
  | "DELETE"
  | "APPROVE"
  | "REJECT"
  | "SUSPEND"
  | "BAN"
  | "STATUS_CHANGE"
  | "LOGIN"
  | "LOGOUT"
  | "PAYMENT"
  | "REFUND"
  | "OTHER";

export interface Money {
  amount: number;
  currency: string;
}

export interface PaginationParams {
  page: number;
  pageSize: number;
}

export interface PaginatedResult<T> {
  items: T[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
}

export type SortDirection = "asc" | "desc";

export interface Address {
  id: string;
  firstName: string;
  lastName: string;
  line1: string;
  line2?: string | null;
  city: string;
  region?: string | null;
  postalCode?: string | null;
  country: string;
  phone?: string | null;
  isDefault?: boolean;
}
