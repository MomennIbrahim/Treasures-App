// DO NOT EDIT. This is code generated via package:easy_localization/generate.dart

// ignore_for_file: prefer_single_quotes, avoid_renaming_method_parameters, constant_identifier_names

import 'dart:ui';

import 'package:easy_localization/easy_localization.dart' show AssetLoader;

class CodegenLoader extends AssetLoader{
  const CodegenLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    return Future.value(mapLocales[locale.toString()]);
  }

  static const Map<String,dynamic> _en = {
  "general": {
    "add_to_cart": "Add to cart",
    "search_hint": "Search for perfumery or fragrances...",
    "search_no_results": "No search results",
    "undo": "Undo",
    "show_details": "Show Details",
    "product_added_to_cart": "Product added to cart, Press to go to cart",
    "out_of_stock": "Out of stock",
    "available": "Available",
    "retry": "Retry",
    "login_required_title": "Login Required",
    "login_required_message": "You must be logged in to access this page",
    "cancel": "Cancel",
    "hide": "Hide",
    "not_available": "Not Available",
    "sale": "Sale",
    "only_few_left": "Only a Few Left!",
    "egp": "EGP",
    "login_or_create_an_acount": "Login or create an account",
    "continuee": "Continue",
    "hi": "Hi"
  },
  "layout": {
    "home": "Home",
    "collections": "Collections",
    "cart": "Cart",
    "me": "Me",
    "let_koko_choose": "Let KOKO choose your perfume, Koko will ask you to recommend the best for you.",
    "shop": "Shop",
    "press_back_again_to_exit": "Press back again to exit"
  },
  "home": {
    "a_better_mood_starts_with_konooz": "A Better Mood Starts With KONOOZ",
    "exclusive_offers": "Exclusive Offers 🔥",
    "currently_trending": "Currently Trending",
    "best_selling": "Best Selling",
    "new_arrival": "New Arrival",
    "packages": "Packages",
    "products_included": "Products Included",
    "explore": "Explore",
    "view_all": "View All"
  },
  "collections": {
    "featured_collections": "FEATURED COLLECTIONS",
    "featured_collections_description": "Discover the fragrance everyone's talking about - bold, unique, and made to be your signature scent.",
    "collections_all": "All perfumes",
    "no_perfumes_found": "No perfumes found for this collection"
  },
  "filters": {
    "title": "Filters and Sorting",
    "sort_by": "Sort By",
    "sort_default": "Default",
    "sort_rating_desc": "Highest Rated",
    "sort_rating_asc": "Lowest Rated",
    "discount": "Discount",
    "any": "Any",
    "discount_from": "Discount {}% or more",
    "apply": "Apply",
    "reset": "Reset"
  },
  "me": {
    "personal_data": "Personal Data",
    "orders": "Orders",
    "favorites": "Favorites",
    "faq": "FAQ",
    "community": "Community",
    "settings": "Settings",
    "help_hint": "Fell free to Ask, We Ready to Help",
    "logout": "Logout",
    "delivery_addresses": "Delivery Addresses",
    "hi": "Hi",
    "change_password": "Change Password"
  },
  "personal_data": {
    "name": "Name",
    "email": "Email",
    "phone": "Phone number",
    "phone_hint": "Phone number can't be changed",
    "save": "Save changes",
    "addresses": "Addresses",
    "add_address": "Add address",
    "no_addresses": "No addresses yet",
    "address_title": "Title (e.g. Home)",
    "city": "City",
    "area": "Area",
    "street": "Street",
    "building": "Building / Apartment",
    "required": "This field is required",
    "invalid_email": "Invalid email address",
    "profile_updated": "Your data has been updated",
    "address_added": "Address added",
    "address_deleted": "Address deleted",
    "delete_title": "Delete address",
    "delete_message": "Are you sure you want to delete this address?",
    "delete_confirm": "Delete",
    "default": "Default",
    "confirm_location": "Confirm location",
    "default_updated": "Default address updated",
    "current_pass": "Current password",
    "account_deleted": "Your account has been deleted",
    "password_changed": "Password changed",
    "new_password": "New password",
    "password_min": "Password must be at least 8 characters",
    "confirm_password": "Confirm password",
    "password_mismatch": "Passwords do not match",
    "from_gallery": "Choose from gallery",
    "from_camera": "Take a photo",
    "image_too_large": "Image is larger than 4 MB",
    "image_pick_failed": "Couldn't pick the image. Check camera and photos permissions",
    "points": "Points"
  },
  "product_details": {
    "longevity": "Longevity",
    "sillage": "Sillage",
    "description": "Description",
    "how_to_use": "How To Use",
    "details": "Details",
    "reviews": "Reviews",
    "no_reviews": "No reviews yet",
    "similar_products": "Similar Products",
    "notes": "Notes",
    "base_notes": "Base Notes",
    "heart_notes": "Heart Notes",
    "top_notes": "Top Notes",
    "menu_price": "Menu price: {} EGP"
  },
  "promotion": {
    "percentage": "Discount {}%",
    "bundle": "Package price {} {}",
    "buy_x_get_y": "Buy {} and get {} free",
    "included_products": "Included Products",
    "gifts": "Gifts",
    "badge": "Promotion"
  },
  "cart": {
    "proceed_to_buy": "Proceed to Buy",
    "items": "Items",
    "summary_order": "Summary Order",
    "coast": "Coast",
    "shipping": "Shipping",
    "tax": "Tax",
    "discount": "Discount",
    "total": "Total",
    "empty_cart": "Your shopping cart is currently empty, You can start browsing products to add items to your cart",
    "out_of_stock_notice": "One of your items is out of stock. Remove it to continue.",
    "promo_have_code": "Have a promo code?",
    "promo_hint": "Enter code",
    "promo_apply": "Apply",
    "promo_empty": "Please enter a code",
    "promo_applied": "Code applied"
  },
  "errors": {
    "errors_timeout": "Connection timed out. Please try again.",
    "errors_no_internet": "No internet connection. Please check your connection.",
    "errors_unexpected": "An unexpected error occurred. Please try again.",
    "errors_internal_server_error": "Internal server error. Please try again later.",
    "invalid_otp": "The code is incorrect or has expired",
    "too_many_requests": "Too many attempts, please try again later",
    "invalid_phone": "The phone number is invalid",
    "sms_failed": "Couldn't send the message, please try again",
    "unauthorized": "You don't have permission",
    "already_exists": "This data already exists",
    "not_found": "Not found",
    "session_expired": "Session expired",
    "request_cancelled": "The request was cancelled.",
    "bad_certificate": "Couldn't establish a secure connection. Please try again later.",
    "cache_error": "A problem occurred with the saved data."
  },
  "validation": {
    "please_enter_phone": "Please enter phone",
    "invalid_phone": "Your phone is not valid"
  },
  "settings": {
    "title": "Settings",
    "change_language": "Change Language",
    "logout": "Logout",
    "delete_account": "Delete Account"
  },
  "dialogs": {
    "cancel": "Cancel",
    "confirm": "Confirm",
    "change_language": {
      "title": "Change Language",
      "message": "Changing the language will restart the app. Do you want to continue?",
      "confirm": "Confirm"
    },
    "logout": {
      "title": "Logout",
      "message": "Are you sure you want to log out?",
      "confirm": "Logout"
    },
    "delete_account": {
      "title": "Delete Account",
      "message": "Your account and all your data will be permanently deleted. This action cannot be undone.",
      "confirm": "Delete Permanently"
    }
  },
  "checkout": {
    "checkout": "Checkout",
    "payment_method": "Payment Method",
    "delivery_address": "Delivery Address",
    "cash_on_delivery": "Cash on Delivery",
    "pay_when_your_order_arrives": "Pay when your order arrives",
    "pay_securely_with_your_card": "Pay securely with your card",
    "credit_debit_card": "Credit / Debit Card",
    "place_order": "Place Order",
    "change_address": "Change Address",
    "order_placed_successfully": "Order Placed Successfully",
    "order_placed_message": "Your order #{0} has been placed successfully.",
    "track_order": "Track Order",
    "continue_shopping": "Continue Shopping",
    "phone_title": "Phone number",
    "phone_hint": "We need it so the courier can reach you",
    "phone_save": "Save number",
    "phone_required": "Please add your phone number first"
  },
  "auth": {
    "get_started": "Get Started Now With ",
    "welcome_back_to_knooz": "Welcome Back To",
    "login_in_to_continue_shopping": "Login in to continue shopping",
    "app_name": "Knooz!",
    "subtitle": "Discover the best fragrances",
    "phone_number": "Phone Number",
    "make_sure_whatsapp_available": "Make sure that WhatsApp is available on this number.",
    "phone_hint": "01x xxxxxxxx",
    "login": "Login",
    "or_login_with": "Or Login with",
    "dont_have_and_account": "Don't have an account? Create one",
    "already_have_an_account": "Already have an account? Login",
    "phone_required": "Please enter your phone number",
    "phone_invalid": "Invalid phone number",
    "phone_unavailable": "We are currently in the testing phase; please contact the app owner to obtain a registration number.",
    "otp_title_normal": "Enter OTP to ",
    "otp_title_action": "Verify ",
    "otp_subtitle": "Your Phone Number 🔒",
    "otp_description": "A one-time password (OTP) has been sent to your phone number",
    "full_name": "Full Name",
    "full_name_hint": "ex: User Name",
    "password": "Password"
  },
  "community": {
    "app_bar_title": "Our Community",
    "header_title": "Join Our Community",
    "header_subtitle": "Follow us on social media\nto get all the latest updates first",
    "facebook": {
      "title": "Facebook",
      "subtitle": "Follow our page for the latest news"
    },
    "instagram": {
      "title": "Instagram",
      "subtitle": "Check out our photos and daily stories"
    },
    "whatsapp": {
      "title": "WhatsApp",
      "subtitle": "Contact us directly"
    },
    "tiktok": {
      "title": "TikTok",
      "subtitle": "Watch our videos"
    }
  },
  "faq": {
    "app_bar_title": "FAQ",
    "header_title": "How can we help?",
    "header_subtitle": "Browse the frequently asked questions, or contact us for more help",
    "q1": {
      "question": "How do I create an account?",
      "answer": "Write the answer here..."
    },
    "q2": {
      "question": "How do I track my order?",
      "answer": "Write the answer here..."
    },
    "q3": {
      "question": "What payment methods are available?",
      "answer": "Write the answer here..."
    },
    "q4": {
      "question": "How do I contact support?",
      "answer": "Write the answer here..."
    },
    "q5": {
      "question": "How do I return a product?",
      "answer": "Write the answer here..."
    },
    "q6": {
      "question": "Do you deliver to all governorates?",
      "answer": "Write the answer here..."
    }
  },
  "orders": {
    "title": "Your Orders",
    "search_hint": "Search on all orders",
    "filter_last_30_days": "Last 30 Days",
    "filter_last_3_months": "Last 3 Months",
    "history_last_30_days": "History last 30 days",
    "history_last_3_months": "History last 3 months",
    "history_year": "History {}",
    "empty": "You have no orders yet",
    "order_number": "Order ID: #{}",
    "more_items": "+{} more",
    "status_pending": "Order has been placed",
    "status_confirmed": "Order confirmed",
    "status_shipped": "Out for delivery",
    "status_delivered": "Delivered",
    "status_cancelled": "Cancelled",
    "cancel_order": "Cancel order",
    "cancel_order_title": "Cancel this order?",
    "cancel_order_body": "This action can't be undone.",
    "cancel_order_keep": "Keep order",
    "cancel_order_confirm": "Yes, cancel",
    "cancelled_success": "Your order has been cancelled."
  },
  "order_details": {
    "order_details": "Order details",
    "order_date": "Order date",
    "add_review": "Add Review",
    "rate_product": "Rate this product",
    "please_choose_rating": "Please choose a rating",
    "submitted_thank_you": "Review submitted, thank you",
    "could_not_submit_try_again": "Could not send the review, try again",
    "write_review_optional": "Write your review (optional)",
    "submit_review": "Submit review"
  },
  "refund": {
    "title": "Refund requests",
    "request": "Request a refund",
    "sheet_title": "Request a refund",
    "remaining": "Refundable amount: {} EGP",
    "mode_amount": "Amount on order",
    "mode_items": "Items",
    "pick_items": "Choose items to return",
    "estimated": "Estimated total: {} EGP",
    "estimate_exceeds": "Selected items exceed the refundable amount ({} EGP)",
    "select_one": "Select at least one item",
    "amount_label": "Refund amount (EGP)",
    "amount_required": "Enter the amount",
    "amount_invalid": "Amount must be between 1 and {}",
    "reason_label": "Reason for the refund",
    "reason_required": "Please write the reason",
    "submit": "Submit request",
    "submitted": "Your refund request was sent.",
    "scope_order": "Amount on the order",
    "badge": "Refund",
    "status_requested": "Under review",
    "status_approved": "Approved",
    "status_rejected": "Rejected",
    "status_refunded": "Refunded",
    "note_label": "Note from support"
  },
  "spin": {
    "title": "Spin To Win",
    "spin_button": "Spin the Wheel",
    "spinning": "Spinning...",
    "last_result": "Last result",
    "result_title": "🎉 Result",
    "you_won": "Congrats! You won: {}",
    "better_luck": "Better luck next time!",
    "ok": "OK",
    "free_spin": "Free Spin",
    "event_banner": "Spin to Win Event is live! Spin the wheel for a chance to win exciting prizes. Don't miss out!"
  },
  "perfume_match": {
    "title": "Find your perfume",
    "intro_title": "Let Koko choose your perfume",
    "intro_subtitle": "Answer a few quick questions and we'll pick the perfumes that suit you best from our collection.",
    "start": "Start",
    "step_of": "Question {} of {}",
    "choose_up_to": "Choose up to {}",
    "optional": "Optional",
    "next": "Next",
    "back": "Back",
    "skip": "Skip",
    "see_result": "Show my match",
    "loading_title": "Koko is picking for you…",
    "loading_subtitle": "This may take a few seconds",
    "result_title": "Your best matches",
    "best_match": "Best match",
    "also_for_you": "Also for you",
    "why_for_you": "Why it suits you",
    "longevity": "Longevity",
    "sillage": "Sillage",
    "from_price": "From {} EGP",
    "view_product": "View",
    "add_to_cart": "Add to cart",
    "added_to_cart": "Added to cart",
    "out_of_stock": "Out of stock",
    "empty_title": "No perfume matches right now",
    "empty_subtitle": "Try changing your choices and we'll look again.",
    "start_over": "Start over",
    "retry": "Retry",
    "error_title": "Something went wrong"
  },
  "onboarding": {
    "brand": "KNOOZ",
    "skip": "Skip",
    "next": "Next",
    "get_started": "Get Started",
    "slide1_title": "Discover *Perfumes* You'll Love",
    "slide1_subtitle": "Hand-picked fragrances for every mood and every moment.",
    "slide2_title": "Let *Koko* Choose For You",
    "slide2_subtitle": "Answer a few quick questions and our AI picks your perfect match.",
    "slide3_title": "Your Signature *Scent* Starts Here",
    "slide3_subtitle": "Trending picks, exclusive offers and packages, all in one place."
  }
};
static const Map<String,dynamic> _ar = {
  "general": {
    "add_to_cart": "اضافة الى السلة",
    "search_hint": "ابحث عن عطر...",
    "search_no_results": "لا توجد نتائج بحث",
    "undo": "الغاء",
    "show_details": "اظهار التفاصيل",
    "product_added_to_cart": "تمت إضافة المنتج إلى عربة التسوق، اضغط للانتقال إلى العربة",
    "out_of_stock": "نفذ",
    "available": "متوفر",
    "retry": "اعادة المحاولة",
    "login_required_title": "تسجيل الدخول مطلوب",
    "login_required_message": "يجب عليك تسجيل الدخول للوصول لهذه الصفحة",
    "cancel": "الغاء",
    "hide": "اغلق",
    "not_available": "غير متاح الان",
    "sale": "خصم",
    "only_few_left": "متبقي قطع قليلة!",
    "egp": "ج.م",
    "login_or_create_an_acount": "تسجيل الدخول أو إنشاء حساب",
    "continuee": "استمرار",
    "hi": "مرحبا"
  },
  "layout": {
    "home": "الرئيسية",
    "collections": "الفئات",
    "cart": "السلة",
    "me": "أنا",
    "let_koko_choose": "دَع كوكو تختار لك عطرك؛ فهي ستطلب منك ما يساعدها على اقتراح الأنسب لك.",
    "shop": "المتجر",
    "press_back_again_to_exit": "اضغط رجوع مرة أخرى للخروج"
  },
  "home": {
    "a_better_mood_starts_with_konooz": "مزاج أفضل يبدأ مع كنوز",
    "exclusive_offers": "عروض حصرية 🔥",
    "currently_trending": "الأكثر رواجًا حاليًا",
    "best_selling": "الأكثر مبيعًا",
    "new_arrival": "وصل حديثًا",
    "packages": "الباقات",
    "products_included": "المنتجات المضافة",
    "explore": "اكتشف",
    "view_all": "عرض الكل"
  },
  "collections": {
    "featured_collections": "مجموعات مميزة",
    "featured_collections_description": "اكتشف العطر الذي يتحدث عنه الجميع - جريء، مميز، ومصمم ليكون عطرك المميز.",
    "collections_all": "كل المنتجات",
    "no_perfumes_found": "لا يوجد عطور في هذه الفئه"
  },
  "filters": {
    "title": "تصفية وترتيب",
    "sort_by": "ترتيب حسب",
    "sort_default": "الافتراضي",
    "sort_rating_desc": "الأعلى تقييماً",
    "sort_rating_asc": "الأقل تقييماً",
    "discount": "الخصم",
    "any": "الكل",
    "discount_from": "خصم {}% أو أكثر",
    "apply": "تطبيق",
    "reset": "إعادة ضبط"
  },
  "me": {
    "personal_data": "بيانات شخصية",
    "orders": "الطلبات",
    "favorites": "المفضلة",
    "faq": "الأسئلة الشائعة",
    "community": "المجتمع",
    "settings": "الإعدادات",
    "help_hint": "لا تتردد في السؤال، نحن مستعدون لمساعدتك",
    "logout": "تسجيل الخروج",
    "delivery_addresses": "عناوين التوصيل",
    "hi": "مرحبا",
    "change_password": "تغيير كلمة المرور",
    "account_deleted": "تم حذف الحساب بنجاح",
    "password_changed": "تم تغيير كلمة المرور بنجاح",
    "new_password": "كلمة المرور الجديدة",
    "password_min": "يجب ان تكون كلمة المرور 8 احرف على الاقل",
    "confirm_password": "تاكيد كلمة المرور",
    "password_mismatch": "كلمة المرور غير صحيحة"
  },
  "personal_data": {
    "name": "الاسم",
    "email": "البريد الإلكتروني",
    "phone": "رقم الهاتف",
    "phone_hint": "لا يمكن تغيير رقم الهاتف",
    "save": "حفظ التغييرات",
    "addresses": "العناوين",
    "add_address": "إضافة عنوان",
    "no_addresses": "لا توجد عناوين بعد",
    "address_title": "اسم العنوان (مثال: المنزل)",
    "city": "المدينة",
    "area": "المنطقة",
    "street": "الشارع",
    "building": "المبنى / الشقة",
    "required": "هذا الحقل مطلوب",
    "invalid_email": "البريد الإلكتروني غير صحيح",
    "profile_updated": "تم تحديث بياناتك",
    "address_added": "تمت إضافة العنوان",
    "address_deleted": "تم حذف العنوان",
    "delete_title": "حذف العنوان",
    "delete_message": "هل أنت متأكد من حذف هذا العنوان؟",
    "delete_confirm": "حذف",
    "default": "الأفتراضي",
    "confirm_location": "تأكيد العنوان",
    "default_updated": "تم تحديث عنوانك الافتراضي",
    "current_pass": "كلمة المرور الحالية",
    "from_gallery": "اختيار من المعرض",
    "from_camera": "التقاط صورة",
    "image_too_large": "حجم الصورة أكبر من 4 ميغابايت",
    "image_pick_failed": "تعذّر اختيار الصورة، تأكد من صلاحيات الكاميرا والصور",
    "points": "نقاط"
  },
  "product_details": {
    "longevity": "الثبات",
    "sillage": "الفوحان",
    "description": "الوصف",
    "how_to_use": "طريقة الأستخدام",
    "notes": "المكونات",
    "details": "التفاصيل",
    "reviews": "التقييمات",
    "no_reviews": "لا توجد تقييمات",
    "similar_products": "منتجات مشابهة",
    "top_notes": "المكونات العليا",
    "heart_notes": "قلب العطر",
    "base_notes": "المكونات الأساسية",
    "menu_price": "سعر القائمة: {} جنيه"
  },
  "promotion": {
    "percentage": "خصم {}%",
    "bundle": "سعر الباقة {} {}",
    "buy_x_get_y": "اشترِ {} واحصل على {} هدية",
    "included_products": "المنتجات المشمولة",
    "gifts": "الهدايا",
    "badge": "عرض ترويجي"
  },
  "cart": {
    "proceed_to_buy": "المتابعة للشراء",
    "items": "المنتجات",
    "summary_order": "ملخص الطلب",
    "coast": "السعر",
    "shipping": "الشحن",
    "tax": "الضريبة",
    "discount": "الخصم",
    "total": "الأجمالي",
    "empty_cart": "عربة التسوق الخاصة بك فارغة حالياً. يمكنك البدء بتصفح المنتجات لإضافة عناصر إلى العربة.",
    "out_of_stock_notice": "فيه منتج غير متاح في السلة، احذفه عشان تكمّل الشراء",
    "promo_have_code": "عندك كود خصم؟",
    "promo_hint": "أدخل الكود",
    "promo_apply": "تطبيق",
    "promo_empty": "من فضلك أدخل الكود",
    "promo_applied": "تم تطبيق الكود"
  },
  "errors": {
    "errors_timeout": "انتهت مهلة الاتصال. حاول مرة أخرى.",
    "errors_no_internet": "لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك.",
    "errors_unexpected": "حدث خطأ غير متوقع. حاول مرة أخرى.",
    "errors_internal_server_error": "حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.",
    "invalid_otp": "الكود غير صحيح أو منتهي",
    "too_many_requests": "محاولات كتير، حاول بعد شوية",
    "invalid_phone": "رقم الهاتف غير صحيح",
    "sms_failed": "تعذر إرسال الرسالة، حاول مرة أخرى",
    "unauthorized": "ليس لديك صلاحية",
    "already_exists": "هذه البيانات موجودة بالفعل",
    "not_found": "غير موجود",
    "session_expired": "انتهت صلاحية الجلسة",
    "request_cancelled": "تم إلغاء الطلب.",
    "bad_certificate": "تعذّر إنشاء اتصال آمن، حاول مرة أخرى لاحقًا.",
    "cache_error": "حدثت مشكلة في البيانات المحفوظة."
  },
  "validation": {
    "please_enter_phone": "من فضلك ادخل رقم الهاتف",
    "invalid_phone": "رقم الهاتف غير صحيح"
  },
  "settings": {
    "title": "الإعدادات",
    "change_language": "تغيير اللغة",
    "logout": "تسجيل الخروج",
    "delete_account": "حذف الحساب"
  },
  "dialogs": {
    "cancel": "إلغاء",
    "confirm": "موافق",
    "change_language": {
      "title": "تغيير اللغة",
      "message": "تغيير اللغة سيؤدي لإعادة فتح التطبيق، هل تريد المتابعة؟",
      "confirm": "موافق"
    },
    "logout": {
      "title": "تسجيل الخروج",
      "message": "هل أنت متأكد من رغبتك في تسجيل الخروج؟",
      "confirm": "تسجيل الخروج"
    },
    "delete_account": {
      "title": "حذف الحساب",
      "message": "سيتم حذف حسابك وكل بياناتك بشكل نهائي ولا يمكن التراجع عن هذا الإجراء.",
      "confirm": "حذف الحساب"
    }
  },
  "checkout": {
    "checkout": "الدفع",
    "payment_method": "طريقة الدفع",
    "delivery_address": "عنوان التوصيل",
    "cash_on_delivery": "الدفع عند الاستلام",
    "pay_when_your_order_arrives": "ادفع عند وصول طلبك",
    "pay_securely_with_your_card": "ادفع بأمان باستخدام بطاقتك",
    "credit_debit_card": "بطاقة ائتمان / بطاقة خصم",
    "place_order": "تأكيد الطلب",
    "change_address": "تغيير العنوان",
    "order_placed_successfully": "تم تأكيد طلبك بنجاح",
    "order_placed_message": "تم تأكيد طلبك رقم #{0} بنجاح.",
    "track_order": "تتبع الطلب",
    "continue_shopping": "متابعة التسوق",
    "phone_title": "رقم الموبايل",
    "phone_hint": "محتاجينه عشان المندوب يتواصل معاك",
    "phone_save": "حفظ الرقم",
    "phone_required": "ضيف رقم موبايلك الأول"
  },
  "auth": {
    "get_started": "ابدأ الآن مع ",
    "welcome_back_to_knooz": "مرحبا بك مرة اخرى في",
    "login_in_to_continue_shopping": "تسجيل الدخول لمتابعة التسوق",
    "app_name": "كنوز!",
    "subtitle": "اكتشف أفضل العطور",
    "phone_number": "رقم الهاتف",
    "make_sure_whatsapp_available": "تأكد من وجود واتساب علي هذا الرقم",
    "phone_hint": "01x xxxxxxxx",
    "login": "تسجيل الدخول",
    "or_login_with": "أو سجل الدخول باستخدام",
    "dont_have_and_account": "ليس لديك حساب؟ أنشئ حسابًا",
    "already_have_an_account": "هل لديك حساب بالفعل؟ سجّل الدخول",
    "phone_required": "من فضلك أدخل رقم الهاتف",
    "phone_invalid": "رقم الهاتف غير صحيح",
    "phone_unavailable": "نحن في فترة الاختبار توجه الي صاحب التطبيق لاتاحة رقم للتسجيل",
    "otp_title_normal": "أدخل رمز التحقق ",
    "otp_title_action": "للتأكيد ",
    "otp_subtitle": "على رقم هاتفك 🔒",
    "otp_description": "تم إرسال رمز تحقق لمرة واحدة (OTP) إلى رقم هاتفك",
    "full_name": "اسم المستخدم",
    "full_name_hint": "مثال: اسم المستخدم",
    "password": "كلمة المرور"
  },
  "community": {
    "app_bar_title": "مجتمعنا",
    "header_title": "انضم لمجتمعنا",
    "header_subtitle": "تابعنا على منصات التواصل الاجتماعي\nعشان توصلك كل الجديد أول بأول",
    "facebook": {
      "title": "فيسبوك",
      "subtitle": "تابع صفحتنا وشارك بآخر الأخبار"
    },
    "instagram": {
      "title": "انستجرام",
      "subtitle": "شوف صورنا وقصصنا اليومية"
    },
    "whatsapp": {
      "title": "واتساب",
      "subtitle": "تواصل معانا مباشرة"
    },
    "tiktok": {
      "title": "تيك توك",
      "subtitle": "شوف الفيديوهات بتاعتنا"
    }
  },
  "faq": {
    "app_bar_title": "الأسئلة الشائعة",
    "header_title": "إزاي نقدر نساعدك؟",
    "header_subtitle": "دور في الأسئلة الشائعة، ولو محتاج مساعدة أكتر تواصل معانا",
    "q1": {
      "question": "إزاي أعمل حساب؟",
      "answer": "اكتب الإجابة هنا..."
    },
    "q2": {
      "question": "إزاي أتابع طلبي؟",
      "answer": "اكتب الإجابة هنا..."
    },
    "q3": {
      "question": "طرق الدفع المتاحة إيه؟",
      "answer": "اكتب الإجابة هنا..."
    },
    "q4": {
      "question": "إزاي أتواصل مع الدعم؟",
      "answer": "اكتب الإجابة هنا..."
    },
    "q5": {
      "question": "إزاي أرجع منتج؟",
      "answer": "اكتب الإجابة هنا..."
    },
    "q6": {
      "question": "هل التوصيل بيوصل لكل المحافظات؟",
      "answer": "اكتب الإجابة هنا..."
    }
  },
  "orders": {
    "title": "طلباتك",
    "search_hint": "ابحث في كل الطلبات",
    "filter_last_30_days": "آخر 30 يوم",
    "filter_last_3_months": "آخر 3 شهور",
    "history_last_30_days": "السجل لآخر 30 يوم",
    "history_last_3_months": "السجل لآخر 3 شهور",
    "history_year": "سجل {}",
    "empty": "لسه معندكش طلبات",
    "order_number": "طلب رقم #{}",
    "more_items": "+{} كمان",
    "status_pending": "تم استلام طلبك",
    "status_confirmed": "تم تأكيد الطلب",
    "status_shipped": "في الطريق إليك",
    "status_delivered": "تم التوصيل",
    "status_cancelled": "تم الإلغاء",
    "cancel_order": "إلغاء الطلب",
    "cancel_order_title": "إلغاء الطلب؟",
    "cancel_order_body": "لا يمكن التراجع عن هذا الإجراء.",
    "cancel_order_keep": "الاحتفاظ بالطلب",
    "cancel_order_confirm": "نعم، إلغاء",
    "cancelled_success": "تم إلغاء طلبك."
  },
  "order_details": {
    "order_details": "تفاصيل الطلب",
    "order_date": "تاريخ الطلب",
    "add_review": "اضافة مراجعة",
    "rate_product": "قيّم المنتج",
    "please_choose_rating": "من فضلك اختار التقييم",
    "submitted_thank_you": "تم إرسال تقييمك، شكرًا لك",
    "could_not_submit_try_again": "تعذّر إرسال التقييم، حاول مرة أخرى",
    "write_review_optional": "اكتب رأيك في المنتج (اختياري)",
    "submit_review": "إرسال التقييم"
  },
  "refund": {
    "title": "طلبات الإرجاع",
    "request": "طلب إرجاع",
    "sheet_title": "طلب إرجاع",
    "remaining": "المبلغ القابل للإرجاع: {} ج.م",
    "mode_amount": "مبلغ على الطلب",
    "mode_items": "منتجات",
    "pick_items": "اختر المنتجات المراد إرجاعها",
    "estimated": "الإجمالي التقديري: {} ج.م",
    "estimate_exceeds": "المنتجات المختارة أكبر من المبلغ القابل للإرجاع ({} ج.م)",
    "select_one": "اختر منتجًا واحدًا على الأقل",
    "amount_label": "مبلغ الإرجاع (ج.م)",
    "amount_required": "أدخل المبلغ",
    "amount_invalid": "المبلغ لازم يكون بين 1 و {}",
    "reason_label": "سبب الإرجاع",
    "reason_required": "من فضلك اكتب السبب",
    "submit": "إرسال الطلب",
    "submitted": "تم إرسال طلب الإرجاع.",
    "scope_order": "مبلغ على الطلب",
    "badge": "إرجاع",
    "status_requested": "قيد المراجعة",
    "status_approved": "تم القبول",
    "status_rejected": "مرفوض",
    "status_refunded": "تم الاسترداد",
    "note_label": "ملاحظة من الدعم"
  },
  "spin": {
    "title": "لف واكسب",
    "spin_button": "لف العجلة",
    "spinning": "بتلف...",
    "last_result": "آخر نتيجة",
    "result_title": "🎉 النتيجة",
    "you_won": "مبروك! كسبت: {}",
    "better_luck": "حظ أوفر المرة الجاية!",
    "ok": "تمام",
    "free_spin": "لفة مجانية",
    "event_banner": "إيفنت لف واكسب بدأ! لف العجلة واكسب جوايز مفاجأة، متفوتش الفرصة!"
  },
  "perfume_match": {
    "title": "اختار عطرك",
    "intro_title": "سيب كوكو يختارلك عطرك",
    "intro_subtitle": "جاوب على كام سؤال بسيط وهنرشحلك أنسب العطور من تشكيلتنا.",
    "start": "ابدأ",
    "step_of": "سؤال {} من {}",
    "choose_up_to": "اختار لحد {}",
    "optional": "اختياري",
    "next": "التالي",
    "back": "رجوع",
    "skip": "تخطي",
    "see_result": "اعرض ترشيحاتي",
    "loading_title": "كوكو بيختارلك…",
    "loading_subtitle": "ممكن ياخد كام ثانية",
    "result_title": "أنسب العطور ليك",
    "best_match": "الأنسب ليك",
    "also_for_you": "ممكن كمان يعجبك",
    "why_for_you": "ليه رشحناه ليك",
    "longevity": "الثبات",
    "sillage": "الانتشار",
    "from_price": "ابتداءً من {} ج.م",
    "view_product": "عرض",
    "add_to_cart": "أضف للسلة",
    "added_to_cart": "اتضاف للسلة",
    "out_of_stock": "غير متاح",
    "empty_title": "مفيش عطر مطابق دلوقتي",
    "empty_subtitle": "جرّب تغيّر اختياراتك ونبحثلك تاني.",
    "start_over": "ابدأ من جديد",
    "retry": "إعادة المحاولة",
    "error_title": "حصلت مشكلة"
  },
  "onboarding": {
    "brand": "كنوز",
    "skip": "تخطي",
    "next": "التالي",
    "get_started": "ابدأ الآن",
    "slide1_title": "اكتشف *عطور* هتحبها",
    "slide1_subtitle": "تشكيلة مختارة بعناية تناسب كل مزاج وكل مناسبة.",
    "slide2_title": "خلّي *كوكو* يختارلك",
    "slide2_subtitle": "جاوب على كام سؤال بسيط وهيرشحلك العطر المناسب ليك بالذكاء الاصطناعي.",
    "slide3_title": "بصمتك *العطرية* بتبدأ من هنا",
    "slide3_subtitle": "ترندات وعروض وباكدجات حصرية في مكان واحد."
  }
};
static const Map<String, Map<String,dynamic>> mapLocales = {"en": _en, "ar": _ar};
}
