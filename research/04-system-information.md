# ۰۴ — اطلاعات سیستم و بررسی کرنل (System Information and Kernel Inspection)

> وضعیت: **Draft بررسی‌شده با آزمایش** (بخش‌های ۱ تا ۸). VM: Ubuntu 22.04.5، کرنل 6.8.0-149-generic، x86_64. جدول بخش ۶ مرجع نهایی است.

## ۱. اطلاعات سیستم از کجا می‌آید؟

سه منبع اصلی داریم:

| منبع | نوع | نمونه |
|:---:|:---:|:---:|
| فراخوان سیستمی (system call) `uname(2)` | اطلاعات ثابتِ هویت کرنل | دستورهای `uname` و `arch` |
| `/proc` | فایل‌سیستم مجازی (pseudo-filesystem) برای فرایندها و وضعیت سیستم | `/proc/cpuinfo`، `/proc/meminfo`، `/proc/version` |
| `/sys` | فایل‌سیستم مجازی برای دستگاه‌ها و ساختار کرنل (sysfs) | نوع mount با `findmnt` برابر `sysfs` مشاهده شد؛ رابط‌های داخلی sysfs در این مرحله بررسی نشدند. |

نکته‌ی مفهومی: این‌ها فایل‌های واقعی روی دیسک نیستند. کرنل محتوایشان را هنگام خواندن می‌سازد.

## ۲. `uname`: هویت کرنل

طبق uname(2)، فراخوان `uname()` ساختاری با این فیلدها برمی‌گرداند:

| فیلد | معنی طبق مستندات | گزینه‌ی دستور |
|:---:|:---:|:---:|
| `sysname` | نام سیستم‌عامل (مثلاً Linux) | `-s` |
| `nodename` | نامی در شبکه (همان hostname که با `sethostname(2)` تنظیم می‌شود) | `-n` |
| `release` | نسخه‌ی انتشار سیستم‌عامل (مثلاً 2.6.28) | `-r` |
| `version` | نسخه‌ی سیستم‌عامل | `-v` (تطابق گزینه‌ها: در بخش ۶ آزمایش شد) |
| `machine` | شناسه‌ی نوع سخت‌افزار | `-m` |

مستندات می‌گویند «نام، نسخه و نوع ماشین پشتیبانی‌شده در خود کرنل ساخته شده‌اند» و بخشی از همین اطلاعات از
`/proc/sys/kernel/{ostype, hostname, osrelease, version, domainname}` هم در دسترس است.

### ابهام واژه‌ی «version» در تکلیف

تکلیف گفته «نام کرنل و **نسخه‌ی** آن». در ساختار `utsname` دو فیلد جدا داریم: `release` و `version`.
اسکریپت ما از `uname -sr` استفاده کرد (نام + release، مثل `Linux 6.8.0-149-generic`).
اگر مربی منظورش فیلد `version` (`-v`) بود، خروجی متفاوت است. (دقیقاً چه چیزی چاپ می‌کند در بخش ۶ دیده می‌شود.)
این فقط یک **یادآوری** است؛ اسکریپت تحویل‌شده را بدون تصمیم شما تغییر نمی‌دهیم.

## ۳. `arch`

در مستندات `uname(2)` صفحه‌ی `arch(1)` در فهرست «صفحه‌هایی که به این صفحه ارجاع می‌دهند» آمده است،
که با ارتباط آن با همین فیلدها سازگار است. ادعای «`arch` معادل `uname -m` است» را از دانش قبلی می‌آورم
و در بخش ۶ آزمایش شد. (مستندات `arch(1)` باز نشد.)

## ۴. `/proc`: فایل‌سیستم مجازی

طبق proc(5): اطلاعات فرایندها و سیستم و pseudo-فایل‌های `sysctl` را ارائه می‌کند. زیر آن، علاوه بر
زیرپوشه‌ی هر فرایند (`/proc/<pid>`)، فایل‌های سراسری سیستم هستند. سه نمونه‌ی مرتبط با ممیزی:

| فایل | محتوا | ابزار مبتنی بر آن |
|:---:|:---:|:---:|
| `/proc/cpuinfo` | فهرست اطلاعات CPU و معماری؛ هر پردازنده با یک ورودی `processor` | `nproc` (فرض، در بخش ۶) |
| `/proc/meminfo` | آمار مصرف حافظه | `free(1)` این فایل را می‌خواند |
| `/proc/version` | رشته‌ی نسخه‌ی کرنل | (در بخش ۶ مقایسه می‌شود) |

از man صفحه‌ی `free(1)`: ستون `available` برابر `MemAvailable` در `/proc/meminfo` است (برآوردی از حافظه‌ای که بدون
swap برای برنامه‌های جدید در دسترس است). برای قضاوت درباره‌ی «حافظه‌ی آزاد» `MemFree` تنها گمراه‌کننده است،
چون حافظه‌ی page cache قابل بازیابی را حساب نمی‌کند.

