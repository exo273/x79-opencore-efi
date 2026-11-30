#!/usr/bin/env bash
# Mueve el contenedor APFS de Tahoe al inicio del PM9A1 (donde está CachyOS).
# Se ejecuta desde CachyOS LIVE (Ventoy), nunca desde el CachyOS instalado.
#
# ES: Los PARTUUID, sectores y modelo son los de MI PM9A1. En otro disco cámbialos
#     (lsblk -o NAME,PARTUUID,START,SIZE) o el script se detiene en el paso 1.
# EN: PARTUUIDs, sectors and model are MY PM9A1's. On another disk change them
#     (lsblk -o NAME,PARTUUID,START,SIZE) or the script stops at step 1.
#
#   sudo bash mover-apfs.sh              -> solo comprueba (no escribe nada)
#   sudo bash mover-apfs.sh --ejecutar   -> respaldo en Aphelion + copia + GPT
#
# El destino (sectores 4198400..227488391) termina ANTES del inicio del APFS
# original (276828160): la copia no pisa el original. Si algo falla, el APFS
# viejo sigue intacto y basta restaurar la GPT respaldada.
set -euo pipefail

APFS_PARTUUID=56344b06-e859-4b40-9282-7fc81b0a84f2   # Tahoe (disk0s3)
LINUX_PARTUUID=abb362ef-d523-45c9-9ea8-0d2ad867011b  # CachyOS (disk0s2)
ESP_PARTUUID=fa0519d0-6adf-41f1-b101-66d6233e6ad8    # ESP (disk0s1)
MODEL='SAMSUNG MZVL2256HCHQ'
APFS_START=276828160; APFS_SECTORS=223289992          # sectores de 512 B
LINUX_START=4198400;  LINUX_SECTORS=272629760
NEW_START=$LINUX_START
NEW_END=$((NEW_START + APFS_SECTORS - 1))             # 227488391
APFS_TYPE=7C3457EF-0000-11AA-AA11-00306543ECAC
POOL=Aphelion; ALTROOT=/mnt/aphelion
HERE=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)

die() { echo "ERROR: $*" >&2; exit 1; }
step() { echo; echo "== $*"; }
[[ $EUID -eq 0 ]] || die "ejecuta con sudo"
EXEC=0; [[ ${1:-} == --ejecutar ]] && EXEC=1

step "1. Identificar el NVMe por PARTUUID (no por nombre de dispositivo)"
for t in sgdisk blockdev sha256sum zstd zpool partprobe; do command -v $t >/dev/null || die "falta $t"; done
AP=$(readlink -f /dev/disk/by-partuuid/$APFS_PARTUUID)  || die "no encuentro el APFS"
LX=$(readlink -f /dev/disk/by-partuuid/$LINUX_PARTUUID) || die "no encuentro la partición de CachyOS"
ES=$(readlink -f /dev/disk/by-partuuid/$ESP_PARTUUID)   || die "no encuentro la ESP"
DISK=/dev/$(lsblk -no PKNAME "$AP")
[[ /dev/$(lsblk -no PKNAME "$LX") == "$DISK" && /dev/$(lsblk -no PKNAME "$ES") == "$DISK" ]] || die "particiones en discos distintos"
lsblk -dno MODEL "$DISK" | grep -q "$MODEL" || die "$DISK no es el $MODEL"
[[ $(blockdev --getss "$DISK") == 512 ]] || die "sector lógico distinto de 512"
s() { cat /sys/class/block/$(basename "$1")/$2; }
[[ $(s "$AP" start) == $APFS_START && $(s "$AP" size) == $APFS_SECTORS ]] || die "el APFS no está donde esperaba"
[[ $(s "$LX" start) == $LINUX_START && $(s "$LX" size) == $LINUX_SECTORS ]] || die "CachyOS no está donde esperaba"
(( NEW_END < APFS_START )) || die "el destino pisaría el original"
findmnt -rno SOURCE | grep -qE "^($AP|$LX|$ES)$" && die "hay particiones del NVMe montadas (¿estás en el CachyOS instalado?)"
APNUM=$(s "$AP" partition); LXNUM=$(s "$LX" partition)
echo "Disco: $DISK  ($(lsblk -dno MODEL,SIZE "$DISK"))"
echo "APFS : $AP  (partición $APNUM)  -> se moverá a los sectores $NEW_START..$NEW_END"
echo "Linux: $LX  (partición $LXNUM)  -> se BORRA"
echo "ESP  : $ES  -> no se toca"
sgdisk -p "$DISK"

step "2. Importar Aphelion para el respaldo"
if ! zpool list -H $POOL >/dev/null 2>&1; then
  modprobe zfs 2>/dev/null || true
  zpool import -f -R $ALTROOT $POOL || die "no pude importar $POOL"
