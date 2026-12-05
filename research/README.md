# فهرست پژوهش‌های فنی (Research Index)

این پوشه پایگاه دانش فنی پروژه Linux System Audit Lab است. اسناد عمدتاً فارسی هستند و اصطلاحات، دستورات و شناسه‌های فنی به انگلیسی نگه داشته شده‌اند.

## وضعیت کلی

هشت پرونده پژوهشی ایجاد شده‌اند و بخشی از مفاهیم با آزمایش روی VM بررسی شده‌اند. این اسناد هنوز **Draft** هستند؛ وجود نتیجه آزمایش به‌تنهایی به معنی تأیید همه ادعاها با مستندات رسمی نیست. وضعیت آزمایش عملی و وضعیت تأیید منبع باید جداگانه ارزیابی شوند.

## فهرست اسناد

| شماره | پرونده | محور اصلی |
|---|---|---|
| 01 | [Filesystem and Directory Management](01-filesystem.md) | ساختار فایل‌سیستم، inode، مسیرها، لینک‌ها، mount و عملیات دایرکتوری |
| 02 | [Linux User and Group Management](02-user-management.md) | passwd، group، UID/GID، login shell و NSS/getent |
| 03 | [Linux Text Processing](03-text-processing.md) | Stream، stdin/stdout، pipe، awk، sed، sort و پردازش متن |
| 04 | [System Information and Kernel Inspection](04-system-information.md) | uname، arch، `/proc`، `/sys` و اطلاعات کرنل |
| 05 | [File Discovery and Storage Analysis](05-file-discovery.md) | find، اندازه فایل، du، df، نام‌های غیرمعمول و پاک‌سازی |
| 06 | [Linux Permissions and Ownership](06-permissions.md) | مالکیت، mode، chmod، umask و مجوزهای ویژه |
| 07 | [Bash Engineering](07-bash-engineering.md) | parsing، quoting، expansion، توابع، exit status و کنترل خطا |
| 08 | [Performance Engineering](08-performance-engineering.md) | real/user/sys، RSS، ابزارهای اندازه‌گیری و روش Benchmark |
| 09 | [Bash Testing & Bats Framework](./09-bash-testing-and-bats.md) | Draft |

## منابع

- [References](references.md) — منابع بررسی‌شده، تفاوت نسخه‌ها و مواردی که هنوز نیازمند تأیید هستند.

## راهنمای برچسب‌های وضعیت

- **آزمایش‌شده روی VM:** دستور یا رفتار در محیط ثبت‌شده اجرا شده است؛ این برچسب جایگزین منبع رسمی نیست.
- **منبع بررسی‌شده:** صفحه یا راهنمای مرجع واقعاً باز و مطالعه شده است.
- **تأییدنشده:** ادعا یا منبع هنوز با شواهد کافی بررسی نشده است.
- **نامزد Benchmark:** روش پیشنهادی برای آزمایش آینده است و نباید نتیجه عملکرد تلقی شود.

## محیط آزمایش ثبت‌شده

- Ubuntu 22.04.5 LTS
- Kernel `6.8.0-149-generic`
- x86_64
- Bash 5.1.16
- GNU sed 4.8
- GNU Awk 5.1.0
- GNU coreutils 8.32
- GNU findutils 4.8.0
- Hyperfine 1.12.0

نسخه‌های بالا مشخصات محیط ثبت‌شده‌اند. اگر آزمایشی در محیط دیگری انجام شود، نسخه‌ها باید کنار همان آزمایش درج شوند.

## روش ادامه پژوهش

1. ادعای فنی را به منبع اولیه یا رسمی متصل کن.
2. نسخه مستندات را با نسخه ابزار نصب‌شده مقایسه کن.
3. اگر رفتار قابل آزمایش است، یک آزمایش کوچک و قابل تکرار طراحی کن.
4. ورودی، دستور، خروجی، نسخه ابزار و محدودیت آزمایش را ثبت کن.
5. مشاهده عملی را از تفسیر و نتیجه‌گیری جدا نگه دار.
6. نامزدهای Benchmark را تا زمان اجرای روش‌مند، صرفاً «برنامه‌ریزی‌شده» بنویس.