## ۵. ارتباط با اسکریپت تکلیف و ابزار آینده

| تکلیف | وابستگی |
|:---:|:---:|
| `uname -sr` | فیلدهای `sysname` و `release`؛ ابهام `release` در برابر `version` |
| `arch` | معماری ماشین |
| ماژول System/Memory Audit (فاز ۴) | `/proc/meminfo`، `/proc/cpuinfo` و `/etc/os-release` (تأیید‌نشده) برای اطلاعات توزیع |

یادآوری: `uname` هویت **کرنل** را می‌گوید، نه توزیع (Ubuntu 22.04). برای توزیع باید فایل دیگری (مثلاً `/etc/os-release`) خوانده شود.

## منابع

- uname(2): https://man7.org/linux/man-pages/man2/uname.2.html (بررسی‌شده)
- proc(5): https://man7.org/linux/man-pages/man5/proc.5.html (بررسی‌شده)
- proc_cpuinfo(5): https://man7.org/linux/man-pages/man5/proc_cpuinfo.5.html (بررسی‌شده)
- proc_meminfo(5): https://man7.org/linux/man-pages/man5/proc_meminfo.5.html (بررسی‌شده)
- free(1): https://man7.org/linux/man-pages/man1/free.1.html (بررسی‌شده)
- uname(1)، arch(1)، sysfs و os-release: تأیید‌نشده

## ۶. نتایج آزمایش‌های واقعی روی VM

| آزمایش | نتیجه |
|:---:|:---:|
| `uname -s / -n / -r / -m` | `Linux`، `mahan-virtual-machine`، `6.8.0-149-generic`، `x86_64` |
| `uname -v` | `#149~22.04.1-Ubuntu SMP PREEMPT_DYNAMIC Wed Oct 28 20:58:45 UTC` (رشته‌ی ساخت؛ با `-r` متفاوت است) |
| `uname -a` | نام، hostname، release، version و سه بار `x86_64` و `GNU/Linux` |
| `arch` در برابر `uname -m` | هر دو `x86_64` |
| `/proc/sys/kernel/{ostype,osrelease,version}` | برابر `uname -s`، `-r`، `-v` |
| `/proc/version` | رشته‌ی نسخه + اطلاعات کامپایلر (gcc 12.3.0) و linker |
| `findmnt /proc` | نوع `proc`، گزینه‌ها `rw,nosuid,nodev,noexec,relatime` |
| `stat -c %s` روی `/proc/version` و `/proc/meminfo` | `0` بایت |
| `wc -c /proc/version` | `227` بایت |
| `nproc`، `grep -c ^processor /proc/cpuinfo` | هر دو `8`؛ مدل `12th Gen Intel(R) Core(TM) i7-12700H` |
| `MemTotal`، `MemFree`، `MemAvailable` | 14190992، 10754448، 12453136 kB |
| `free -m` | total 13858، free 10502، available 12161، buff/cache 1953؛ swap 2047 |
| `/etc/os-release` | `Ubuntu 22.04.5 LTS` |

## ۷. یافته‌ها و پیامدها

۱. `release` (`-r`) و `version` (`-v`) دو فیلد متفاوت‌اند؛ تکلیف «نسخه» را مبهم گفته و اسکریپت از `-sr` استفاده می‌کند.
۲. `/proc` فایل‌سیستم مجازی است. `stat` اندازه‌ی ۰ می‌دهد اما محتوا قابل خواندن است؛ به اندازه‌ی `stat` تکیه نکنید.
۳. `free` مقادیرش را از `/proc/meminfo` می‌گیرد؛ مقادیر `MemTotal/MemFree/MemAvailable` با ستون‌های `total/free/available` تطابق دارند.
۴. در Memory Audit از `MemAvailable` استفاده شود، نه `MemFree`.
۵. `uname` هویت کرنل را می‌دهد، نه توزیع. برای توزیع `/etc/os-release` خوانده می‌شود.

## ۸. نامزدهای پیاده‌سازی (برنامه‌ریزی‌شده، اجرا نشده)

| مسئله | روش‌های نامزد |
|:---:|:---:|
| تعداد CPU | `nproc`، `grep -c ^processor /proc/cpuinfo`، `awk` روی `/proc/cpuinfo` |
| حافظه‌ی در دسترس | `awk` روی `/proc/meminfo`، `free -m`، حلقه‌ی Bash با `read` |
| نسخه‌ی کرنل | `uname -r`، `cat /proc/sys/kernel/osrelease`، `read` از `/proc` (بدون ساخت پردازش) |

شرط: برابری خروجی‌ها پیش از سنجش. هیچ عدد کارایی هنوز اندازه‌گیری نشده است.