fi
zpool status -x $POOL | grep -q 'is healthy' || { zpool status $POOL; die "$POOL no está sano"; }
MP=$(zfs get -H -o value mountpoint $POOL); [[ $MP == /* ]] || die "mountpoint raro: $MP"
[[ -n $(findmnt -rno TARGET "$MP" 2>/dev/null || true) ]] || zfs mount $POOL
DEST="$MP/respaldo-nvme-$STAMP"
AVAIL=$(zfs get -Hp -o value available $POOL)
(( AVAIL > APFS_SECTORS*512 + 10*1024**3 )) || die "no cabe el respaldo en $POOL"
echo "Respaldo irá a: $DEST  (libre: $((AVAIL/1024**3)) GiB)"

if (( ! EXEC )); then
  echo; echo "Comprobación OK. Nada fue escrito."
  echo "Para ejecutar:  sudo bash $0 --ejecutar"
  zpool export $POOL; exit 0
fi

echo; read -rp "Se BORRARÁ CachyOS ($LX). Escribe MOVER-TAHOE para seguir: " ok
[[ $ok == MOVER-TAHOE ]] || { zpool export $POOL; die "cancelado"; }
exec > >(tee -a "$HERE/mover-apfs-$STAMP.log") 2>&1

step "3. Respaldo en Aphelion: GPT, ESP e imagen del APFS"
mkdir -p "$DEST"
sgdisk --backup="$DEST/gpt-antes.bin" "$DISK"; cp "$DEST/gpt-antes.bin" "$HERE/gpt-antes-$STAMP.bin"
sgdisk -p "$DISK" > "$DEST/gpt-antes.txt"
dd if="$ES" bs=4M status=none | zstd -q -T0 -3 -o "$DEST/esp.img.zst"
dd if="$AP" bs=4M iflag=direct status=progress | zstd -q -T0 -3 -o "$DEST/apfs.img.zst"
sync
SRC=$(dd if="$AP" bs=4M iflag=direct status=none | sha256sum | cut -d' ' -f1)
echo "$SRC" > "$DEST/apfs.sha256"; [[ ${#SRC} == 64 ]] || die "no obtuve el hash del APFS"
IMG=$(zstd -dcq "$DEST/apfs.img.zst" | sha256sum | cut -d' ' -f1)
[[ $IMG == "$SRC" ]] || die "la imagen en Aphelion NO coincide; no toqué el NVMe"
echo "Imagen verificada: $SRC"
ls -lh "$DEST"

step "4. Copiar el APFS al inicio del disco (el original queda intacto)"
dd if="$AP" of="$DISK" bs=4M seek=$((NEW_START*512)) oflag=seek_bytes conv=fsync iflag=direct status=progress
sync
DST=$(dd if="$DISK" bs=4M skip=$((NEW_START*512)) count=$((APFS_SECTORS*512)) iflag=skip_bytes,count_bytes,direct status=none | sha256sum | cut -d' ' -f1)
[[ $DST == "$SRC" ]] || die "la copia NO coincide. La GPT no se ha tocado: Tahoe sigue en su sitio"
echo "Copia verificada: $DST"

step "5. Reescribir la GPT: una sola partición APFS (con el mismo PARTUUID) al inicio"
NAME=$(sgdisk -i "$APNUM" "$DISK" | sed -n "s/^Partition name: '\(.*\)'$/\1/p")
sgdisk -d "$APNUM" -d "$LXNUM" \
  -n "$LXNUM:$NEW_START:$NEW_END" -t "$LXNUM:$APFS_TYPE" -u "$LXNUM:$APFS_PARTUUID" -c "$LXNUM:$NAME" \
  "$DISK"
partprobe "$DISK"; udevadm settle; sleep 2
NP=$(readlink -f /dev/disk/by-partuuid/$APFS_PARTUUID)
[[ $(s "$NP" start) == $NEW_START && $(s "$NP" size) == $APFS_SECTORS ]] || die "la nueva partición no quedó bien (restaurar: sgdisk --load-backup=$DEST/gpt-antes.bin $DISK)"
CHK=$(dd if="$NP" bs=4M iflag=direct status=none | sha256sum | cut -d' ' -f1)
[[ $CHK == "$SRC" ]] || die "la nueva partición no coincide (restaurar: sgdisk --load-backup=$DEST/gpt-antes.bin $DISK)"
sgdisk -p "$DISK" | tee "$DEST/gpt-despues.txt"

zpool export $POOL
echo
echo "LISTO. Tahoe quedó en $NP (sectores $NEW_START..$NEW_END), verificado."
echo "El APFS viejo sigue físicamente en el espacio libre del final hasta que lo amplíes."
echo "Rollback si Tahoe no arranca:  sudo sgdisk --load-backup=$HERE/gpt-antes-$STAMP.bin $DISK"
echo "Apaga, quita el Ventoy y arranca Tahoe desde OpenCore."
