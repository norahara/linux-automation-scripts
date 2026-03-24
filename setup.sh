#!/bin/bash

GREEN='\033[0;32m'
NC='\033[0m'

wait_for_apt(){
     echo -e "${GREEN}>>> APT lock fayli bo'shashi kutiloqda ... ${NC}"
     while fuser /var/lib/dpkg/lock-frontend > /dev/null 2>&1; do 
     echo -e "${GREEN}>>> BOSHQA PAKET MANEGER TUGATISHI KUTILMOQDA ... ${NC}"
     sleep 5
     done

}
wait_for_apt

echo -e "${GREEN}>>> Tizimni yangilash boshlandi...${NC}"
sudo apt update 

echo -e "${GREEN}>>> Kerakli paketlarni o'rnatish...${NC}"
sudo apt install -y curl git ufw htop openssh-server

echo "Serverga qanday ip manzil berasiz?"

read ip
#!/bin/bash

# 1. Mavjud tarmoq interfeyslarini ko'rsatish
echo "--- Mavjud tarmoq interfeyslari ---"
ip -br link show | awk '{print $1}'
echo "----------------------------------"

# 2. Foydalanuvchidan ma'lumotlarni so'rash
read -p "Qaysi interfeysga statik IP bermoqchisiz? (masalan, eth0): " INTERFACE
read -p "Statik IP manzilni kiriting (masalan, 192.168.1.10/24): " STATIC_IP
read -p "Gateway (shlyuz) manzilini kiriting (masalan, 192.168.1.1): " GATEWAY
read -p "DNS serverni kiriting (masalan, 8.8.8.8, 1.1.1.1): " DNS_SERVERS

# 3. Netplan fayli yo'lini aniqlash (Odatda 01-netcfg.yaml yoki 50-cloud-init.yaml)
NETPLAN_FILE="/etc/netplan/50-cloud-init.yaml"

# 4. Eski faylni zaxiralash (Xavfsizlik uchun!)
sudo cp $NETPLAN_FILE "${NETPLAN_FILE}.bak"
echo "Eski konfiguratsiya ${NETPLAN_FILE}.bak fayliga saqlandi."

# 5. Yangi YAML konfiguratsiyasini yozish
cat <<EOF | sudo tee $NETPLAN_FILE
network:
  version: 2
  renderer: networkd
  ethernets:
    $INTERFACE:
      dhcp4: no
      addresses:
        - $STATIC_IP
      routes:
        - to: default
          via: $GATEWAY
      nameservers:
        addresses: [$DNS_SERVERS]
EOF

# 6. Konfiguratsiyani tekshirish va qo'llash
echo "Netplan konfiguratsiyasi tekshirilmoqda..."
sudo netplan generate

if [ $? -eq 0 ]; then
    echo "Konfiguratsiya to'g'ri. Qo'llanilmoqda..."
    sudo netplan apply
    echo "Statik IP muvaffaqiyatli o'rnatildi: $STATIC_IP"
else
    echo "YAML faylida xatolik bor! Zaxira qayta tiklanmoqda."
    sudo mv "${NETPLAN_FILE}.bak" $NETPLAN_FILE
fi
    

