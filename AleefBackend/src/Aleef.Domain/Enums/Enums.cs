namespace Aleef.Domain.Enums;
public enum UserRole { User = 0, Admin = 1 }
public enum BookingStatus { Pending = 0, Confirmed = 1, Completed = 2, Cancelled = 3,
NoShow = 4 }
public enum PaymentStatus { Unpaid = 0, Paid = 1, Refunded = 2 }
public enum UrgencyLevel { Low = 0, Medium = 1, High = 2, Emergency = 3 }
public enum ChatSender { User = 0, Ai = 1 }
