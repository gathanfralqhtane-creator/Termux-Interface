#!/data/data/com.termux/files/usr/bin/bash

# --- الألوان الأساسية للسكربت ---
G='\e[1;32m' # أخضر
R='\e[1;31m' # أحمر
B='\e[1;34m' # أزرق
W='\e[1;37m' # أبيض
C='\e[1;36m' # سماوي
Y='\e[1;33m' # أصفر
ST='\e[0m'   # إعادة تعيين

# مسار ملف الإعدادات في ترمكس
RC_FILE="/data/data/com.termux/files/usr/etc/bash.bashrc"

# 1. تثبيت المتطلبات (صامت)
echo -e "${C}[*] Checking dependencies...${ST}"
pkg install figlet -y &> /dev/null

# 2. وظيفة حقن الأوامر المخفية (name, color, delete)
inject_tools() {
    # حذف أي نسخ قديمة من الأوامر
    sed -i '/#HUNTER_FUNCTIONS_START/,/#HUNTER_FUNCTIONS_END/d' "$RC_FILE"

    cat << 'EOF' >> "$RC_FILE"
#HUNTER_FUNCTIONS_START
# أمر حذف الأداة
delete() {
    sed -i '/#HUNTER_START/,/#HUNTER_END/d' /data/data/com.termux/files/usr/etc/bash.bashrc
    sed -i '/#HUNTER_FUNCTIONS_START/,/#HUNTER_FUNCTIONS_END/d' /data/data/com.termux/files/usr/etc/bash.bashrc
    echo -e "\e[1;31m[!] Tool removed. Please restart Termux.\e[0m"
}

# أمر تغيير الاسم برمجياً
name() {
    if [ -z "$1" ]; then
        echo -e "\e[1;33mUsage: name [new_name]\e[0m"
    else
        sed -i "/figlet/c\figlet -f slant '$1'" /data/data/com.termux/files/usr/etc/bash.bashrc
        echo -e "\e[1;32m[+] Name updated to: $1\e[0m"
    fi
}

# أمر تغيير اللون برمجياً
color() {
    if [[ -z "$1" || "$1" -lt 0 || "$1" -gt 23 ]]; then
        echo -e "\e[1;33mUsage: color [0-23]\e[0m"
    else
        local val=$((16 + $1))
        sed -i "/echo -e '\\\e\[38;5;/c\echo -e '\\\e[38;5;${val}m'" /data/data/com.termux/files/usr/etc/bash.bashrc
        echo -e "\e[1;32m[+] Color updated to index: $1\e[0m"
    fi
}
#HUNTER_FUNCTIONS_END
EOF
}

# 3. الواجهة الرسومية للسكربت
clear
echo -e "${R}"
figlet -f small "Hunter Tool v1"
echo -e "${W}  Build your Dark-Side Identity${ST}"
echo -e "${Y}----------------------------------------${ST}"

# طلب البيانات من المستخدم
echo -e "${G}[?]${W} Enter the name for your banner:${ST}"
read -p ">> " user_name

echo -e "\n${G}[?]${W} Choose a color index (0-23):${ST}"
# عرض لوحة ألوان مصغرة
for i in {0..23}; do
    printf "\e[38;5;$((i+16))m%02d \e[0m" "$i"
    if ! (( (i+1) % 6 )); then echo ""; fi
done
read -p ">> " user_color

# تحويل اللون إلى ANSI
final_ansi="\e[38;5;$((user_color+16))m"

# 4. التنفيذ النهائي (Injection)
echo -e "\n${C}[*] Injecting payload into system...${ST}"

# حذف الواجهة القديمة إن وجدت
sed -i '/#HUNTER_START/,/#HUNTER_END/d' "$RC_FILE"

# إضافة الواجهة الجديدة
{
    echo "#HUNTER_START"
    echo "clear"
    echo -e "echo -e '$final_ansi'"
    echo "figlet -f slant '$user_name'"
    echo -e "echo -e '${ST}'"
    echo "#HUNTER_END"
} >> "$RC_FILE"

# إضافة الأوامر المخفية
inject_tools

echo -e "${G}[SUCCESS] Configuration Applied!${ST}"
echo -e "${Y}[!] Hidden Commands Available Now:${ST}"
echo -e "    ${W}- type 'name [text]' to rename${ST}"
echo -e "    ${W}- type 'color [0-23]' to recolor${ST}"
echo -e "    ${W}- type 'delete' to uninstall${ST}"
echo -e "\n${C}[*] Restart Termux to activate Hunter Mode.${ST}"
