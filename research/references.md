# منابع پژوهش (References)

راهنمای وضعیت: **بررسی‌شده** یعنی صفحه با جستجو باز و محتوایش خوانده شد. **تأیید‌نشده** یعنی ادعا از دانش قبلی آمده و با منبع تطبیق داده نشده است.

## ۱. منابع بررسی‌شده، به تفکیک سند

| سند | منبع | وضعیت |
|---|---|---|
| ۰۱ | https://man7.org/linux/man-pages/man7/hier.7.html | بررسی‌شده (متن هم‌نسخه در Debian/Arch دیده شد) |
| ۰۱ | https://man7.org/linux/man-pages/man7/file-hierarchy.7.html | بررسی‌شده |
| ۰۲ | https://man7.org/linux/man-pages/man5/passwd.5.html | بررسی‌شده |
| ۰۲ | https://man7.org/linux/man-pages/man5/passwd.5@@shadow-utils.html | بررسی‌شده |
| ۰۲ | https://man7.org/linux/man-pages/man1/getent.1.html | بررسی‌شده |
| ۰۳ | https://www.gnu.org/software/sed/manual/sed.html | بررسی‌شده |
| ۰۳ | https://man7.org/linux/man-pages/man1/sed.1.html | بررسی‌شده |
| ۰۳ | https://www.gnu.org/software/gawk/manual/gawk.html | بررسی‌شده |
| ۰۳ | https://www.gnu.org/software/coreutils/manual/ | ریشه خوانده نشد؛ صفحه‌های زیر آن (نمایه‌ی مفاهیم) دیده شد |
| ۰۴ | https://man7.org/linux/man-pages/man2/uname.2.html | بررسی‌شده |
| ۰۴ | https://man7.org/linux/man-pages/man5/proc.5.html | بررسی‌شده (نسخه‌ی `www.man7.org`) |
| ۰۴ | https://man7.org/linux/man-pages/man5/proc_cpuinfo.5.html | بررسی‌شده |
| ۰۴ | https://man7.org/linux/man-pages/man5/proc_meminfo.5.html | بررسی‌شده |
| ۰۴ | https://man7.org/linux/man-pages/man1/free.1.html | بررسی‌شده |
| ۰۵ | https://www.gnu.org/software/findutils/manual/html_mono/find.html | بررسی‌شده |
| ۰۵ | https://www.gnu.org/software/findutils/manual/html_node/find_html/Delete-Files.html | بررسی‌شده |
| ۰۵ | https://www.gnu.org/software/findutils/manual/html_node/find_html/Directories.html | بررسی‌شده |
| ۰۵ | https://manpages.ubuntu.com/manpages/jammy/man1/find.1.html | بررسی‌شده (findutils 4.8.0) |
| ۰۶ | https://man7.org/linux/man-pages/man1/chmod.1.html | بررسی‌شده |
| ۰۶ | https://man.archlinux.org/man/path_resolution.7 | بررسی‌شده |
| ۰۷ | https://www.gnu.org/software/bash/manual/bash.html | بررسی‌شده (نسخه‌ی مستندات 5.3) |
| ۰۷ | https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html | بررسی‌شده |
| ۰۸ | https://dyn.manpages.debian.org/trixie/hyperfine/hyperfine.1.en.html | بررسی‌شده (نسخه‌ی جدیدتر از VM) |
| ۰۸ | https://sources.debian.org/src/rust-hyperfine/1.19.0-2/README.md | بررسی‌شده (hyperfine 1.19.0) |
| ۰۸ | https://www.man7.org/linux/man-pages/man1/time.1.html | بررسی‌شده (GNU time 1.7) |
| ۰۸ | https://manpages.ubuntu.com/manpages/jammy/man1/strace.1.html | بررسی‌شده (Ubuntu Jammy؛ strace 5.16) |

## ۲. صفحه‌های man روی خود VM

`man 5 group`، `man 5 shadow` و `man 5 nsswitch.conf` فقط روی VM (بخش ابتدایی) خوانده شدند و لینک اینترنتی جداگانه‌ای بررسی نشده است.

## ۳. نسخه‌های ابزار: VM در برابر مستندات

| ابزار | نسخه‌ی VM (با دستور تأیید شد) | نسخه‌ی مستندات خوانده‌شده |
|---|---|---|
| Bash | 5.1.16 | 5.3 |
| sed | 4.8 | تأیید‌نشده در این بازبینی |
| GNU Awk | 5.1.0 | تأیید‌نشده |
| coreutils (sort، du، df، chmod) | 8.32 | تأیید‌نشده |
| findutils | 4.8.0 | man اوبونتو 4.8.0 (بررسی‌شده)؛ نسخه‌ی مستندات آنلاین تأیید‌نشده |
| hyperfine | 1.12.0 | README: 1.19.0؛ در 1.12.0 گزینه‌ی `-N` نیست (تأیید با `--help`) |
| GNU time | `UNKNOWN` در `--version` | man: GNU time 1.7 |
| strace | 5.16 | صفحه‌ی مرجع Ubuntu bionic (قدیمی‌تر) |
| perf | 6.8.12 | منبع بررسی نشد |

نسخه‌های مستندات آنلاین برای gawk و coreutils و findutils و chmod در نسخه‌های اولیه‌ی اسناد ۰۳، ۰۵ و ۰۶ از حافظه نوشته شده بودند و اصلاح شدند.

## ۴. موارد باز: ادعاهایی که مستند آن‌ها باز نشد

| سند | ادعا | آیا رفتار آزمایش شده؟ |
|---|---|---|
| ۰۱ | صفحه‌های `pwd`، `mkdir`، `ln`، `findmnt` | رفتار آزمایش شد؛ مستند باز نشد |
| ۰۱ | `/dev/shm` یک tmpfs است و نامزد محل داده‌ی بنچمارک | `findmnt` نوع tmpfs را نشان داد؛ استفاده در بنچمارک آزمایش نشده |
| ۰۲ | عضویت در گروه `lxd` عملاً معادل دسترسی root است | آزمایش نشد؛ فقط از منابع عمومی |
| ۰۴ | مستندات sysfs، uname(1)، arch(1)، os-release | رفتار آزمایش شد (`/sys` نوع sysfs، `arch` برابر `uname -m`، فایل `/etc/os-release` خوانده شد)؛ مستند باز نشد |
| ۰۵ | `-printf`، `du`، `df`، نام‌فایل‌های بی‌قید (غیر از `/` و NUL)، `locate` | `-printf` و `du` و `df` آزمایش شدند؛ بقیه آزمایش نشد |
| ۰۶ | مستندات umask، capabilities(7)، credentials(7)، stat(2) | umask دیده شد (`0002`)؛ capabilities آزمایش نشد |
| ۰۷ | بخش‌های Word Splitting، Filename Expansion و Subshells؛ قاعده‌ی ۱۲۸+N؛ ویکی ShellCheck؛ مستندات `trap` | رفتار همه به‌جز ویکی با آزمایش دیده شد |
| ۰۸ | مستندات perf و دسترسی کاربر عادی با `perf_event_paranoid` | مقدار `4` خوانده شد؛ اجرای perf آزمایش نشد |
