/**
 * Consistent error handling for the marketplace.
 *
 * UI code should render `getErrorMessage(error)` — never raw exception
 * messages. Technical details are logged server-side (see `logError`).
 */

export type ErrorCode =
  | "VALIDATION_ERROR"
  | "NOT_FOUND"
  | "UNAUTHORIZED"
  | "FORBIDDEN"
  | "CONFLICT"
  | "RATE_LIMITED"
  | "PAYMENT_REQUIRED"
  | "PAYMENT_FAILED"
  | "INSUFFICIENT_STOCK"
  | "INVALID_COUPON"
  | "INTERNAL_ERROR"
  | "NETWORK_ERROR";

export interface AppErrorOptions {
  code?: ErrorCode;
  status?: number;
  /** Safe message that can be shown to users. */
  message: string;
  /** Technical detail for server logs — never rendered to users. */
  cause?: unknown;
  /** Machine-readable field -> message map for form validation. */
  fieldErrors?: Record<string, string>;
}

export class AppError extends Error {
  readonly code: ErrorCode;
  readonly status: number;
  readonly fieldErrors?: Record<string, string>;

  constructor(options: AppErrorOptions) {
    super(options.message);
    this.name = "AppError";
    this.code = options.code ?? "INTERNAL_ERROR";
    this.status = options.status ?? defaultStatusForCode(this.code);
    this.fieldErrors = options.fieldErrors;
    if (options.cause !== undefined) {
      this.cause = options.cause;
    }
  }

  toResponse() {
    return {
      error: {
        code: this.code,
        message: this.message,
        status: this.status,
        ...(this.fieldErrors ? { fieldErrors: this.fieldErrors } : {}),
      },
    };
  }
}

function defaultStatusForCode(code: ErrorCode): number {
  switch (code) {
    case "VALIDATION_ERROR":
      return 400;
    case "UNAUTHORIZED":
      return 401;
    case "FORBIDDEN":
      return 403;
    case "NOT_FOUND":
      return 404;
    case "CONFLICT":
    case "INSUFFICIENT_STOCK":
    case "INVALID_COUPON":
      return 409;
    case "RATE_LIMITED":
      return 429;
    case "PAYMENT_REQUIRED":
      return 402;
    case "PAYMENT_FAILED":
      return 402;
    default:
      return 500;
  }
}

export function isAppError(error: unknown): error is AppError {
  return error instanceof AppError;
}

/**
 * Returns a user-safe message for an unknown thrown value.
 * Raw technical errors are NEVER surfaced to users.
 */
export function getErrorMessage(error: unknown): string {
  if (isAppError(error)) {
    return error.message;
  }
  if (error instanceof Error) {
    return "Something went wrong. Please try again.";
  }
  return "Something went wrong. Please try again.";
}

export function getErrorCode(error: unknown): ErrorCode {
  if (isAppError(error)) {
    return error.code;
  }
  return "INTERNAL_ERROR";
}

export function getErrorStatus(error: unknown): number {
  if (isAppError(error)) {
    return error.status;
  }
  return 500;
}

/** Structured server-side log. Never logs secrets — sanitize payloads first. */
export function logError(context: string, error: unknown): void {
  const technical =
    error instanceof Error ? { name: error.name, message: error.message, stack: error.stack } : error;
  console.error(`[${context}]`, technical);
}

export const errorMessages = {
  generic: "Something went wrong while processing your request. Please try again.",
  unauthorized: "You need to sign in to continue.",
  forbidden: "You do not have permission to perform this action.",
  notFound: "We could not find what you were looking for.",
  insufficientStock:
    "One or more items in your cart are no longer available in the requested quantity.",
  invalidCoupon: "This coupon is invalid or has expired.",
  paymentFailed: "Your payment could not be completed. Please try again or use another method.",
  validation: "Please check your information and try again.",
} as const;
