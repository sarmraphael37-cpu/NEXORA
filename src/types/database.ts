/**
 * Database row types.
 *
 * These mirror the PostgreSQL schema defined by the migrations in
 * `supabase/migrations`. They are maintained alongside the migrations and
 * should be regenerated (or manually kept in sync) whenever the schema
 * changes. Phase B finalizes the full shape.
 */

export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export interface ProfileRow {
  id: string; // references auth.users
  email: string;
  first_name: string | null;
  last_name: string | null;
  avatar_url: string | null;
  phone: string | null;
  email_verified: boolean;
  created_at: string;
  updated_at: string;
}

export interface UserRoleRow {
  user_id: string;
  role: "CUSTOMER" | "SELLER" | "ADMIN" | "SUPER_ADMIN";
  created_at: string;
}

export interface StoreRow {
  id: string;
  owner_id: string;
  name: string;
  slug: string;
  description: string | null;
  logo_url: string | null;
  banner_url: string | null;
  status: "PENDING" | "ACTIVE" | "SUSPENDED" | "CLOSED";
  verification_status: "UNVERIFIED" | "PENDING" | "VERIFIED" | "REJECTED";
  commission_rate: number;
  currency: string;
  created_at: string;
  updated_at: string;
}

export interface CategoryRow {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  image_url: string | null;
  parent_id: string | null;
  sort_order: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface BrandRow {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  logo_url: string | null;
  website_url: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface ProductRow {
  id: string;
  store_id: string;
  category_id: string | null;
  brand_id: string | null;
  name: string;
  slug: string;
  description: string | null;
  short_description: string | null;
  price: number;
  compare_at_price: number | null;
  currency: string;
  sku: string | null;
  status: "DRAFT" | "PENDING" | "ACTIVE" | "ARCHIVED" | "REJECTED";
  stock_status: "IN_STOCK" | "LOW_STOCK" | "OUT_OF_STOCK";
  weight_kg: number | null;
  length_cm: number | null;
  width_cm: number | null;
  height_cm: number | null;
  meta_title: string | null;
  meta_description: string | null;
  seo_keywords: string[] | null;
  is_featured: boolean;
  views_count: number;
  created_at: string;
  updated_at: string;
  rejection_reason: string | null;
}

export interface ProductImageRow {
  id: string;
  product_id: string;
  url: string;
  alt_text: string | null;
  sort_order: number;
  created_at: string;
}

export interface ProductVariantRow {
  id: string;
  product_id: string;
  sku: string | null;
  attributes: Json; // e.g. { color: "Black", size: "M" }
  price: number | null;
  compare_at_price: number | null;
  quantity: number;
  weight_kg: number | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface ProductAttributeRow {
  id: string;
  product_id: string;
  name: string;
  value: string;
  is_filterable: boolean;
  is_variant: boolean;
  sort_order: number;
}

export interface CartRow {
  id: string;
  user_id: string | null;
  session_id: string | null;
  coupon_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface CartItemRow {
  id: string;
  cart_id: string;
  product_id: string;
  variant_id: string | null;
  quantity: number;
  created_at: string;
  updated_at: string;
}

export interface OrderRow {
  id: string;
  order_number: string;
  user_id: string;
  status: string;
  currency: string;
  subtotal: number;
  discount_amount: number;
  shipping_amount: number;
  tax_amount: number;
  total_amount: number;
  coupon_id: string | null;
  shipping_address: Json;
  billing_address: Json | null;
  shipping_method: string | null;
  tracking_number: string | null;
  notes: string | null;
  placed_at: string;
  updated_at: string;
}

export interface OrderItemRow {
  id: string;
  order_id: string;
  store_id: string;
  product_id: string;
  product_name: string;
  variant_id: string | null;
  variant_label: string | null;
  quantity: number;
  unit_price: number;
  line_total: number;
  commission_amount: number | null;
  seller_earnings: number | null;
  status: string;
}

export interface ReviewRow {
  id: string;
  product_id: string;
  user_id: string;
  order_item_id: string | null;
  rating: number;
  title: string | null;
  comment: string | null;
  status: "PENDING" | "APPROVED" | "HIDDEN" | "REPORTED";
  is_verified_purchase: boolean;
  created_at: string;
  updated_at: string;
}

export interface CouponRow {
  id: string;
  code: string;
  type: "PERCENTAGE" | "FIXED";
  value: number;
  min_order_amount: number | null;
  max_discount_amount: number | null;
  usage_limit: number | null;
  used_count: number;
  starts_at: string | null;
  expires_at: string | null;
  is_active: boolean;
  store_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface NotificationRow {
  id: string;
  user_id: string;
  type: string;
  title: string;
  body: string;
  data: Json | null;
  is_read: boolean;
  created_at: string;
}

export interface SupportTicketRow {
  id: string;
  user_id: string;
  subject: string;
  category: string;
  priority: string;
  status: string;
  created_at: string;
  updated_at: string;
}

export interface SupportMessageRow {
  id: string;
  ticket_id: string;
  sender_id: string;
  sender_role: string;
  body: string;
  is_staff: boolean;
  created_at: string;
}

export interface AiConversationRow {
  id: string;
  user_id: string;
  context_type: string | null;
  context_id: string | null;
  title: string | null;
  created_at: string;
  updated_at: string;
}

export interface AiMessageRow {
  id: string;
  conversation_id: string;
  role: "USER" | "ASSISTANT" | "SYSTEM";
  content: string;
  metadata: Json | null;
  created_at: string;
}

export interface SellerPayoutRow {
  id: string;
  store_id: string;
  order_id: string | null;
  gross_amount: number;
  commission_amount: number;
  seller_earnings: number;
  status: string;
  reference: string | null;
  created_at: string;
  updated_at: string;
}

export interface AuditLogRow {
  id: string;
  actor_id: string | null;
  actor_role: string | null;
  action: string;
  entity_type: string;
  entity_id: string | null;
  metadata: Json | null;
  ip_address: string | null;
  created_at: string;
}

export interface Database {
  public: {
    Tables: {
      profiles: { Row: ProfileRow; Insert: Partial<ProfileRow>; Update: Partial<ProfileRow> };
      user_roles: { Row: UserRoleRow; Insert: Partial<UserRoleRow>; Update: Partial<UserRoleRow> };
      stores: { Row: StoreRow; Insert: Partial<StoreRow>; Update: Partial<StoreRow> };
      categories: { Row: CategoryRow; Insert: Partial<CategoryRow>; Update: Partial<CategoryRow> };
      brands: { Row: BrandRow; Insert: Partial<BrandRow>; Update: Partial<BrandRow> };
      products: { Row: ProductRow; Insert: Partial<ProductRow>; Update: Partial<ProductRow> };
      product_images: { Row: ProductImageRow; Insert: Partial<ProductImageRow>; Update: Partial<ProductImageRow> };
      product_variants: { Row: ProductVariantRow; Insert: Partial<ProductVariantRow>; Update: Partial<ProductVariantRow> };
      product_attributes: { Row: ProductAttributeRow; Insert: Partial<ProductAttributeRow>; Update: Partial<ProductAttributeRow> };
      carts: { Row: CartRow; Insert: Partial<CartRow>; Update: Partial<CartRow> };
      cart_items: { Row: CartItemRow; Insert: Partial<CartItemRow>; Update: Partial<CartItemRow> };
      orders: { Row: OrderRow; Insert: Partial<OrderRow>; Update: Partial<OrderRow> };
      order_items: { Row: OrderItemRow; Insert: Partial<OrderItemRow>; Update: Partial<OrderItemRow> };
      reviews: { Row: ReviewRow; Insert: Partial<ReviewRow>; Update: Partial<ReviewRow> };
      coupons: { Row: CouponRow; Insert: Partial<CouponRow>; Update: Partial<CouponRow> };
      notifications: { Row: NotificationRow; Insert: Partial<NotificationRow>; Update: Partial<NotificationRow> };
      support_tickets: { Row: SupportTicketRow; Insert: Partial<SupportTicketRow>; Update: Partial<SupportTicketRow> };
      support_messages: { Row: SupportMessageRow; Insert: Partial<SupportMessageRow>; Update: Partial<SupportMessageRow> };
      ai_conversations: { Row: AiConversationRow; Insert: Partial<AiConversationRow>; Update: Partial<AiConversationRow> };
      ai_messages: { Row: AiMessageRow; Insert: Partial<AiMessageRow>; Update: Partial<AiMessageRow> };
      seller_payouts: { Row: SellerPayoutRow; Insert: Partial<SellerPayoutRow>; Update: Partial<SellerPayoutRow> };
      audit_logs: { Row: AuditLogRow; Insert: Partial<AuditLogRow>; Update: Partial<AuditLogRow> };
    };
    Views: Record<string, never>;
    Functions: Record<string, unknown>;
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
}
