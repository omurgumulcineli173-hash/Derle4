// DUKTUR RP v23 - SA-MP 0.3.7 (sadece a_samp gerekir)
// ASCII yazildi (Turkce karakter SA-MP'de bozuk gorunur).
// Hesaplar scriptfiles icine u_Ad.ini olarak kaydedilir.

#include <a_samp>
// Gorunmezlik icin: Pawn.RakNet.inc derleyicinin include klasorunde olmali,
// sunucuda da plugins/pawnraknet.so yuklu olmali.
#include <Pawn.RakNet>
// Yollari takip eden kirmizi GPS icin (istege bagli): samp-gps-plugin
// GPS.inc include klasorunde + gps eklentisi + GPS.dat sunucuda olmali.
// Dosya yoksa kod yine derlenir, kirmizi cizgi duz (kus ucusu) olur.
#tryinclude <GPS>

#define OWNER_NAME   "Lebron_Clark"   // Bu nick otomatik Level 15 olur
#pragma tabsize 0

#define MAX_PROPS    40          // mulk.dat (harita ikon slotu 0-39)
#define MAX_DEPTS    12
#define MAX_MEKAN    36          // kurum binasi + market + kumar odasi (ikon slotu 40-75)
#define MAX_ATM      13          // ATM (ikon slotu 76-88, 89-93 is yerleri, 95 benzinlik)
#define GAL_CARS     12
#define UI_MAX       128
#define MULK_TIPS    5
#define PROP_LIMIT   2           // kisi basina en fazla mulk
#define IP_COUNT     12
#define MK_VW        100         // mekan sanal dunyasi = 100 + mekan id
#define ALIM_ADMIN_LVL 12        // alimi acip kapatabilen admin leveli (liderler de yapabilir)
#define PICK_WAIT    2000        // ok/pickup tekrar tetikleme bekleme suresi (ms)

#define MK_DEPT      1
#define MK_MARKET    2
#define MK_CASINO    3
#define MK_CLUB      4
#define MK_BERBER    5
#define MK_SILAH     6
#define MI_AMMU      6          // silahci
#define MI_BERBER    7          // berber
#define MI_CLUB      48         // gece kulubu

// ---- HARITA IKON NUMARALARI (yanlis resim cikarsa sadece buradaki sayiyi degistir) ----
#define MI_ATM        52         // dolar isareti
#define MI_CASINO     25         // Caligula tarzi casino
#define MI_CASINO2    44         // Four Dragons tarzi casino
#define MI_MARKET     17         // market / yemek
#define MI_BELEDIYE   37         // ? belediye
#define MI_POLIS      30         // polis (FBI de bunu kullanir)
#define MI_ORDU       6          // silah/ordu
#define MI_HASTANE    22         // hastane
#define MI_MEDYA      40         // medya
#define MI_PROP_FREE  31         // yesil ev (satilik)
#define MI_PROP_SOLD  32         // kirmizi ev (satilmis)
#define MI_GALERI     55         // oto galeri (araba ikonu)
#define MI_GALERI_SLOT 96        // galeri ikon slotu (0-95 mulk/mekan/ATM, 96 galeri)
#define MI_MK_BASE    40         // mekan ikonlari: 40 + mekan id
#define MI_ATM_BASE   76         // ATM ikonlari: 76 + atm id

#define C_RED    0xFF0000FF
#define C_WHITE  0xFFFFFFFF
#define C_GREY   0xAAAAAAFF
#define C_GREEN  0x33CC33FF
#define C_BLUE   0x3399FFFF

// galeri yeri (Grotti, Rodeo tarafi). Oyunda tasimak: /galeriyeri (Level 13+)
new Float:GAL_X = 542.0, Float:GAL_Y = -1293.5, Float:GAL_Z = 17.3;
new GalPickup = -1, Text3D:GalLab;
#define GAL_MENZIL 10.0

enum { D_NONE, D_REGISTER, D_LOGIN, D_AGE, D_GENDER, D_DEPT, D_ATM = 3101, D_ATM_INFO, D_ATM_CEK, D_ATM_YATIR, D_ALIM, D_CAS, D_CAS_BET, D_MULK_AL, D_DUYURU, D_PARA, D_BANKA, D_BAR, D_DANS, D_BERBER }

enum pInfo
{
    pHash, pLevel, pCash, pSkin, pAge, pGender, pDept, pRank, pBank, pWarns,
    bool:pLogged, bool:pDuty, bool:pMuted, bool:pFly, bool:pGod,
    bool:pRestore, bool:pSpec,
    pOldSkin, pInProp, pInMek, pTries, pMode, pSel, pGalIdx, pGalVeh, pTestVeh, pTmp, pShop, pDocs, pLastTick, pCiv,
    bool:pPickDlg, bool:pJet, bool:pEsp, bool:pGhost, bool:pAtmIn,
    pJail, pPage, pListe, pSInt, pSVW, pModCat, pModPg, pModItem, pModVeh, pModLast,
    Float:pSX, Float:pSY, Float:pSZ, Float:pGalAng
}
new P[MAX_PLAYERS][pInfo];
new PN[MAX_PLAYERS][MAX_PLAYER_NAME];
// ---------- Ek sistemler ----------
new Esya[MAX_PLAYERS][4], EsSec[MAX_PLAYERS], Aclik[MAX_PLAYERS], Susuz[MAX_PLAYERS], AcSayac[MAX_PLAYERS];
new Ehliyet[MAX_PLAYERS], Aranan[MAX_PLAYERS], Kemer[MAX_PLAYERS], Kelepce[MAX_PLAYERS];
new Yarali[MAX_PLAYERS], Float:YarX[MAX_PLAYERS], Float:YarY[MAX_PLAYERS], Float:YarZ[MAX_PLAYERS], YarInt[MAX_PLAYERS], YarVW[MAX_PLAYERS], YarMek[MAX_PLAYERS];
new Is[MAX_PLAYERS], IsAsama[MAX_PLAYERS], IsSayac[MAX_PLAYERS], IsHedefNo[MAX_PLAYERS], IsVeh[MAX_PLAYERS], IsActor[MAX_PLAYERS], IsObj[MAX_PLAYERS];
new TelDurum[MAX_PLAYERS], TelEs[MAX_PLAYERS], TelSure[MAX_PLAYERS], TelHedef[MAX_PLAYERS], TelTema[MAX_PLAYERS];
new Soygun[MAX_PLAYERS], SoygunMek[MAX_PLAYERS], SoygunSon[MAX_PLAYERS];
forward EkIsTimer(playerid, tur);
// ---------- Benzin ve kaza ----------
new Float:BzEksik[MAX_VEHICLES + 1];     // depodan eksilen (0 = dolu, 100 = bos)
new Float:BzSahip[200];                  // sahipli araclarin benzini (MAX_OWN kadar)
new BzDolum[MAX_PLAYERS];                // benzin aliyor: arac id
new KazaDurum[MAX_PLAYERS], KazaTok[MAX_PLAYERS], KazaHiz[MAX_PLAYERS][3], Float:KazaCan[MAX_PLAYERS], KazaArac[MAX_PLAYERS], KazaSon[MAX_PLAYERS];
new KazaV[MAX_PLAYERS], Float:KazaAci[MAX_PLAYERS];   // kaza kamerasinin izledigi arac
new Float:KazaCam[MAX_PLAYERS][3], Float:KazaBak[MAX_PLAYERS][3];
forward KazaTick();
forward KazaAdim(playerid, token, adim);
forward BenzinTick();
new KrDurum[MAX_PLAYERS];            // 0 calismiyor, 1 paketi al, 2 teslim et
new KrVeh[MAX_PLAYERS], KrAl[MAX_PLAYERS], KrVer[MAX_PLAYERS];
// ---------- Ek: gunluk odul, para gonder, arac takasi, banka faizi ----------
new Gunluk[MAX_PLAYERS], GunSeri[MAX_PLAYERS];                       // son odul gunu, ust uste gun sayisi
new Xp[MAX_PLAYERS];                                                  // oyuncu seviyesi icin deneyim puani
new PrBorc[MAX_PROPS], PtFatura[5] = {100, 150, 120, 400, 200};      // mulk fatura borcu / saatlik ucret (tip sirasiyla)
new MkSahip[MAX_MEKAN][MAX_PLAYER_NAME], MkKasa[MAX_MEKAN];          // oyuncu mekan sahipligi
new Float:KirX = 1941.6, Float:KirY = -1778.5, Float:KirZ = 13.64, KirPick = -1, Text3D:KirLab = Text3D:INVALID_3DTEXT_ID;
new KirVeh[MAX_PLAYERS], KirBit[MAX_PLAYERS], KirUyar[MAX_PLAYERS];  // kiralik arac
new RadarAcik[MAX_PLAYERS], RadarSon[MAX_PLAYERS];
new Hisse[MAX_PLAYERS][4], HsFiyat[4] = {120, 300, 80, 450}, HsEski[4] = {120, 300, 80, 450};
new Kacak[MAX_PLAYERS], KacakIs[MAX_PLAYERS];
new TkTeklif[MAX_PLAYERS], TkAraci[MAX_PLAYERS], TkKarsi[MAX_PLAYERS], TkFiyat[MAX_PLAYERS], TkSure[MAX_PLAYERS];   // takas teklifi (alicida tutulur)
new Text3D:DutyLabel[MAX_PLAYERS];
new PlayerText:UI[MAX_PLAYERS][UI_MAX];
new UIn[MAX_PLAYERS];
new DlgMap[MAX_PLAYERS][MAX_DEPTS];

new CurWeather = 10, CurHour = 12, ServerStart;

new LvlTitle[16][] = {
    "Oyuncu", "Oyuncu", "Oyuncu", "Oyuncu", "Oyuncu", "Ticket Destek", "Kontrol", "Rapor",
    "Manager Admin", "The Vice Chief Admin", "The Chef Admin", "Responsible Admin",
    "Minister Admin", "Project Staff Manager", "The Project Manager", "Project Producer"
};

// ---------- Departmanlar (dinamik) ----------
new bool:DeptUsed[MAX_DEPTS];
new DeptName[MAX_DEPTS][24];
new DeptPay[MAX_DEPTS];
new DeptSkin[MAX_DEPTS];
new DeptLeader[MAX_DEPTS][MAX_PLAYER_NAME];
new bool:DeptAlim[MAX_DEPTS];   // personel alimi acik mi (depts.cfg icinde kayitli)

// ---------- Galeri ----------
new GCName[GAL_CARS][] = {"Sultan","Elegy","Jester","Banshee","Flash","Uranus","Infernus","Turismo","Bullet","Cheetah","Comet","Buffalo"};
new GCModel[GAL_CARS]  = {560,562,559,429,565,558,411,451,541,415,480,402};
new GCPrice[GAL_CARS]  = {450000,500000,480000,750000,420000,430000,900000,850000,800000,700000,650000,600000};
new GCSpd[GAL_CARS]    = {92,90,88,91,85,84,96,97,95,93,88,86};
new GCAcc[GAL_CARS]    = {85,84,82,90,80,79,94,95,93,89,83,82};
new GCBrk[GAL_CARS]    = {78,80,75,82,74,72,85,86,84,80,76,75};
new GCGrip[GAL_CARS]   = {88,87,86,85,84,83,90,91,89,88,84,83};

// ---------- Mulkler ----------
new Float:PrX[MAX_PROPS], Float:PrY[MAX_PROPS], Float:PrZ[MAX_PROPS];
new PrPrice[MAX_PROPS];
new PrOwner[MAX_PROPS][MAX_PLAYER_NAME];
new bool:PrUsed[MAX_PROPS];
new PrPickup[MAX_PROPS];
new Text3D:PrLabel[MAX_PROPS];
new PrLock[MAX_PROPS], PrType[MAX_PROPS], PrExit[MAX_PROPS];

forward PayDay();
forward FaizTick();
forward SecTick();
forward NpcTick();
forward SrvAdim(playerid, token);
forward GpsTick();
forward SpeedTick();
forward FastTick();
forward GhostShow(playerid, vw);
forward GalSpin();
forward EndTest(playerid);

// =====================================================
//  YARDIMCI
// =====================================================
stock HashPass(const s[])
{
    new h = 5381;
    for(new i = 0; s[i]; i++) h = ((h << 5) + h) + s[i];
    return h;
}

stock GetField(const src[], idx, dest[], size = sizeof dest)
{
    new cur = 0, j = 0;
    dest[0] = 0;
    for(new i = 0; src[i]; i++)
    {
        if(src[i] <= ' ')
        {
            if(cur == idx) break;
            cur++;
            continue;
        }
        if(cur == idx && j < size - 1) { dest[j++] = src[i]; dest[j] = 0; }
    }
}

stock SplitCmd(const text[], cmd[], prm[])
{
    new i = 0, j = 0;
    while(text[i] && text[i] != ' ' && j < 31) cmd[j++] = text[i++];
    cmd[j] = 0;
    while(text[i] == ' ') i++;
    j = 0;
    while(text[i] && j < 127) prm[j++] = text[i++];
    prm[j] = 0;
}

stock Need(playerid, lvl)
{
    if(P[playerid][pLevel] < lvl)
    {
        new s[64];
        format(s, sizeof s, "Bu islem icin Level %d gerekir.", lvl);
        SendClientMessage(playerid, C_RED, s);
        return 0;
    }
    return 1;
}

stock ValidTarget(id)
{
    return (id >= 0 && id < MAX_PLAYERS && IsPlayerConnected(id) && P[id][pLogged]);
}

stock ResetP(playerid)
{
    P[playerid][pHash] = 0; P[playerid][pLevel] = 0; P[playerid][pCash] = 0;
    P[playerid][pSkin] = 29; P[playerid][pAge] = 18; P[playerid][pGender] = 0;
    P[playerid][pDept] = 0; P[playerid][pRank] = 0; P[playerid][pBank] = 0; P[playerid][pWarns] = 0;
    P[playerid][pLogged] = false; P[playerid][pDuty] = false; P[playerid][pMuted] = false;
    P[playerid][pFly] = false; P[playerid][pGod] = false;
    P[playerid][pRestore] = false; P[playerid][pSpec] = false;
    P[playerid][pOldSkin] = 29; P[playerid][pInProp] = -1; P[playerid][pTries] = 0;
    P[playerid][pMode] = 0; P[playerid][pSel] = -1; P[playerid][pGalIdx] = 0;
    P[playerid][pGalVeh] = 0; P[playerid][pTestVeh] = 0;
    P[playerid][pInMek] = -1; P[playerid][pTmp] = 0; P[playerid][pShop] = -1; P[playerid][pDocs] = 0;
    P[playerid][pLastTick] = 0; P[playerid][pPickDlg] = false; P[playerid][pCiv] = 29;
    P[playerid][pSX] = 0.0; P[playerid][pSY] = 0.0; P[playerid][pSZ] = 0.0; P[playerid][pGalAng] = 0.0;
    P[playerid][pJet] = false; P[playerid][pEsp] = false; P[playerid][pGhost] = false; P[playerid][pAtmIn] = false;
    P[playerid][pJail] = 0; P[playerid][pPage] = 0; P[playerid][pListe] = 0; P[playerid][pSInt] = 0; P[playerid][pSVW] = 0;
    P[playerid][pModVeh] = 0; P[playerid][pModLast] = 0;
    UIn[playerid] = 0;
}

// =====================================================
//  DEPARTMANLAR
// =====================================================
stock SetDept(id, const name[], pay, skin)
{
    DeptUsed[id] = true;
    strmid(DeptName[id], name, 0, strlen(name), 24);
    DeptPay[id] = pay;
    DeptSkin[id] = skin;
    DeptLeader[id][0] = 0;
    DeptAlim[id] = false;
}

stock DefaultDepts()
{
    SetDept(0, "Sivil", 500, 29);
    SetDept(1, "Polis", 3000, 280);
    SetDept(2, "FBI", 4000, 286);
    SetDept(3, "Ordu", 3500, 287);
    SetDept(4, "Hastane", 2500, 274);
    SetDept(5, "Belediye", 2000, 17);
    SetDept(6, "Medya", 1800, 227);
}

stock SaveDepts()
{
    new File:h = fopen("depts.cfg", io_write);
    if(!h) return;
    new s[160], ld[MAX_PLAYER_NAME];
    for(new i = 0; i < MAX_DEPTS; i++)
    {
        if(!DeptUsed[i]) continue;
        if(DeptLeader[i][0]) format(ld, sizeof ld, "%s", DeptLeader[i]);
        else format(ld, sizeof ld, "-");
        format(s, sizeof s, "%d %d %d %s %s %d\r\n", i, DeptPay[i], DeptSkin[i], DeptName[i], ld, DeptAlim[i] ? 1 : 0);
        fwrite(h, s);
    }
    fclose(h);
}

stock LoadDepts()
{
    new File:h = fopen("depts.cfg", io_read);
    if(!h) { DefaultDepts(); SaveDepts(); return; }
    new line[160], v[32], c = 0;
    while(fread(h, line))
    {
        GetField(line, 0, v); new id = strval(v);
        if(id < 0 || id >= MAX_DEPTS) continue;
        GetField(line, 1, v); DeptPay[id] = strval(v);
        GetField(line, 2, v); DeptSkin[id] = strval(v);
        GetField(line, 3, v); strmid(DeptName[id], v, 0, strlen(v), 24);
        GetField(line, 4, v);
        if(v[0] == '-' || !v[0]) DeptLeader[id][0] = 0;
        else strmid(DeptLeader[id], v, 0, strlen(v), MAX_PLAYER_NAME);
        GetField(line, 5, v);
        DeptAlim[id] = (v[0] != 0 && strval(v) == 1);
        DeptUsed[id] = true;
        c++;
    }
    fclose(h);
    if(!c) { DefaultDepts(); SaveDepts(); }
    DeptUsed[0] = true;
}

// =====================================================
//  OYUNCU DOSYASI
// =====================================================
// Hesap dosyasi: eski Users/Ad.ini varsa onu, yoksa scriptfiles/u_Ad.ini kullanir
stock PlayerFile(playerid, dest[], size = sizeof dest)
{
    format(dest, size, "u_%s.ini", PN[playerid]);
    if(fexist(dest)) return 1;
    new old[64];
    format(old, sizeof old, "Users/%s.ini", PN[playerid]);
    if(fexist(old)) format(dest, size, "%s", old);
    return 1;
}

stock SavePlayer(playerid)
{
    if(!P[playerid][pLogged]) return;
    new f[64], s[200];
    PlayerFile(playerid, f);
    new File:h = fopen(f, io_write);
    if(h)
    {
        format(s, sizeof s, "%d %d %d %d %d %d %d %d %d %d %d %d %d %d", P[playerid][pHash], P[playerid][pLevel],
            GetPlayerMoney(playerid), P[playerid][pSkin], P[playerid][pAge], P[playerid][pGender],
            P[playerid][pDept], P[playerid][pRank], P[playerid][pBank], P[playerid][pDocs], P[playerid][pCiv], Gunluk[playerid], GunSeri[playerid], Xp[playerid]);
        fwrite(h, s);
        fclose(h);
    }
    else
    {
        printf("[HATA] Hesap dosyasi yazilamadi: %s", f);
        SendClientMessage(playerid, C_RED, "HATA: Hesabin kaydedilemedi, yetkiliye bildir.");
    }
}

stock LoadPlayer(playerid)
{
    new f[64], line[200], v[24];
    PlayerFile(playerid, f);
    new File:h = fopen(f, io_read);
    if(!h) return 0;
    fread(h, line);
    fclose(h);
    GetField(line, 0, v); P[playerid][pHash]   = strval(v);
    GetField(line, 1, v); P[playerid][pLevel]  = strval(v);
    GetField(line, 2, v); P[playerid][pCash]   = strval(v);
    GetField(line, 3, v); P[playerid][pSkin]   = strval(v);
    GetField(line, 4, v); P[playerid][pAge]    = strval(v);
    GetField(line, 5, v); P[playerid][pGender] = strval(v);
    GetField(line, 6, v); P[playerid][pDept]   = strval(v);
    GetField(line, 7, v); P[playerid][pRank]   = strval(v);
    GetField(line, 8, v); P[playerid][pBank]   = strval(v);
    GetField(line, 9, v); P[playerid][pDocs]   = strval(v);
    GetField(line, 10, v); P[playerid][pCiv]   = v[0] ? strval(v) : P[playerid][pSkin];
    GetField(line, 11, v); Gunluk[playerid]    = strval(v);
    GetField(line, 12, v); GunSeri[playerid]   = strval(v);
    GetField(line, 13, v); Xp[playerid]        = strval(v);
    return 1;
}

// ---------- seviye (XP) ----------
stock XpLevel(xp)
{
    new l = 1;
    while(xp >= 50 * l * l && l < 50) l++;
    return l;
}

stock XpVer(playerid, n)
{
    new eski = XpLevel(Xp[playerid]), s[96];
    Xp[playerid] += n;
    new yeni = XpLevel(Xp[playerid]);
    if(yeni > eski)
    {
        GivePlayerMoney(playerid, yeni * 500);
        format(s, sizeof s, "[SEVIYE] Seviye atladin! Yeni seviyen: %d (+$%d bonus)", yeni, yeni * 500);
        SendClientMessage(playerid, C_GREEN, s);
        PlayerPlaySound(playerid, 1058, 0.0, 0.0, 0.0);
    }
}

// ban kaydi (banlist.txt: isim|ip|admin|tarih)
stock BanKaydet(t, const kim[])
{
    new ip[20], ln[128], h, mi, se, d, mo, y;
    GetPlayerIp(t, ip, sizeof ip);
    gettime(h, mi, se);
    getdate(y, mo, d);
    format(ln, sizeof ln, "%s|%s|%s|%02d.%02d.%d %02d:%02d\r\n", PN[t], ip, kim, d, mo, y, h, mi);
    new File:f = fopen("banlist.txt", io_append);
    if(f) { fwrite(f, ln); fclose(f); }
}

// =====================================================
//  YARDIMCI (konum / parcalama)
// =====================================================
stock Float:FrontX(Float:x, Float:a, Float:d) return x - d * floatsin(a, degrees);
stock Float:FrontY(Float:y, Float:a, Float:d) return y + d * floatcos(a, degrees);

stock GetPiece(const src[], idx, dest[], size = sizeof dest)
{
    dest[0] = 0;
    new cur = 0, j = 0;
    for(new i = 0; src[i]; i++)
    {
        if(src[i] == '\n' || src[i] == '\r') break;
        if(src[i] == '|')
        {
            if(cur == idx) break;
            cur++;
            continue;
        }
        if(cur == idx && j < size - 1) { dest[j++] = src[i]; dest[j] = 0; }
    }
}

stock UnderToSpace(str[])
{
    for(new i = 0; str[i]; i++) if(str[i] == '_') str[i] = ' ';
}

// =====================================================
//  MULK SISTEMI  (mulk.dat)
//  Satir: id|kilit|sahip|fiyat|x|y|z|tip
//  sahip yoksa "-" | kilit: 0 = herkes girebilir, 1 = sadece sahip
//  tip: 0 Kucuk Ev, 1 Orta Ev, 2 Daire, 3 Villa, 4 Kosk
// =====================================================
new PtName[MULK_TIPS][12] = {"Kucuk Ev", "Orta Ev", "Daire", "Villa", "Kosk"};
new PtInt[MULK_TIPS] = {3, 2, 1, 8, 5};
new Float:PtX[MULK_TIPS] = {2496.05, 2454.72, 244.41, 2807.62, 1260.64};
new Float:PtY[MULK_TIPS] = {-1692.08, -1700.84, 305.03, -1173.92, -785.37};
new Float:PtZ[MULK_TIPS] = {1014.74, 1013.51, 999.15, 1025.57, 1091.91};
new Float:PtA[MULK_TIPS] = {180.0, 0.0, 270.0, 0.0, 90.0};

stock SetPropIcon(playerid, id)
{
    RemovePlayerMapIcon(playerid, id);
    // haritayi doldurmamak icin sadece oyuncunun kendi evi gosterilir
    if(!PrUsed[id] || !PrOwner[id][0] || strcmp(PrOwner[id], PN[playerid], true)) return;
    SetPlayerMapIcon(playerid, id, PrX[id], PrY[id], PrZ[id], MI_PROP_FREE, 0, MAPICON_GLOBAL);
}

stock ShowPropIcons(playerid)
{
    for(new i = 0; i < MAX_PROPS; i++) SetPropIcon(playerid, i);
}

stock SaveProps()
{
    new File:h = fopen("mulk.dat", io_write);
    if(!h) return;
    new s[160], ow[MAX_PLAYER_NAME];
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(!PrUsed[i]) continue;
        if(PrOwner[i][0]) format(ow, sizeof ow, "%s", PrOwner[i]);
        else format(ow, sizeof ow, "-");
        format(s, sizeof s, "%d|%d|%s|%d|%.2f|%.2f|%.2f|%d\r\n", i, PrLock[i], ow, PrPrice[i], PrX[i], PrY[i], PrZ[i], PrType[i]);
        fwrite(h, s);
    }
    fclose(h);
}

stock RefreshProp(id)
{
    if(PrPickup[id] != -1) DestroyPickup(PrPickup[id]);
    PrPickup[id] = -1;
    if(PrExit[id] != -1) DestroyPickup(PrExit[id]);
    PrExit[id] = -1;
    Delete3DTextLabel(PrLabel[id]);
    PrLabel[id] = Text3D:INVALID_3DTEXT_ID;
    if(!PrUsed[id])
    {
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p)) RemovePlayerMapIcon(p, id);
        return;
    }
    new s[128], t = PrType[id];
    if(PrOwner[id][0])
    {
        PrPickup[id] = CreatePickup(1272, 1, PrX[id], PrY[id], PrZ[id], 0);
        format(s, sizeof s, "MULK #%d (%s)\nSahibi: %s", id, PtName[t], PrOwner[id]);
        PrLabel[id] = Create3DTextLabel(s, C_RED, PrX[id], PrY[id], PrZ[id] + 0.8, 20.0, 0, 0);
    }
    else
    {
        PrPickup[id] = CreatePickup(1273, 1, PrX[id], PrY[id], PrZ[id], 0);
        format(s, sizeof s, "SATILIK %s #%d\nFiyat: $%d\nOka yuru veya /satinal", PtName[t], id, PrPrice[id]);
        PrLabel[id] = Create3DTextLabel(s, C_GREEN, PrX[id], PrY[id], PrZ[id] + 0.8, 20.0, 0, 0);
    }
    PrExit[id] = CreatePickup(1318, 1, PtX[t], PtY[t], PtZ[t], id + 1);
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(IsPlayerConnected(p) && P[p][pLogged]) SetPropIcon(p, id);
}

stock LoadProps()
{
    new File:h = fopen("mulk.dat", io_read);
    if(!h) return;
    new line[160], v[32];
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new id = strval(v);
        if(id < 0 || id >= MAX_PROPS) continue;
        GetPiece(line, 1, v); PrLock[id] = strval(v) ? 1 : 0;
        GetPiece(line, 2, v);
        if(v[0] == '-' || !v[0]) PrOwner[id][0] = 0;
        else strmid(PrOwner[id], v, 0, strlen(v), MAX_PLAYER_NAME);
        GetPiece(line, 3, v); PrPrice[id] = strval(v);
        GetPiece(line, 4, v); PrX[id] = floatstr(v);
        GetPiece(line, 5, v); PrY[id] = floatstr(v);
        GetPiece(line, 6, v); PrZ[id] = floatstr(v);
        GetPiece(line, 7, v); PrType[id] = strval(v);
        if(PrType[id] < 0 || PrType[id] >= MULK_TIPS) PrType[id] = 0;
        PrUsed[id] = true;
        RefreshProp(id);
    }
    fclose(h);
}

stock NearProp(playerid)
{
    if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return -1;
    for(new i = 0; i < MAX_PROPS; i++)
        if(PrUsed[i] && IsPlayerInRangeOfPoint(playerid, 3.0, PrX[i], PrY[i], PrZ[i])) return i;
    return -1;
}

stock CountProps(const name[])
{
    new c = 0;
    for(new i = 0; i < MAX_PROPS; i++)
        if(PrUsed[i] && PrOwner[i][0] && !strcmp(PrOwner[i], name, true)) c++;
    return c;
}

stock BuyProp(playerid, id)
{
    if(id < 0 || id >= MAX_PROPS || !PrUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz mulk.");
    if(PrOwner[id][0]) return SendClientMessage(playerid, C_RED, "Bu mulk zaten satilmis.");
    if(CountProps(PN[playerid]) >= PROP_LIMIT) return SendClientMessage(playerid, C_RED, "En fazla 2 mulk alabilirsin.");
    if(GetPlayerMoney(playerid) < PrPrice[id]) return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
    GivePlayerMoney(playerid, -PrPrice[id]);
    strmid(PrOwner[id], PN[playerid], 0, strlen(PN[playerid]), MAX_PLAYER_NAME);
    PrLock[id] = 0;
    RefreshProp(id);
    SaveProps();
    new s[96];
    format(s, sizeof s, "Mulk #%d satin alindi! ($%d) Girmek icin oka yuru veya /gir", id, PrPrice[id]);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock SellProp(playerid, id)
{
    if(id < 0 || id >= MAX_PROPS || !PrUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz mulk.");
    if(strcmp(PrOwner[id], PN[playerid], true)) return SendClientMessage(playerid, C_RED, "Bu mulk senin degil.");
    new back = PrPrice[id] * 70 / 100, s[96];
    GivePlayerMoney(playerid, back);
    PrOwner[id][0] = 0;
    PrLock[id] = 0;
    RefreshProp(id);
    SaveProps();
    format(s, sizeof s, "Mulku sattin, geri odeme: $%d", back);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock EnterProp(playerid, id)
{
    if(id < 0 || id >= MAX_PROPS || !PrUsed[id]) return 1;
    if(IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, C_RED, "Aractayken iceri giremezsin.");
    if(!PrOwner[id][0]) return SendClientMessage(playerid, C_RED, "Bu mulk satilik. Once satin al.");
    new mine = (strcmp(PrOwner[id], PN[playerid], true) == 0), t = PrType[id];
    if(!mine && PrLock[id]) return SendClientMessage(playerid, C_RED, "Bu mulk kilitli.");
    if(mine && PrBorc[id] >= PtFatura[t] * 3) return SendClientMessage(playerid, C_RED, "Fatura borcun yuzunden ev kilitlendi. Ode: /faturaode [mulk no]");
    P[playerid][pInProp] = id;
    SetPlayerInterior(playerid, PtInt[t]);
    SetPlayerVirtualWorld(playerid, id + 1);
    SetPlayerPos(playerid, FrontX(PtX[t], PtA[t], 1.6), FrontY(PtY[t], PtA[t], 1.6), PtZ[t]);
    SetPlayerFacingAngle(playerid, PtA[t]);
    SetCameraBehindPlayer(playerid);
    return 1;
}

stock ExitProp(playerid)
{
    new id = P[playerid][pInProp];
    if(id < 0 || id >= MAX_PROPS) return SendClientMessage(playerid, C_RED, "Bir mulkun icinde degilsin.");
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, PrX[id], PrY[id], PrZ[id]);
    P[playerid][pInProp] = -1;
    return 1;
}

// =====================================================
//  MEKAN SISTEMI  (departman binalari + marketler + kumar odalari)  -> mekan.cfg
//  Hepsine yuruyerek girilir (ok), icinde alim/kumar noktasi vardir, haritada gorunur.
// =====================================================
enum { IP_BELEDIYE, IP_POLIS, IP_FBI, IP_ORDU, IP_HASTANE, IP_MEDYA, IP_MARKET, IP_DRAGONS, IP_CALIGULA, IP_ALHAMBRA, IP_PIGPEN, IP_BERBER }
enum { SH_BELEDIYE, SH_POLIS, SH_FBI, SH_ORDU, SH_HASTANE, SH_MEDYA, SH_MARKET, SH_NONE, SH_AMMU }
enum { IK_HEAL, IK_ARMOR, IK_WEAPON, IK_DOC }

// Ic mekan sablonlari: interior id, giris noktasi (x,y,z,aci), alim/kumar noktasi (x,y,z)
new IPInt[IP_COUNT]      = {3,      6,      10,     1,      3,      3,      17,       10,      1, 17, 2, 2};
new Float:IPX[IP_COUNT]  = {389.80, 246.78, 246.40, 285.80, 288.70, 288.70, -25.88,   2016.10, 2233.60, 493.45, 1204.81, 411.63};
new Float:IPY[IP_COUNT]  = {173.80, 63.90,  110.80, -40.00, 169.30, 169.30, -185.87,  1017.10, 1714.10, -23.20, -13.60, -23.00};
new Float:IPZ[IP_COUNT]  = {1008.40, 1003.64, 1003.20, 1001.50, 1007.20, 1007.20, 1003.55, 996.88, 1012.40, 1000.68, 1000.92, 1001.80};
new Float:IPA[IP_COUNT]  = {90.0,   0.0,    0.0,    0.0,    0.0,    0.0,    0.0,      270.0,   180.0, 0.0, 0.0, 0.0};
new Float:IPAX[IP_COUNT] = {386.80, 246.78, 246.40, 285.80, 288.70, 288.70, -25.88,   2019.10, 2233.60, 493.45, 1204.81, 411.63};
new Float:IPAY[IP_COUNT] = {173.80, 66.90,  113.80, -37.00, 172.30, 172.30, -182.87,  1017.10, 1711.10, -20.20, -10.60, -20.00};
new Float:IPAZ[IP_COUNT] = {1008.40, 1003.64, 1003.20, 1001.50, 1007.20, 1007.20, 1003.55, 996.88, 1012.40, 1000.68, 1000.92, 1001.80};

new bool:MkUsed[MAX_MEKAN];
new MkType[MAX_MEKAN], MkDept[MAX_MEKAN], MkPre[MAX_MEKAN], MkShop[MAX_MEKAN], MkIcon[MAX_MEKAN];
new MkName[MAX_MEKAN][32];
new Float:MkX[MAX_MEKAN], Float:MkY[MAX_MEKAN], Float:MkZ[MAX_MEKAN], Float:MkA[MAX_MEKAN];
new Float:MkAX[MAX_MEKAN], Float:MkAY[MAX_MEKAN], Float:MkAZ[MAX_MEKAN];
new Float:MkCX[MAX_MEKAN], Float:MkCY[MAX_MEKAN], Float:MkCZ[MAX_MEKAN];   // kiyafet noktasi (bina ici)
new MkPickOut[MAX_MEKAN], MkPickIn[MAX_MEKAN], MkPickAlim[MAX_MEKAN];
new Text3D:MkLabOut[MAX_MEKAN], Text3D:MkLabIn[MAX_MEKAN], Text3D:MkLabAlim[MAX_MEKAN];
new MkPickRec[MAX_MEKAN], MkPickCloth[MAX_MEKAN];            // alim noktasi (giris yani) + kiyafet noktasi (ic)
new Text3D:MkLabRec[MAX_MEKAN], Text3D:MkLabCloth[MAX_MEKAN];

// ATM'ler  -> atm.cfg
new bool:AtmUsed[MAX_ATM];
new Float:AtmX[MAX_ATM], Float:AtmY[MAX_ATM], Float:AtmZ[MAX_ATM];
new AtmPick[MAX_ATM];
new Text3D:AtmLab[MAX_ATM];

// Alim katalogu: kurum, isim, fiyat, tur, deger, mermi, sadece_personel
enum E_ITEM { itShop, itName[24], itPrice, itKind, itVal, itAmmo, itRestrict }
new const ShopItems[][E_ITEM] =
{
    {SH_BELEDIYE, "Kimlik Karti",        250,   IK_DOC,    1,  0,   0},
    {SH_BELEDIYE, "Surucu Ehliyeti",     1500,  IK_DOC,    2,  0,   0},
    {SH_BELEDIYE, "Silah Ruhsati",       5000,  IK_DOC,    4,  0,   0},
    {SH_BELEDIYE, "Is Yeri Ruhsati",     8000,  IK_DOC,    8,  0,   0},

    {SH_POLIS,    "Coplu",               300,   IK_WEAPON, 3,  1,   1},
    {SH_POLIS,    "Colt .45",            2000,  IK_WEAPON, 22, 100, 1},
    {SH_POLIS,    "Pompali",             3500,  IK_WEAPON, 25, 50,  1},
    {SH_POLIS,    "MP5",                 5000,  IK_WEAPON, 29, 150, 1},
    {SH_POLIS,    "Celik Yelek",         1500,  IK_ARMOR,  100, 0,  1},

    {SH_FBI,      "Susturuculu Tabanca", 3000,  IK_WEAPON, 23, 100, 1},
    {SH_FBI,      "Desert Eagle",        4500,  IK_WEAPON, 24, 50,  1},
    {SH_FBI,      "MP5",                 5500,  IK_WEAPON, 29, 150, 1},
    {SH_FBI,      "M4",                  9000,  IK_WEAPON, 31, 200, 1},
    {SH_FBI,      "Celik Yelek",         1500,  IK_ARMOR,  100, 0,  1},

    {SH_ORDU,     "AK-47",               8000,  IK_WEAPON, 30, 200, 1},
    {SH_ORDU,     "M4",                  9000,  IK_WEAPON, 31, 200, 1},
    {SH_ORDU,     "Keskin Nisanci",      15000, IK_WEAPON, 34, 30,  1},
    {SH_ORDU,     "Celik Yelek",         2000,  IK_ARMOR,  100, 0,  1},
    {SH_ORDU,     "Parasut",             500,   IK_WEAPON, 46, 1,   1},

    {SH_HASTANE,  "Ilk Yardim (+50 can)", 400,  IK_HEAL,   50, 0,   0},
    {SH_HASTANE,  "Tam Tedavi",          900,   IK_HEAL,   100, 0,  0},
    {SH_HASTANE,  "Saglik Raporu",       600,   IK_DOC,    16, 0,   0},

    {SH_MEDYA,    "Kamera",              1200,  IK_WEAPON, 43, 36,  1},
    {SH_MEDYA,    "Basin Karti",         500,   IK_DOC,    32, 0,   0},

    {SH_MARKET,   "Su (+10 can)",        15,    IK_HEAL,   10, 0,   0},
    {SH_MARKET,   "Sandvic (+25 can)",   35,    IK_HEAL,   25, 0,   0},
    {SH_MARKET,   "Cicek",               50,    IK_WEAPON, 14, 1,   0},
    {SH_MARKET,   "Baston",              120,   IK_WEAPON, 15, 1,   0},
    {SH_MARKET,   "Sprey Boya",          250,   IK_WEAPON, 41, 200, 0},
    {SH_MARKET,   "Fotograf Makinesi",   600,   IK_WEAPON, 43, 36,  0},

    {SH_AMMU,     "Beyzbol Sopasi",      200,   IK_WEAPON, 5,  1,   0},
    {SH_AMMU,     "Colt .45",            3000,  IK_WEAPON, 22, 100, 0},
    {SH_AMMU,     "Desert Eagle",        6000,  IK_WEAPON, 24, 50,  0},
    {SH_AMMU,     "Pompali",             5000,  IK_WEAPON, 25, 50,  0},
    {SH_AMMU,     "Uzi",                 6500,  IK_WEAPON, 28, 150, 0},
    {SH_AMMU,     "MP5",                 8000,  IK_WEAPON, 29, 150, 0},
    {SH_AMMU,     "AK-47",               14000, IK_WEAPON, 30, 200, 0},
    {SH_AMMU,     "M4",                  16000, IK_WEAPON, 31, 200, 0},
    {SH_AMMU,     "Celik Yelek",         2500,  IK_ARMOR,  100, 0,  0}
};

new DocName[6][20] = {"Kimlik Karti", "Surucu Ehliyeti", "Silah Ruhsati", "Is Yeri Ruhsati", "Saglik Raporu", "Basin Karti"};

stock PresetShop(p)
{
    switch(p)
    {
        case IP_BELEDIYE: return SH_BELEDIYE;
        case IP_POLIS:    return SH_POLIS;
        case IP_FBI:      return SH_FBI;
        case IP_ORDU:     return SH_ORDU;
        case IP_HASTANE:  return SH_HASTANE;
        case IP_MEDYA:    return SH_MEDYA;
        case IP_MARKET:   return SH_MARKET;
    }
    return SH_NONE;
}

stock MekanDefaultIcon(type, shop, preset)
{
    if(type == MK_CASINO) return (preset == IP_DRAGONS) ? MI_CASINO2 : MI_CASINO;
    if(type == MK_CLUB) return MI_CLUB;
    if(type == MK_BERBER) return MI_BERBER;
    if(type == MK_SILAH) return MI_AMMU;
    switch(shop)
    {
        case SH_BELEDIYE: return MI_BELEDIYE;
        case SH_POLIS:    return MI_POLIS;
        case SH_FBI:      return MI_POLIS;
        case SH_ORDU:     return MI_ORDU;
        case SH_HASTANE:  return MI_HASTANE;
        case SH_MEDYA:    return MI_MEDYA;
        case SH_MARKET:   return MI_MARKET;
    }
    return MI_BELEDIYE;
}

stock SetMekanIcon(playerid, m)
{
    RemovePlayerMapIcon(playerid, MI_MK_BASE + m);
    if(!MkUsed[m]) return;
    SetPlayerMapIcon(playerid, MI_MK_BASE + m, MkX[m], MkY[m], MkZ[m], MkIcon[m], 0, MAPICON_GLOBAL);
}

stock SetAtmIcon(playerid, a)
{
    RemovePlayerMapIcon(playerid, MI_ATM_BASE + a);
    if(!AtmUsed[a]) return;
    SetPlayerMapIcon(playerid, MI_ATM_BASE + a, AtmX[a], AtmY[a], AtmZ[a], MI_ATM, 0, MAPICON_LOCAL);
}

stock ShowAllIcons(playerid)
{
    ShowPropIcons(playerid);
    for(new m = 0; m < MAX_MEKAN; m++) SetMekanIcon(playerid, m);
    for(new a = 0; a < MAX_ATM; a++) SetAtmIcon(playerid, a);
    SetPlayerMapIcon(playerid, MI_GALERI_SLOT, GAL_X, GAL_Y, GAL_Z, MI_GALERI, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 99, 1752.0, -1894.0, 13.55, 51, 0, MAPICON_GLOBAL);   // kurye isi
    SetPlayerMapIcon(playerid, 94, KirX, KirY, KirZ, 55, 0, MAPICON_GLOBAL);          // arac kiralama
}

stock RecText(d, dest[], size = sizeof dest)
{
    new nm[24];
    format(nm, sizeof nm, "%s", DeptName[d]);
    UnderToSpace(nm);
    if(DeptAlim[d]) format(dest, size, "%s ALIM\n{33CC33}ACIK {FFFFFF}- ustune yuruyerek katil", nm);
    else format(dest, size, "%s ALIM\n{FF3333}KAPALI", nm);
}

stock DefaultCloth(m)
{
    new pre = MkPre[m];
    new Float:dx = IPAX[pre] - IPX[pre], Float:dy = IPAY[pre] - IPY[pre];
    new Float:len = floatsqroot(dx * dx + dy * dy);
    if(len < 0.1) { dx = 1.0; dy = 0.0; len = 1.0; }
    MkCX[m] = IPAX[pre] + (-dy / len) * 2.0;
    MkCY[m] = IPAY[pre] + (dx / len) * 2.0;
    MkCZ[m] = IPAZ[pre];
}

stock RefreshMekan(m)
{
    NpcMekan(m);    // barmen, dansci, kumarci, berber
    if(MkPickOut[m] != -1) DestroyPickup(MkPickOut[m]);
    if(MkPickIn[m] != -1) DestroyPickup(MkPickIn[m]);
    if(MkPickAlim[m] != -1) DestroyPickup(MkPickAlim[m]);
    MkPickOut[m] = -1; MkPickIn[m] = -1; MkPickAlim[m] = -1;
    if(MkPickRec[m] != -1) DestroyPickup(MkPickRec[m]);
    if(MkPickCloth[m] != -1) DestroyPickup(MkPickCloth[m]);
    MkPickRec[m] = -1; MkPickCloth[m] = -1;
    Delete3DTextLabel(MkLabRec[m]);
    Delete3DTextLabel(MkLabCloth[m]);
    MkLabRec[m] = Text3D:INVALID_3DTEXT_ID;
    MkLabCloth[m] = Text3D:INVALID_3DTEXT_ID;
    Delete3DTextLabel(MkLabOut[m]);
    Delete3DTextLabel(MkLabIn[m]);
    Delete3DTextLabel(MkLabAlim[m]);
    MkLabOut[m] = Text3D:INVALID_3DTEXT_ID;
    MkLabIn[m] = Text3D:INVALID_3DTEXT_ID;
    MkLabAlim[m] = Text3D:INVALID_3DTEXT_ID;
    if(!MkUsed[m])
    {
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p)) RemovePlayerMapIcon(p, MI_MK_BASE + m);
        return;
    }
    new s[128], pre = MkPre[m], vw = MK_VW + m, col = 0x33CCFFFF;
    if(MkType[m] == MK_MARKET) col = 0x66FF66FF;
    else if(MkType[m] == MK_CASINO) col = 0xFFCC00FF;
    else if(MkType[m] == MK_CLUB) col = 0xFF66CCFF;
    else if(MkType[m] == MK_BERBER) col = 0xFFFFFFFF;
    else if(MkType[m] == MK_SILAH) col = 0xFF5533FF;
    MkPickOut[m] = CreatePickup(1318, 1, MkX[m], MkY[m], MkZ[m], 0);
    if(MkType[m] == MK_MARKET) format(s, sizeof s, "%s\n{FFFFFF}Market - girmek icin oka yuru", MkName[m]);
    else if(MkType[m] == MK_CASINO) format(s, sizeof s, "%s\n{FFFFFF}Kumar odasi - girmek icin oka yuru", MkName[m]);
    else format(s, sizeof s, "%s\n{FFFFFF}Girmek icin oka yuru", MkName[m]);
    MkLabOut[m] = Create3DTextLabel(s, col, MkX[m], MkY[m], MkZ[m] + 0.8, 20.0, 0, 0);
    MkPickIn[m] = CreatePickup(1318, 1, IPX[pre], IPY[pre], IPZ[pre], vw);
    MkLabIn[m] = Create3DTextLabel("CIKIS\n{FFFFFF}Cikmak icin oka yuru veya /cik", col, IPX[pre], IPY[pre], IPZ[pre] + 0.8, 12.0, vw, 0);
    if(MkType[m] != MK_CLUB && MkType[m] != MK_BERBER)   // club ve berberde islem NPC'nin yaninda
    {
        MkPickAlim[m] = CreatePickup(1239, 1, MkAX[m], MkAY[m], MkAZ[m], vw);
        if(MkType[m] == MK_CASINO) MkLabAlim[m] = Create3DTextLabel("KUMAR\n{FFFFFF}Yaklas veya /kumar", col, MkAX[m], MkAY[m], MkAZ[m] + 0.8, 12.0, vw, 0);
        else MkLabAlim[m] = Create3DTextLabel("SATIN AL\n{FFFFFF}Yaklas veya /alim", col, MkAX[m], MkAY[m], MkAZ[m] + 0.8, 12.0, vw, 0);
    }
    if(MkType[m] == MK_DEPT && MkDept[m] >= 1 && MkDept[m] < MAX_DEPTS && DeptUsed[MkDept[m]])
    {
        new rt[96], Float:rx = FrontX(MkX[m], MkA[m] + 90.0, 2.5), Float:ry = FrontY(MkY[m], MkA[m] + 90.0, 2.5);
        RecText(MkDept[m], rt);
        MkPickRec[m] = CreatePickup(1239, 1, rx, ry, MkZ[m], 0);
        MkLabRec[m] = Create3DTextLabel(rt, DeptAlim[MkDept[m]] ? 0x33CC33FF : 0xFF3333FF, rx, ry, MkZ[m] + 0.8, 15.0, 0, 0);
        MkPickCloth[m] = CreatePickup(1275, 1, MkCX[m], MkCY[m], MkCZ[m], vw);
        MkLabCloth[m] = Create3DTextLabel("KIYAFET\n{FFFFFF}Uniforma giy / sivil giy", col, MkCX[m], MkCY[m], MkCZ[m] + 0.8, 12.0, vw, 0);
    }
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(IsPlayerConnected(p) && P[p][pLogged]) SetMekanIcon(p, m);
}

stock SaveMekans()
{
    new File:h = fopen("mekan.cfg", io_write);
    if(!h) return;
    new s[260];
    for(new m = 0; m < MAX_MEKAN; m++)
    {
        if(!MkUsed[m]) continue;
        format(s, sizeof s, "%d|%d|%d|%d|%d|%d|%.2f|%.2f|%.2f|%.1f|%.2f|%.2f|%.2f|%s|%.2f|%.2f|%.2f\r\n", m, MkType[m], MkDept[m], MkPre[m], MkShop[m], MkIcon[m],
            MkX[m], MkY[m], MkZ[m], MkA[m], MkAX[m], MkAY[m], MkAZ[m], MkName[m], MkCX[m], MkCY[m], MkCZ[m]);
        fwrite(h, s);
    }
    fclose(h);
}

stock AddMekan(type, dept, preset, shop, const name[], Float:x, Float:y, Float:z, Float:a)
{
    new id = -1;
    for(new i = 0; i < MAX_MEKAN; i++) if(!MkUsed[i]) { id = i; break; }
    if(id == -1) return -1;
    MkUsed[id] = true;
    MkType[id] = type; MkDept[id] = dept; MkPre[id] = preset; MkShop[id] = shop;
    MkIcon[id] = MekanDefaultIcon(type, shop, preset);
    strmid(MkName[id], name, 0, strlen(name), 32);
    MkX[id] = x; MkY[id] = y; MkZ[id] = z; MkA[id] = a;
    MkAX[id] = IPAX[preset]; MkAY[id] = IPAY[preset]; MkAZ[id] = IPAZ[preset];
    DefaultCloth(id);
    RefreshMekan(id);
    return id;
}

stock DefaultMekans()
{
    if(DeptUsed[5]) AddMekan(MK_DEPT, 5, IP_BELEDIYE, SH_BELEDIYE, "Belediye", 1481.0, -1768.3, 18.8, 0.0);
    if(DeptUsed[1]) AddMekan(MK_DEPT, 1, IP_POLIS, SH_POLIS, "Polis Departmani", 1554.7, -1675.6, 16.2, 90.0);
    if(DeptUsed[2]) AddMekan(MK_DEPT, 2, IP_FBI, SH_FBI, "FBI Merkezi", 1476.0, -1696.0, 14.0, 180.0);
    if(DeptUsed[3]) AddMekan(MK_DEPT, 3, IP_ORDU, SH_ORDU, "Ordu Karargahi", 2745.0, -2453.0, 13.6, 90.0);
    if(DeptUsed[4]) AddMekan(MK_DEPT, 4, IP_HASTANE, SH_HASTANE, "All Saints Hastanesi", 1177.9, -1323.9, 14.0, 270.0);
    if(DeptUsed[6]) AddMekan(MK_DEPT, 6, IP_MEDYA, SH_MEDYA, "Medya Merkezi", 1486.0, -1696.0, 14.0, 180.0);
    AddMekan(MK_MARKET, 0, IP_MARKET, SH_MARKET, "Market Commerce", 1352.4, -1758.3, 13.5, 0.0);
    AddMekan(MK_MARKET, 0, IP_MARKET, SH_MARKET, "Market Idlewood", 1928.7, -1776.3, 13.5, 0.0);
    AddMekan(MK_CASINO, 0, IP_DRAGONS, SH_NONE, "Four Dragons Casino", 2019.3, 1007.7, 10.8, 0.0);
    AddMekan(MK_CASINO, 0, IP_CALIGULA, SH_NONE, "Caligula Casino", 2196.9, 1677.0, 12.4, 0.0);
    SaveMekans();
}

// Yeni yerler: mevcut kayitlara bir kez eklenir
stock EkMekanlar()
{
    if(fexist("mekan_v11.cfg")) return;
    AddMekan(MK_BERBER, 0, IP_BERBER, SH_NONE, "Berber Idlewood", 2070.6, -1793.8, 13.55, 270.0);
    AddMekan(MK_BERBER, 0, IP_BERBER, SH_NONE, "Berber Marina", 824.0, -1588.3, 13.55, 0.0);
    AddMekan(MK_SILAH, 0, IP_ORDU, SH_AMMU, "Ammu-Nation Market", 1368.9, -1279.8, 13.55, 270.0);
    AddMekan(MK_SILAH, 0, IP_ORDU, SH_AMMU, "Ammu-Nation Willowfield", 2400.4, -1981.9, 13.55, 180.0);
    AddMekan(MK_CLUB, 0, IP_ALHAMBRA, SH_NONE, "Alhambra Club", 1836.9, -1682.4, 13.35, 270.0);
    AddMekan(MK_CLUB, 0, IP_PIGPEN, SH_NONE, "Pig Pen Club", 2421.4, -1219.3, 25.55, 0.0);
    SaveMekans();
    new File:h = fopen("mekan_v11.cfg", io_write);
    if(h) { fwrite(h, "1"); fclose(h); }
}

stock LoadMekans()
{
    new File:h = fopen("mekan.cfg", io_read);
    if(!h) { DefaultMekans(); return; }
    new line[260], v[40];
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new id = strval(v);
        if(id < 0 || id >= MAX_MEKAN) continue;
        GetPiece(line, 1, v); MkType[id] = strval(v);
        GetPiece(line, 2, v); MkDept[id] = strval(v);
        GetPiece(line, 3, v); MkPre[id] = strval(v);
        if(MkPre[id] < 0 || MkPre[id] >= IP_COUNT) MkPre[id] = IP_BELEDIYE;
        GetPiece(line, 4, v); MkShop[id] = strval(v);
        GetPiece(line, 5, v); MkIcon[id] = strval(v);
        GetPiece(line, 6, v); MkX[id] = floatstr(v);
        GetPiece(line, 7, v); MkY[id] = floatstr(v);
        GetPiece(line, 8, v); MkZ[id] = floatstr(v);
        GetPiece(line, 9, v); MkA[id] = floatstr(v);
        GetPiece(line, 10, v); MkAX[id] = floatstr(v);
        GetPiece(line, 11, v); MkAY[id] = floatstr(v);
        GetPiece(line, 12, v); MkAZ[id] = floatstr(v);
        GetPiece(line, 13, v);
        strmid(MkName[id], v, 0, strlen(v), 32);
        GetPiece(line, 14, v); MkCX[id] = floatstr(v);
        GetPiece(line, 15, v); MkCY[id] = floatstr(v);
        GetPiece(line, 16, v); MkCZ[id] = floatstr(v);
        if(MkCX[id] == 0.0 && MkCY[id] == 0.0) DefaultCloth(id);
        MkUsed[id] = true;
        RefreshMekan(id);
    }
    fclose(h);
}

stock MekanEnter(playerid, m)
{
    if(m < 0 || m >= MAX_MEKAN || !MkUsed[m]) return 1;
    if(IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, C_RED, "Aractayken iceri giremezsin.");
    new pre = MkPre[m];
    P[playerid][pInMek] = m;
    SetPlayerInterior(playerid, IPInt[pre]);
    SetPlayerVirtualWorld(playerid, MK_VW + m);
    SetPlayerPos(playerid, FrontX(IPX[pre], IPA[pre], 1.6), FrontY(IPY[pre], IPA[pre], 1.6), IPZ[pre]);
    SetPlayerFacingAngle(playerid, IPA[pre]);
    SetCameraBehindPlayer(playerid);
    new s[64];
    format(s, sizeof s, "~y~%s", MkName[m]);
    GameTextForPlayer(playerid, s, 2500, 4);
    return 1;
}

stock MekanExit(playerid)
{
    new m = P[playerid][pInMek];
    if(m < 0 || m >= MAX_MEKAN) return SendClientMessage(playerid, C_RED, "Bir mekanin icinde degilsin.");
    P[playerid][pInMek] = -1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, FrontX(MkX[m], MkA[m] + 180.0, 1.5), FrontY(MkY[m], MkA[m] + 180.0, 1.5), MkZ[m]);
    SetPlayerFacingAngle(playerid, MkA[m] + 180.0);
    SetCameraBehindPlayer(playerid);
    return 1;
}

stock MekanRemove(m)
{
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(IsPlayerConnected(p) && P[p][pInMek] == m) MekanExit(p);
    MkUsed[m] = false;
    RefreshMekan(m);
    SaveMekans();
}


// =====================================================
//  PERSONEL ALIMI (departman) + KIYAFET NOKTASI
//  /alimac /alimkapat -> sadece adminler (L12+) ve o departmanin lideri
//  Bina girisinin yanindaki ALIM noktasina yuruyen oyuncu, alim aciksa katilir.
//  Bina icindeki KIYAFET noktasi uniforma <-> sivil kiyafet degistirir.
// =====================================================
stock CanManageAlim(playerid, d)
{
    if(P[playerid][pLevel] >= ALIM_ADMIN_LVL) return 1;
    if(d >= 1 && P[playerid][pDept] == d && DeptLeader[d][0] && !strcmp(DeptLeader[d], PN[playerid], true)) return 1;
    return 0;
}

stock SetAlim(d, bool:open)
{
    DeptAlim[d] = open;
    SaveDepts();
    new t[96];
    RecText(d, t);
    for(new m = 0; m < MAX_MEKAN; m++)
    {
        if(!MkUsed[m] || MkType[m] != MK_DEPT || MkDept[m] != d) continue;
        if(MkLabRec[m] != Text3D:INVALID_3DTEXT_ID) Update3DTextLabelText(MkLabRec[m], open ? 0x33CC33FF : 0xFF3333FF, t);
    }
}

stock AlimCmd(playerid, const a[], bool:open)
{
    new d = a[0] ? strval(a) : P[playerid][pDept];
    if(d < 1 || d >= MAX_DEPTS || !DeptUsed[d])
        return SendClientMessage(playerid, C_GREY, "Kullanim: /alimac [departman id] | /alimkapat [departman id]  (lider kendi departmani icin ID yazmadan kullanir, liste: /depler)");
    if(!CanManageAlim(playerid, d)) return SendClientMessage(playerid, C_RED, "Alimi sadece adminler ve o departmanin lideri acip kapatabilir.");
    if(DeptAlim[d] == open) return SendClientMessage(playerid, C_GREY, open ? "Bu departmanin alimi zaten ACIK." : "Bu departmanin alimi zaten KAPALI.");
    SetAlim(d, open);
    new s[128];
    format(s, sizeof s, "[ALIM] %s personel alimi %s. (%s)", DeptName[d], open ? "ACILDI" : "KAPATILDI", PN[playerid]);
    SendClientMessageToAll(open ? C_GREEN : C_RED, s);
    return 1;
}

stock RecruitJoin(playerid, d)
{
    if(d < 1 || d >= MAX_DEPTS || !DeptUsed[d]) return 1;
    if(!DeptAlim[d]) return SendClientMessage(playerid, C_RED, "Bu departmanin alimi su an KAPALI.");
    if(P[playerid][pDept] == d) return SendClientMessage(playerid, C_GREY, "Zaten bu departmanin personelisin.");
    if(P[playerid][pDept] != 0) return SendClientMessage(playerid, C_RED, "Zaten bir departmandasin. Once /istifa yaz.");
    P[playerid][pDept] = d;
    P[playerid][pRank] = 0;
    SavePlayer(playerid);
    new s[160];
    format(s, sizeof s, "Alim kabul edildi: %s | Maas: $%d | Uniformani binanin icindeki KIYAFET noktasindan giy.", DeptName[d], DeptPay[d]);
    return SendClientMessage(playerid, C_BLUE, s);
}

stock ClothesToggle(playerid, m)
{
    new d = MkDept[m], s[96];
    if(P[playerid][pDept] != d) return SendClientMessage(playerid, C_RED, "Bu departmanin personeli degilsin, kiyafet giyemezsin.");
    if(P[playerid][pDuty]) return SendClientMessage(playerid, C_RED, "Admin duty'deyken kiyafet degistiremezsin.");
    if(P[playerid][pSkin] != DeptSkin[d])
    {
        P[playerid][pCiv] = P[playerid][pSkin];
        P[playerid][pSkin] = DeptSkin[d];
        SetPlayerSkin(playerid, DeptSkin[d]);
        format(s, sizeof s, "%s uniformani giydin.", DeptName[d]);
    }
    else
    {
        P[playerid][pSkin] = P[playerid][pCiv];
        SetPlayerSkin(playerid, P[playerid][pCiv]);
        format(s, sizeof s, "Sivil kiyafetini giydin.");
    }
    SavePlayer(playerid);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock ShowShop(playerid, m)
{
    new shop = MkShop[m], list[700], s[96], n = 0;
    for(new i = 0; i < sizeof ShopItems; i++)
    {
        if(ShopItems[i][itShop] != shop) continue;
        if(n >= MAX_DEPTS) break;
        DlgMap[playerid][n++] = i;
        format(s, sizeof s, "%s  -  $%d%s\n", ShopItems[i][itName], ShopItems[i][itPrice], ShopItems[i][itRestrict] ? "  {FF6666}(personel)" : "");
        strcat(list, s);
    }
    if(!n) return SendClientMessage(playerid, C_GREY, "Burada satilan bir sey yok.");
    P[playerid][pShop] = m;
    format(s, sizeof s, "%s", MkName[m]);
    return ShowPlayerDialog(playerid, D_ALIM, DIALOG_STYLE_LIST, s, list, "Satin Al", "Kapat");
}

stock ShowCasino(playerid)
{
    return ShowPlayerDialog(playerid, D_CAS, DIALOG_STYLE_LIST, "Kumar Odasi", "Slot Makinesi\nYazi Tura (x2)\nZar Atma (x2)", "Oyna", "Kapat");
}

stock OpenMekanMenu(playerid, m)
{
    if(m < 0 || m >= MAX_MEKAN || !MkUsed[m]) return 1;
    if(MkType[m] == MK_CASINO) return ShowCasino(playerid);
    if(MkType[m] == MK_CLUB) return SendClientMessage(playerid, C_GREY, "Icki icin barmenin, bahsis icin dansoze yaklas.");
    if(MkType[m] == MK_BERBER) return SendClientMessage(playerid, C_GREY, "Berberin yanina git.");
    return ShowShop(playerid, m);
}

stock BuyItem(playerid, i)
{
    new m = P[playerid][pShop];
    if(m < 0 || m >= MAX_MEKAN || !MkUsed[m]) return 1;
    if(ShopItems[i][itRestrict] && P[playerid][pDept] != MkDept[m])
        return SendClientMessage(playerid, C_RED, "Bu urun sadece bu kurumun personeline satilir.");
    if(ShopItems[i][itShop] == SH_AMMU && ShopItems[i][itKind] == IK_WEAPON && ShopItems[i][itVal] >= 22 && !(P[playerid][pDocs] & 4))
        return SendClientMessage(playerid, C_RED, "Atesli silah icin Silah Ruhsati gerekir (Belediyeden alinir).");
    new price = ShopItems[i][itPrice], s[96];
    if(GetPlayerMoney(playerid) < price) return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
    switch(ShopItems[i][itKind])
    {
        case IK_HEAL:
        {
            new Float:hp;
            GetPlayerHealth(playerid, hp);
            hp += float(ShopItems[i][itVal]);
            if(hp > 100.0) hp = 100.0;
            SetPlayerHealth(playerid, hp);
        }
        case IK_ARMOR: SetPlayerArmour(playerid, float(ShopItems[i][itVal]));
        case IK_WEAPON: GivePlayerWeapon(playerid, ShopItems[i][itVal], ShopItems[i][itAmmo]);
        case IK_DOC:
        {
            if(P[playerid][pDocs] & ShopItems[i][itVal]) return SendClientMessage(playerid, C_RED, "Bu belgeye zaten sahipsin.");
            P[playerid][pDocs] |= ShopItems[i][itVal];
        }
    }
    GivePlayerMoney(playerid, -price);
    if(MkSahip[m][0]) MkKasa[m] += price * 30 / 100;
    format(s, sizeof s, "[SATIN ALINDI] %s - $%d", ShopItems[i][itName], price);
    SendClientMessage(playerid, C_GREEN, s);
    SavePlayer(playerid);
    return 1;
}

stock CasinoPlay(playerid, game, bet)
{
    new s[128], win = 0;
    GivePlayerMoney(playerid, -bet);
    switch(game)
    {
        case 0:
        {
            new r1 = random(5), r2 = random(5), r3 = random(5);
            new sym[5][8] = {"7", "BAR", "VISNE", "LIMON", "ZIL"};
            if(r1 == r2 && r2 == r3) win = bet * 10;
            else if(r1 == r2 || r2 == r3 || r1 == r3) win = bet;
            format(s, sizeof s, "[SLOT] %s | %s | %s", sym[r1], sym[r2], sym[r3]);
            SendClientMessage(playerid, C_BLUE, s);
        }
        case 1:
        {
            if(random(100) < 47) win = bet * 2;
            format(s, sizeof s, "[YAZI TURA] %s", win ? "Tuttu!" : "Tutmadi.");
            SendClientMessage(playerid, C_BLUE, s);
        }
        case 2:
        {
            new me = 1 + random(6), kasa = 1 + random(6);
            if(me > kasa) win = bet * 2;
            format(s, sizeof s, "[ZAR] Sen: %d | Kasa: %d%s", me, kasa, (me == kasa) ? " (beraberlikte kasa kazanir)" : "");
            SendClientMessage(playerid, C_BLUE, s);
        }
    }
    if(win > 0)
    {
        GivePlayerMoney(playerid, win);
        if(win > bet) format(s, sizeof s, "KAZANDIN! +$%d", win - bet);
        else format(s, sizeof s, "Bahsin iade edildi ($%d).", bet);
        SendClientMessage(playerid, C_GREEN, s);
    }
    else
    {
        format(s, sizeof s, "Kaybettin. -$%d", bet);
        SendClientMessage(playerid, C_RED, s);
    }
    return ShowCasino(playerid);
}

// ---------- ATM ----------
stock SaveAtms()
{
    new File:h = fopen("atm.cfg", io_write);
    if(!h) return;
    new s[96];
    for(new a = 0; a < MAX_ATM; a++)
    {
        if(!AtmUsed[a]) continue;
        format(s, sizeof s, "%d|%.2f|%.2f|%.2f\r\n", a, AtmX[a], AtmY[a], AtmZ[a]);
        fwrite(h, s);
    }
    fclose(h);
}

stock RefreshAtm(a)
{
    if(AtmPick[a] != -1) DestroyPickup(AtmPick[a]);
    AtmPick[a] = -1;
    Delete3DTextLabel(AtmLab[a]);
    AtmLab[a] = Text3D:INVALID_3DTEXT_ID;
    if(!AtmUsed[a])
    {
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p)) RemovePlayerMapIcon(p, MI_ATM_BASE + a);
        return;
    }
    AtmPick[a] = CreatePickup(1274, 1, AtmX[a], AtmY[a], AtmZ[a], 0);
    AtmLab[a] = Create3DTextLabel("ATM\n{FFFFFF}Para cek / yatir", 0x33CC33FF, AtmX[a], AtmY[a], AtmZ[a] + 0.8, 15.0, 0, 0);
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(IsPlayerConnected(p) && P[p][pLogged]) SetAtmIcon(p, a);
}

stock AddAtm(Float:x, Float:y, Float:z)
{
    new id = -1;
    for(new i = 0; i < MAX_ATM; i++) if(!AtmUsed[i]) { id = i; break; }
    if(id == -1) return -1;
    AtmUsed[id] = true;
    AtmX[id] = x; AtmY[id] = y; AtmZ[id] = z;
    RefreshAtm(id);
    return id;
}

stock LoadAtms()
{
    new File:h = fopen("atm.cfg", io_read);
    if(!h)
    {
        AddAtm(1488.0, -1750.0, 15.45);
        AddAtm(1472.0, -1750.0, 15.45);
        AddAtm(1356.0, -1758.0, 13.5);
        AddAtm(1932.0, -1776.0, 13.5);
        AddAtm(1181.0, -1327.0, 14.0);
        SaveAtms();
        return;
    }
    new line[96], v[24];
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new id = strval(v);
        if(id < 0 || id >= MAX_ATM) continue;
        GetPiece(line, 1, v); AtmX[id] = floatstr(v);
        GetPiece(line, 2, v); AtmY[id] = floatstr(v);
        GetPiece(line, 3, v); AtmZ[id] = floatstr(v);
        AtmUsed[id] = true;
        RefreshAtm(id);
    }
    fclose(h);
}

stock NearAtm(playerid)
{
    if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return -1;
    for(new a = 0; a < MAX_ATM; a++)
        if(AtmUsed[a] && IsPlayerInRangeOfPoint(playerid, 4.0, AtmX[a], AtmY[a], AtmZ[a])) return a;
    return -1;
}

stock ShowAtm(playerid)
{
    new s[96];
    format(s, sizeof s, "Cuzdan: $%d  |  Banka: $%d", GetPlayerMoney(playerid), P[playerid][pBank]);
    P[playerid][pAtmIn] = true;
    return ShowPlayerDialog(playerid, D_ATM, DIALOG_STYLE_LIST, s, "Bakiye Goruntule\nPara Cek\nPara Yatir\nTUMUNU Cek\nTUMUNU Yatir", "Sec", "Kapat");
}

// "5000", "5.000", "$5000", "hepsi" -> sayi  (gecersizse 0)
stock ParseMoney(const str[], all)
{
    if(!strcmp(str, "hepsi", true, 5) && str[0]) return all;
    new v = 0, i = 0;
    while(str[i] == ' ' || str[i] == '$') i++;
    for(; str[i]; i++)
    {
        if(str[i] == '.' || str[i] == ',' || str[i] == ' ') continue;
        if(str[i] < '0' || str[i] > '9') return 0;
        if(v > 99999999) return 0;
        v = v * 10 + (str[i] - '0');
    }
    return v;
}

stock AtmCek(playerid, m)
{
    if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "Bu islem sadece ATM yaninda yapilabilir.");
    if(m < 1) return SendClientMessage(playerid, C_RED, "Gecersiz miktar. Ornek: 5000 veya hepsi");
    if(m > P[playerid][pBank]) return SendClientMessage(playerid, C_RED, "Bankada yeterli bakiye yok.");
    P[playerid][pBank] -= m;
    GivePlayerMoney(playerid, m);
    SavePlayer(playerid);
    new s[96];
    format(s, sizeof s, "ATM: $%d cekildi. Kalan banka: $%d", m, P[playerid][pBank]);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock AtmYatir(playerid, m)
{
    if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "Bu islem sadece ATM yaninda yapilabilir.");
    if(m < 1) return SendClientMessage(playerid, C_RED, "Gecersiz miktar. Ornek: 5000 veya hepsi");
    if(m > GetPlayerMoney(playerid)) return SendClientMessage(playerid, C_RED, "Uzerinde yeterli nakit yok.");
    if(P[playerid][pBank] > 2000000000 - m) return SendClientMessage(playerid, C_RED, "Banka limiti dolu.");
    GivePlayerMoney(playerid, -m);
    P[playerid][pBank] += m;
    SavePlayer(playerid);
    new s[96];
    format(s, sizeof s, "ATM: $%d yatirildi. Banka: $%d", m, P[playerid][pBank]);
    return SendClientMessage(playerid, C_GREEN, s);
}

// =====================================================
//  TEXTDRAW YARDIMCILARI
// =====================================================
stock PlayerText:PTBox(playerid, Float:x, Float:y, Float:w, Float:h, color)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, "_");
    PlayerTextDrawUseBox(playerid, t, 1);
    PlayerTextDrawBoxColor(playerid, t, color);
    PlayerTextDrawLetterSize(playerid, t, 0.5, h / 8.5);
    PlayerTextDrawTextSize(playerid, t, x + w, 0.0);
    PlayerTextDrawShow(playerid, t);
    return t;
}

stock PlayerText:PTText(playerid, Float:x, Float:y, const str[], color, Float:sz, font, align)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, str);
    PlayerTextDrawLetterSize(playerid, t, sz, sz * 4.0);
    PlayerTextDrawFont(playerid, t, font);
    PlayerTextDrawColor(playerid, t, color);
    PlayerTextDrawAlignment(playerid, t, align);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 1);
    PlayerTextDrawBackgroundColor(playerid, t, 0x000000FF);
    PlayerTextDrawSetProportional(playerid, t, 1);
    PlayerTextDrawShow(playerid, t);
    return t;
}

stock PlayerText:PTBtn(playerid, Float:cx, Float:y, Float:w, const str[], color)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, cx, y, str);
    PlayerTextDrawAlignment(playerid, t, 2);
    PlayerTextDrawFont(playerid, t, 2);
    PlayerTextDrawLetterSize(playerid, t, 0.28, 1.3);
    PlayerTextDrawColor(playerid, t, 0xFFFFFFFF);
    PlayerTextDrawUseBox(playerid, t, 1);
    PlayerTextDrawBoxColor(playerid, t, color);
    PlayerTextDrawTextSize(playerid, t, 14.0, w);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetProportional(playerid, t, 1);
    PlayerTextDrawSetSelectable(playerid, t, 1);
    PlayerTextDrawShow(playerid, t);
    return t;
}

stock DestroyUI(playerid)
{
    for(new i = 0; i < UIn[playerid]; i++) PlayerTextDrawDestroy(playerid, UI[playerid][i]);
    UIn[playerid] = 0;
}

stock MakeBar(const label[], val, out[], size = sizeof out)
{
    new s[48], f = val / 10;
    strcat(s, "~r~");
    for(new i = 0; i < 10; i++)
    {
        if(i == f) strcat(s, "~w~");
        strcat(s, "I");
    }
    format(out, size, "~w~%s %s ~y~%d%%", label, s, val);
}

// =====================================================
//  GALERI
// =====================================================
stock UpdateGalleryUI(playerid)
{
    new i = P[playerid][pGalIdx], s[96];
    PlayerTextDrawSetString(playerid, UI[playerid][2], GCName[i]);
    format(s, sizeof s, "$%d", GCPrice[i]);
    PlayerTextDrawSetString(playerid, UI[playerid][3], s);
    format(s, sizeof s, "~w~MODEL ~y~%s", GCName[i]);
    PlayerTextDrawSetString(playerid, UI[playerid][6], s);
    MakeBar("HIZ  ", GCSpd[i], s);  PlayerTextDrawSetString(playerid, UI[playerid][7], s);
    MakeBar("HIZLANMA", GCAcc[i], s); PlayerTextDrawSetString(playerid, UI[playerid][8], s);
    MakeBar("FREN ", GCBrk[i], s);  PlayerTextDrawSetString(playerid, UI[playerid][9], s);
    MakeBar("TUTUS", GCGrip[i], s); PlayerTextDrawSetString(playerid, UI[playerid][10], s);
}

stock SpawnGalCar(playerid)
{
    if(P[playerid][pGalVeh]) DestroyVehicle(P[playerid][pGalVeh]);
    new i = P[playerid][pGalIdx];
    new v = CreateVehicle(GCModel[i], GAL_X, GAL_Y, GAL_Z + 0.3, 0.0, random(126), random(126), -1);
    SetVehicleVirtualWorld(v, 3000 + playerid);
    P[playerid][pGalVeh] = v;
    P[playerid][pGalAng] = 0.0;
}

stock GalYenile()
{
    if(GalPickup != -1) { DestroyPickup(GalPickup); Delete3DTextLabel(GalLab); }
    GalPickup = CreatePickup(1274, 1, GAL_X, GAL_Y, GAL_Z, 0);
    GalLab = Create3DTextLabel("OTO GALERI\n{FFFFFF}Arac almak icin /galeri yaz", 0xFFCC00FF, GAL_X, GAL_Y, GAL_Z + 0.8, 25.0, 0, 0);
}

stock GalKur()
{
    new File:h = fopen("galeri.cfg", io_read);
    if(h)
    {
        new line[96], v[24];
        fread(h, line);
        fclose(h);
        GetField(line, 0, v); GAL_X = floatstr(v);
        GetField(line, 1, v); GAL_Y = floatstr(v);
        GetField(line, 2, v); GAL_Z = floatstr(v);
    }
    GalYenile();
}

stock OpenGallery(playerid)
{
    if(P[playerid][pMode] != 0) return SendClientMessage(playerid, C_RED, "Once acik menuyu kapat.");
    if(P[playerid][pInProp] != -1 || P[playerid][pInMek] != -1 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0
        || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return SendClientMessage(playerid, C_RED, "Kapali alanda veya aracta galeri kullanilamaz. Yaya ve acik havada ol.");
    if(P[playerid][pJail] > 0) return SendClientMessage(playerid, C_RED, "Hapiste galeri kullanamazsin.");
    if(!IsPlayerInRangeOfPoint(playerid, GAL_MENZIL, GAL_X, GAL_Y, GAL_Z))
    {
        GpsSet(playerid, GAL_X, GAL_Y, GAL_Z, 1);
        return SendClientMessage(playerid, C_RED, "Arac almak icin galeriye gitmelisin. Yol haritada isaretlendi.");
    }
    GetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    P[playerid][pMode] = 1;
    P[playerid][pGalIdx] = 0;
    SetPlayerVirtualWorld(playerid, 3000 + playerid);
    SetPlayerPos(playerid, GAL_X - 12.0, GAL_Y, GAL_Z);
    TogglePlayerControllable(playerid, 0);
    SetPlayerCameraPos(playerid, GAL_X + 7.0, GAL_Y + 8.0, GAL_Z + 2.5);
    SetPlayerCameraLookAt(playerid, GAL_X, GAL_Y, GAL_Z + 0.5);

    new n = 0;
    UI[playerid][n++] = PTBox(playerid, 0.0, 0.0, 640.0, 42.0, 0x000000CC);
    UI[playerid][n++] = PTText(playerid, 15.0, 8.0, "DUKTUR ~r~RP ~w~ARAC GALERISI", C_WHITE, 0.3, 2, 1);
    UI[playerid][n++] = PTText(playerid, 320.0, 4.0, "_", C_WHITE, 0.45, 3, 2);
    UI[playerid][n++] = PTText(playerid, 320.0, 48.0, "_", 0xFFCC00FF, 0.4, 3, 2);
    UI[playerid][n++] = PTBox(playerid, 440.0, 110.0, 190.0, 150.0, 0x000000BB);
    UI[playerid][n++] = PTText(playerid, 450.0, 114.0, "~r~ARAC BILGILERI", C_WHITE, 0.28, 2, 1);
    UI[playerid][n++] = PTText(playerid, 450.0, 135.0, "_", C_WHITE, 0.24, 2, 1);
    UI[playerid][n++] = PTText(playerid, 450.0, 160.0, "_", C_WHITE, 0.22, 2, 1);
    UI[playerid][n++] = PTText(playerid, 450.0, 180.0, "_", C_WHITE, 0.22, 2, 1);
    UI[playerid][n++] = PTText(playerid, 450.0, 200.0, "_", C_WHITE, 0.22, 2, 1);
    UI[playerid][n++] = PTText(playerid, 450.0, 220.0, "_", C_WHITE, 0.22, 2, 1);
    UI[playerid][n++] = PTBox(playerid, 0.0, 395.0, 640.0, 85.0, 0x000000CC);
    UI[playerid][n++] = PTBtn(playerid, 60.0, 415.0, 80.0, "<< ONCEKI", 0x444444DD);
    UI[playerid][n++] = PTBtn(playerid, 160.0, 415.0, 80.0, "SONRAKI >>", 0x444444DD);
    UI[playerid][n++] = PTBtn(playerid, 320.0, 415.0, 120.0, "SATIN AL", 0xCC0000DD);
    UI[playerid][n++] = PTBtn(playerid, 460.0, 415.0, 110.0, "TEST SURUSU", 0x444444DD);
    UI[playerid][n++] = PTBtn(playerid, 585.0, 415.0, 80.0, "KAPAT", 0x444444DD);
    UIn[playerid] = n;

    SpawnGalCar(playerid);
    UpdateGalleryUI(playerid);
    SelectTextDraw(playerid, 0xFF0000FF);
    return 1;
}

stock CloseGallery(playerid)
{
    P[playerid][pMode] = 0;
    DestroyUI(playerid);
    if(P[playerid][pGalVeh]) DestroyVehicle(P[playerid][pGalVeh]);
    P[playerid][pGalVeh] = 0;
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    TogglePlayerControllable(playerid, 1);
    SetCameraBehindPlayer(playerid);
    CancelSelectTextDraw(playerid);
}

stock GalMove(playerid, dir)
{
    new i = P[playerid][pGalIdx] + dir;
    if(i < 0) i = GAL_CARS - 1;
    if(i >= GAL_CARS) i = 0;
    P[playerid][pGalIdx] = i;
    SpawnGalCar(playerid);
    UpdateGalleryUI(playerid);
}

stock GalBuy(playerid)
{
    new i = P[playerid][pGalIdx];
    if(GetPlayerMoney(playerid) < GCPrice[i])
        return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
    if(!OvCanBuy(playerid)) return 1;
    GivePlayerMoney(playerid, -GCPrice[i]);
    CloseGallery(playerid);
    new v = OvBuy(playerid, GCModel[i], P[playerid][pSX] + 3.0, P[playerid][pSY], P[playerid][pSZ] + 0.5);
    if(v) PutPlayerInVehicle(playerid, v, 0);
    SavePlayer(playerid);
    new s[128];
    format(s, sizeof s, "%s satin aldin! ($%d) Aracin kaydedildi: /araclarim", GCName[i], GCPrice[i]);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock GalTest(playerid)
{
    new i = P[playerid][pGalIdx];
    CloseGallery(playerid);
    new v = NewVeh(GCModel[i], P[playerid][pSX] + 3.0, P[playerid][pSY], P[playerid][pSZ] + 0.5, 0.0, random(126), random(126));
    P[playerid][pTestVeh] = v;
    PutPlayerInVehicle(playerid, v, 0);
    SendClientMessage(playerid, C_BLUE, "Test surusu: 60 saniyen var.");
    SetTimerEx("EndTest", 60000, false, "i", playerid);
}

public EndTest(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(P[playerid][pTestVeh])
    {
        DestroyVehicle(P[playerid][pTestVeh]);
        P[playerid][pTestVeh] = 0;
        SetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
        SendClientMessage(playerid, C_BLUE, "Test surusu bitti.");
    }
    return 1;
}

public GalSpin()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || P[i][pMode] != 1 || !P[i][pGalVeh]) continue;
        P[i][pGalAng] += 4.0;
        if(P[i][pGalAng] >= 360.0) P[i][pGalAng] = 0.0;
        SetVehicleZAngle(P[i][pGalVeh], P[i][pGalAng]);
    }
    return 1;
}

stock SpecStart(playerid, t)
{
    if(!P[playerid][pSpec]) GetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    P[playerid][pSpec] = true;
    TogglePlayerSpectating(playerid, 1);
    SetPlayerInterior(playerid, GetPlayerInterior(t));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(t));
    PlayerSpectatePlayer(playerid, t);
    return 1;
}

stock SpecStop(playerid)
{
    if(!P[playerid][pSpec]) return 0;
    P[playerid][pSpec] = false;
    P[playerid][pRestore] = true;
    TogglePlayerSpectating(playerid, 0);
    return 1;
}

// =====================================================
//  ADMIN KONTROL MERKEZI (textdraw)
// =====================================================
#define PNL_HOVER  0xB98CFFFF
#define P_BG       0x0D0A1CEE
#define P_HEAD     0x7B3FE4FF
#define P_BTN      0x371C75FF
#define P_CARD     0x1C1240EE
#define P_SEL      0x7B3FE4FF
#define P_DANGER   0x7A2420FF
#define P_ON       0x1F6B3AFF
#define P_VALUE    0xB98CFFFF
#define MAX_LOG    10
#define MAX_RAPOR  8
#define ESP_MAX    100
#define MAX_MOD    15
#define MOD_ROWS   8
#define JAIL_X     264.2
#define JAIL_Y     77.5
#define JAIL_Z     1001.04

enum { PG_HOME, PG_PLAYERS, PG_CMDS, PG_REPORTS, PG_SERVER, PG_CARS, PG_ECO, PG_LOGS }

new UIAct[MAX_PLAYERS][UI_MAX];
new LogTxt[MAX_LOG][96], LogN;
new RapName[MAX_RAPOR][MAX_PLAYER_NAME], RapTxt[MAX_RAPOR][64], RapN;
new StBan, StMute, StJail;
new VehC1[MAX_VEHICLES + 1], VehC2[MAX_VEHICLES + 1];
new VehPJ[MAX_VEHICLES + 1];   // 0 = kaplama yok, 1-3 = satin alinan

new PlayerText3D:EspLab[ESP_MAX][ESP_MAX];
new bool:EspOn[ESP_MAX][ESP_MAX];
new bool:EspIsGhost[ESP_MAX][ESP_MAX];

new bool:ModUsed[MAX_MOD];
new Float:ModX[MAX_MOD], Float:ModY[MAX_MOD], Float:ModZ[MAX_MOD];
new Text3D:ModLab[MAX_MOD];
new ModPick[MAX_MOD];
new ModOld[MAX_PLAYERS][2];

new VehOwn[MAX_VEHICLES + 1];   // 0 = sahipsiz, aksi halde arac kayit no + 1

stock NewVeh(model, Float:x, Float:y, Float:z, Float:a, c1, c2)
{
    new v = CreateVehicle(model, x, y, z, a, c1, c2, -1);
    if(v > 0 && v <= MAX_VEHICLES) { VehC1[v] = c1; VehC2[v] = c2; VehPJ[v] = 0; VehOwn[v] = 0; BzEksik[v] = 0.0; }
    return v;
}

// =====================================================
//  SAHIPLI ARACLAR  - arac.cfg
// =====================================================
#define MAX_OWN     200     // sunucudaki toplam kayitli arac
#define OWN_LIMIT   5       // kisi basina arac
#define OV_MODS     14      // modifiye slotu

new bool:OvUsed[MAX_OWN], OvOwner[MAX_OWN][MAX_PLAYER_NAME], OvModel[MAX_OWN], OvC1[MAX_OWN], OvC2[MAX_OWN];
new OvPJ[MAX_OWN], OvMod[MAX_OWN][OV_MODS], bool:OvLock[MAX_OWN], OvVeh[MAX_OWN];
new Float:OvX[MAX_OWN], Float:OvY[MAX_OWN], Float:OvZ[MAX_OWN], Float:OvA[MAX_OWN];

stock SaveVehs()
{
    new File:h = fopen("arac.cfg", io_write), s[256], m[12];
    if(!h) { print("[HATA] arac.cfg yazilamadi"); return 0; }
    for(new i = 0; i < MAX_OWN; i++)
    {
        if(!OvUsed[i]) continue;
        format(s, sizeof s, "%d|%s|%d|%d|%d|%d|%d|%.2f|%.2f|%.2f|%.2f", i, OvOwner[i], OvModel[i], OvC1[i], OvC2[i], OvPJ[i],
            _:OvLock[i], OvX[i], OvY[i], OvZ[i], OvA[i]);
        for(new k = 0; k < OV_MODS; k++) { format(m, sizeof m, "|%d", OvMod[i][k]); strcat(s, m); }
        strcat(s, "\r\n");
        fwrite(h, s);
    }
    fclose(h);
    return 1;
}

stock LoadVehs()
{
    new File:h = fopen("arac.cfg", io_read), line[256], v[32];
    if(!h) return 0;
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new i = strval(v);
        if(i < 0 || i >= MAX_OWN) continue;
        GetPiece(line, 1, v); strmid(OvOwner[i], v, 0, strlen(v), MAX_PLAYER_NAME);
        GetPiece(line, 2, v); OvModel[i] = strval(v);
        if(OvModel[i] < 400 || OvModel[i] > 611) continue;
        GetPiece(line, 3, v); OvC1[i] = strval(v);
        GetPiece(line, 4, v); OvC2[i] = strval(v);
        GetPiece(line, 5, v); OvPJ[i] = strval(v);
        GetPiece(line, 6, v); OvLock[i] = (strval(v) != 0);
        GetPiece(line, 7, v); OvX[i] = floatstr(v);
        GetPiece(line, 8, v); OvY[i] = floatstr(v);
        GetPiece(line, 9, v); OvZ[i] = floatstr(v);
        GetPiece(line, 10, v); OvA[i] = floatstr(v);
        for(new k = 0; k < OV_MODS; k++) { GetPiece(line, 11 + k, v); OvMod[i][k] = strval(v); }
        OvUsed[i] = true;
    }
    fclose(h);
    return 1;
}

stock OvName(model, dest[], size = sizeof dest)
{
    format(dest, size, "Arac %d", model);
    for(new i = 0; i < GAL_CARS; i++) if(GCModel[i] == model) format(dest, size, "%s", GCName[i]);
}

stock OvPrice(model)
{
    for(new i = 0; i < GAL_CARS; i++) if(GCModel[i] == model) return GCPrice[i];
    return 0;
}

stock OvMine(playerid, i)
{
    return (OvUsed[i] && OvOwner[i][0] && !strcmp(OvOwner[i], PN[playerid], true));
}

stock OvCount(playerid)
{
    new c = 0;
    for(new i = 0; i < MAX_OWN; i++) if(OvMine(playerid, i)) c++;
    return c;
}

// /araclarim listesindeki sira numarasindan kayit bulur. Bos arg + tek arac = o arac
stock OvPick(playerid, const arg[])
{
    new no = strval(arg), c = 0;
    if(!arg[0] && OvCount(playerid) == 1) no = 1;
    for(new i = 0; i < MAX_OWN; i++)
    {
        if(!OvMine(playerid, i)) continue;
        if(++c == no) return i;
    }
    SendClientMessage(playerid, C_RED, "Arac numarasi gecersiz. Numaralar icin: /araclarim");
    return -1;
}

// sessiz arac sirasi bulucu (OvPick mesaj yazar, bu yazmaz)
stock OvNth(playerid, no)
{
    new c = 0;
    if(no < 1) return -1;
    for(new i = 0; i < MAX_OWN; i++)
    {
        if(!OvMine(playerid, i)) continue;
        if(++c == no) return i;
    }
    return -1;
}

stock ParaLog(const kim[], const kime[], miktar)
{
    new h, mi, se, ln[96];
    gettime(h, mi, se);
    format(ln, sizeof ln, "%02d:%02d  %s -> %s  $%d\r\n", h, mi, kim, kime, miktar);
    new File:f = fopen("paralog.txt", io_append);
    if(f) { fwrite(f, ln); fclose(f); }
}

stock TakasTemizle(playerid)
{
    TkTeklif[playerid] = -1; TkAraci[playerid] = -1; TkKarsi[playerid] = -1; TkFiyat[playerid] = 0; TkSure[playerid] = 0;
}

stock OvLockPlayer(i, playerid)
{
    if(OvVeh[i]) SetVehicleParamsForPlayer(OvVeh[i], playerid, 0, (OvLock[i] && !OvMine(playerid, i)) ? 1 : 0);
}

stock OvLockApply(i)
{
    for(new p = 0; p < MAX_PLAYERS; p++) if(IsPlayerConnected(p)) OvLockPlayer(i, p);
}

public OnVehicleStreamIn(vehicleid, forplayerid)
{
    if(vehicleid > 0 && vehicleid <= MAX_VEHICLES && VehOwn[vehicleid]) OvLockPlayer(VehOwn[vehicleid] - 1, forplayerid);
    return 1;
}

// Kayitli renk ve modifiyeleri araca uygular
stock OvApply(i, v)
{
    if(OvPJ[i]) ChangeVehiclePaintjob(v, OvPJ[i] - 1);
    ChangeVehicleColor(v, OvC1[i], OvC2[i]);
    for(new k = 0; k < OV_MODS; k++) if(OvMod[i][k] > 0) AddVehicleComponent(v, OvMod[i][k]);
    VehC1[v] = OvC1[i]; VehC2[v] = OvC2[i]; VehPJ[v] = OvPJ[i];
}

// Modifiye satin alininca kaydeder
stock OvCapture(v)
{
    if(v <= 0 || v > MAX_VEHICLES || !VehOwn[v]) return 0;
    new i = VehOwn[v] - 1;
    OvC1[i] = VehC1[v]; OvC2[i] = VehC2[v]; OvPJ[i] = VehPJ[v];
    for(new k = 0; k < OV_MODS; k++) OvMod[i][k] = GetVehicleComponentInSlot(v, k);
    SaveVehs();
    return 1;
}

stock OvSpawn(i, Float:x, Float:y, Float:z, Float:a)
{
    new v = NewVeh(OvModel[i], x, y, z, a, OvC1[i], OvC2[i]);
    if(v <= 0 || v > MAX_VEHICLES) return 0;
    VehOwn[v] = i + 1;
    OvVeh[i] = v;
    BzEksik[v] = BzSahip[i];
    OvApply(i, v);
    OvLockApply(i);
    return v;
}

// Tum arac silme islemleri buradan gecer (kayit silinmez, /aracgetir ile geri gelir)
stock VehDestroy(v)
{
    if(v > 0 && v <= MAX_VEHICLES && VehOwn[v])
    {
        BzSahip[VehOwn[v] - 1] = BzEksik[v];
        OvVeh[VehOwn[v] - 1] = 0;
        VehOwn[v] = 0;
    }
    return DestroyVehicle(v);
}

stock OvLogin(playerid)
{
    for(new i = 0; i < MAX_OWN; i++)
        if(OvMine(playerid, i) && !OvVeh[i]) OvSpawn(i, OvX[i], OvY[i], OvZ[i], OvA[i]);
}

stock OvLogout(playerid)
{
    for(new i = 0; i < MAX_OWN; i++)
        if(OvMine(playerid, i) && OvVeh[i]) VehDestroy(OvVeh[i]);
}

stock OvFree()
{
    for(new i = 0; i < MAX_OWN; i++) if(!OvUsed[i]) return i;
    return -1;
}

stock OvCanBuy(playerid)
{
    if(OvCount(playerid) >= OWN_LIMIT) { SendClientMessage(playerid, C_RED, "Arac limitin dolu. Once /aracsat ile bir arac sat."); return 0; }
    if(OvFree() == -1) { SendClientMessage(playerid, C_RED, "Sunucudaki arac kayit limiti dolu."); return 0; }
    return 1;
}

stock OvBuy(playerid, model, Float:x, Float:y, Float:z)
{
    new i = OvFree();
    if(i == -1) return 0;
    OvUsed[i] = true; BzSahip[i] = 0.0;
    strmid(OvOwner[i], PN[playerid], 0, strlen(PN[playerid]), MAX_PLAYER_NAME);
    OvModel[i] = model; OvC1[i] = random(126); OvC2[i] = random(126); OvPJ[i] = 0;
    for(new k = 0; k < OV_MODS; k++) OvMod[i][k] = 0;
    OvLock[i] = false; OvVeh[i] = 0;
    OvX[i] = x; OvY[i] = y; OvZ[i] = z; OvA[i] = 0.0;
    SaveVehs();
    return OvSpawn(i, x, y, z, 0.0);
}

stock OvOccupied(i, except)
{
    if(!OvVeh[i]) return 0;
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(p != except && IsPlayerConnected(p) && IsPlayerInVehicle(p, OvVeh[i])) return 1;
    return 0;
}

// =====================================================
//  GPS - isaretlenen yere mesafe + haritada kirmizi yol
// =====================================================
#define RT_ZONE     50      // oyuncu basina en fazla kirmizi parca
#define RT_PTS      200     // yol noktasi (eklenti varsa)

new bool:GpsOn[MAX_PLAYERS], bool:GpsCp[MAX_PLAYERS], Float:GpsX[MAX_PLAYERS], Float:GpsY[MAX_PLAYERS];
new bool:GpsTdVar[MAX_PLAYERS], PlayerText:GpsTD[MAX_PLAYERS];
new RtZone[MAX_PLAYERS][RT_ZONE], RtZn[MAX_PLAYERS], Float:RtLX[MAX_PLAYERS], Float:RtLY[MAX_PLAYERS];
new RtN[MAX_PLAYERS], Float:RtX[MAX_PLAYERS][RT_PTS], Float:RtY[MAX_PLAYERS][RT_PTS];
#if defined _gps_included
new Float:GpsZ[MAX_PLAYERS], GpsSira[MAX_PLAYERS], RtZaman[MAX_PLAYERS];
forward OnRotaBulundu(Path:pathid, playerid, sira);
#endif

stock RtClear(playerid)
{
    for(new i = 0; i < RtZn[playerid]; i++) GangZoneDestroy(RtZone[playerid][i]);
    RtZn[playerid] = 0;
}

// Kirmizi yolu cizer: eklenti yolu varsa onu, yoksa hedefe duz cizgi
stock RtDraw(playerid)
{
    RtClear(playerid);
    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    RtLX[playerid] = px; RtLY[playerid] = py;

    new bas = 0, n = RtN[playerid];
    if(n > 0)
    {
        new Float:best = 100000000.0;
        for(new i = 0; i < n; i++)
        {
            new Float:d = (RtX[playerid][i] - px) * (RtX[playerid][i] - px) + (RtY[playerid][i] - py) * (RtY[playerid][i] - py);
            if(d < best) { best = d; bas = i; }
        }
        bas++;
    }
    // toplam uzunluk
    new Float:ax = px, Float:ay = py, Float:bx, Float:by, Float:top = 0.0;
    for(new i = bas; i <= n; i++)
    {
        if(i < n) { bx = RtX[playerid][i]; by = RtY[playerid][i]; }
        else { bx = GpsX[playerid]; by = GpsY[playerid]; }
        top += floatsqroot((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
        ax = bx; ay = by;
    }
    new Float:aralik = top / RT_ZONE;
    if(aralik < 10.0) aralik = 10.0;
    new Float:yari = aralik * 0.5;
    if(yari > 6.0) yari = 6.0;

    new Float:kalan = aralik;   // sonraki parcaya kalan mesafe
    ax = px; ay = py;
    for(new i = bas; i <= n && RtZn[playerid] < RT_ZONE; i++)
    {
        if(i < n) { bx = RtX[playerid][i]; by = RtY[playerid][i]; }
        else { bx = GpsX[playerid]; by = GpsY[playerid]; }
        new Float:len = floatsqroot((bx - ax) * (bx - ax) + (by - ay) * (by - ay)), Float:yol = kalan;
        while(yol <= len && len > 0.0 && RtZn[playerid] < RT_ZONE)
        {
            new Float:cx = ax + (bx - ax) * (yol / len), Float:cy = ay + (by - ay) * (yol / len);
            new z = GangZoneCreate(cx - yari, cy - yari, cx + yari, cy + yari);
            if(z == -1) return;   // gang zone limiti dolu
            GangZoneShowForPlayer(playerid, z, 0xFF0000FF);
            RtZone[playerid][RtZn[playerid]++] = z;
            yol += aralik;
        }
        kalan = yol - len;
        ax = bx; ay = by;
    }
}

#if defined _gps_included
stock RtFind(playerid)
{
    new Float:x, Float:y, Float:z, MapNode:bas, MapNode:son;
    GetPlayerPos(playerid, x, y, z);
    RtZaman[playerid] = GetTickCount();
    if(GetClosestMapNodeToPoint(x, y, z, bas) != GPS_ERROR_NONE) return;
    if(GetClosestMapNodeToPoint(GpsX[playerid], GpsY[playerid], GpsZ[playerid], son) != GPS_ERROR_NONE) return;
    FindPathThreaded(bas, son, "OnRotaBulundu", "ii", playerid, GpsSira[playerid]);
}

public OnRotaBulundu(Path:pathid, playerid, sira)
{
    if(!IsValidPath(pathid)) return 1;
    if(!IsPlayerConnected(playerid) || sira != GpsSira[playerid] || !GpsOn[playerid]) { DestroyPath(pathid); return 1; }
    new size, n = 0, MapNode:node, Float:x, Float:y, Float:z;
    GetPathSize(pathid, size);
    new adim = size / RT_PTS + 1;
    for(new i = 0; i < size && n < RT_PTS; i += adim)
    {
        GetPathNode(pathid, i, node);
        GetMapNodePos(node, x, y, z);
        RtX[playerid][n] = x; RtY[playerid][n] = y;
        n++;
    }
    DestroyPath(pathid);
    RtN[playerid] = n;
    RtDraw(playerid);
    return 1;
}
#endif

stock GpsHide(playerid)
{
    if(!GpsTdVar[playerid]) return;
    PlayerTextDrawDestroy(playerid, GpsTD[playerid]);
    GpsTdVar[playerid] = false;
}

stock GpsStop(playerid)
{
    if(GpsCp[playerid]) DisablePlayerCheckpoint(playerid);
    GpsCp[playerid] = false;
    GpsOn[playerid] = false;
    RtClear(playerid);
    RtN[playerid] = 0;
#if defined _gps_included
    GpsSira[playerid]++;
#endif
    GpsHide(playerid);
}

stock GpsUpdate(playerid)
{
    if(!GpsOn[playerid]) return;
    if(!P[playerid][pLogged] || P[playerid][pMode] != 0 || GetPlayerInterior(playerid) != 0) { GpsHide(playerid); return; }
    new Float:x, Float:y, Float:z, s[64];
    GetPlayerPos(playerid, x, y, z);
    new Float:d = floatsqroot((GpsX[playerid] - x) * (GpsX[playerid] - x) + (GpsY[playerid] - y) * (GpsY[playerid] - y));
    if(d < 12.0)
    {
        GpsStop(playerid);
        GameTextForPlayer(playerid, "~g~HEDEFE ULASTIN", 2500, 4);
        PlayerPlaySound(playerid, 1058, 0.0, 0.0, 0.0);
        return;
    }
    // 12 metre ilerledikce kirmizi yolu yenile
    if((x - RtLX[playerid]) * (x - RtLX[playerid]) + (y - RtLY[playerid]) * (y - RtLY[playerid]) > 144.0) RtDraw(playerid);
#if defined _gps_included
    // yoldan cikildiysa yeniden hesapla
    if(RtN[playerid] > 0 && GetTickCount() - RtZaman[playerid] > 4000)
    {
        new bool:yolda = false;
        for(new i = 0; i < RtN[playerid]; i++)
            if(floatabs(RtX[playerid][i] - x) < 60.0 && floatabs(RtY[playerid][i] - y) < 60.0) { yolda = true; break; }
        if(!yolda) RtFind(playerid);
    }
#endif
    if(d >= 1000.0) format(s, sizeof s, "~y~HEDEF  ~w~%.1f km", d / 1000.0);
    else format(s, sizeof s, "~y~HEDEF  ~w~%d m", floatround(d));
    if(!GpsTdVar[playerid])
    {
        GpsTD[playerid] = PTText(playerid, 320.0, 4.0, s, C_WHITE, 0.32, 2, 2);   // orta ust
        GpsTdVar[playerid] = true;
    }
    else PlayerTextDrawSetString(playerid, GpsTD[playerid], s);
}

stock GpsSet(playerid, Float:x, Float:y, Float:z, checkpoint)
{
    GpsStop(playerid);
    GpsOn[playerid] = true;
    GpsX[playerid] = x; GpsY[playerid] = y;
    if(checkpoint)
    {
        GpsCp[playerid] = true;
        SetPlayerCheckpoint(playerid, x, y, z, 4.0);
    }
    RtDraw(playerid);
#if defined _gps_included
    GpsZ[playerid] = z;
    RtFind(playerid);
#endif
    GpsUpdate(playerid);
}

public GpsTick()
{
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) GpsUpdate(i);
    return 1;
}

public OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
    if(P[playerid][pLogged]) GpsSet(playerid, fX, fY, fZ, 1);   // kirmizi hedef + kirmizi yol
    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(P[playerid][pLogged] && P[playerid][pMode] == 0 && !Yarali[playerid] && !Kelepce[playerid]) EkTus(playerid, newkeys, oldkeys);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if(GpsCp[playerid]) { GpsStop(playerid); GameTextForPlayer(playerid, "~g~HEDEFE ULASTIN", 2500, 4); }
    return 1;
}

// Textdraw'i bozan karakterleri temizler
stock CleanTD(str[])
{
    for(new i = 0; str[i]; i++) if(str[i] == '~') str[i] = '-';
}

// ---------- Log / istatistik ----------
stock AddLog(adminid, const act[], const info[])
{
    new h, mi, se;
    gettime(h, mi, se);
    for(new i = MAX_LOG - 1; i > 0; i--) strmid(LogTxt[i], LogTxt[i - 1], 0, 95, 96);
    format(LogTxt[0], 96, "%02d:%02d  %s  %s - %.30s", h, mi, PN[adminid], act, info);
    CleanTD(LogTxt[0]);
    if(LogN < MAX_LOG) LogN++;
    new File:f = fopen("adminlog.txt", io_append);
    if(f) { fwrite(f, LogTxt[0]); fwrite(f, "\r\n"); fclose(f); }
}

stock SaveStats()
{
    new File:f = fopen("stats.cfg", io_write), s[48];
    if(!f) return;
    format(s, sizeof s, "%d %d %d", StBan, StMute, StJail);
    fwrite(f, s);
    fclose(f);
}

stock LoadStats()
{
    new File:f = fopen("stats.cfg", io_read), s[48], v[24];
    if(!f) return;
    fread(f, s);
    fclose(f);
    GetField(s, 0, v); StBan = strval(v);
    GetField(s, 1, v); StMute = strval(v);
    GetField(s, 2, v); StJail = strval(v);
}

// ---------- Jail ----------
stock PutInJail(playerid)
{
    TelKapat(playerid);
    SetPlayerInterior(playerid, 6);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, JAIL_X, JAIL_Y, JAIL_Z);
    ResetPlayerWeapons(playerid);
    P[playerid][pInMek] = -1;
    P[playerid][pInProp] = -1;
}

stock JailPlayer(adminid, t, mins)
{
    if(P[t][pMode] == 1) CloseGallery(t);
    if(P[t][pMode] == 3) ModClose(t);
    if(P[t][pGhost]) GhostOff(t);
    P[t][pJail] = mins * 60;
    PutInJail(t);
    StJail++; SaveStats(); AddLog(adminid, "jail", PN[t]);
    new s[96];
    format(s, sizeof s, "[ADMIN] %s %d dakika hapse atildi.", PN[t], mins);
    return SendClientMessageToAll(C_RED, s);
}

stock UnJail(t)
{
    P[t][pJail] = 0;
    SetPlayerInterior(t, 0);
    SetPlayerPos(t, 1481.0, -1750.0, 15.4);
    return SendClientMessage(t, C_GREEN, "Hapisten ciktin.");
}

// ---------- Jetpack ----------
stock ToggleJet(playerid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return SendClientMessage(playerid, C_RED, "Yaya olmalisin.");
    if(GetPlayerSpecialAction(playerid) != SPECIAL_ACTION_USEJETPACK)
    {
        P[playerid][pJet] = true;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);
        return SendClientMessage(playerid, C_GREEN, "Jetpack ACIK.");
    }
    P[playerid][pJet] = false;
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    ClearAnimations(playerid);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    SetPlayerPos(playerid, x, y, z);
    return SendClientMessage(playerid, C_GREEN, "Jetpack KAPALI.");
}

// ---------- ESP ----------
stock EspDelete(viewer, t)
{
    if(!EspOn[viewer][t]) return;
    DeletePlayer3DTextLabel(viewer, EspLab[viewer][t]);
    EspOn[viewer][t] = false;
}

stock EspClear(id)
{
    if(id >= ESP_MAX) return;
    for(new i = 0; i < ESP_MAX; i++)
    {
        if(IsPlayerConnected(id)) EspDelete(id, i);
        EspOn[id][i] = false;
        if(IsPlayerConnected(i)) EspDelete(i, id);
        EspOn[i][id] = false;
    }
}

stock ToggleEsp(playerid)
{
    P[playerid][pEsp] = !P[playerid][pEsp];
    if(!P[playerid][pEsp])
    {
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i)) SetPlayerMarkerForPlayer(playerid, i, GetPlayerColor(i));
        return SendClientMessage(playerid, C_GREEN, "ESP KAPALI.");
    }
    return SendClientMessage(playerid, C_GREEN, "ESP ACIK: oyuncular duvar arkasindan gorunur.");
}

stock EspUpdate()
{
    new s[200], Float:x, Float:y, Float:z, Float:hp, Float:ar;
    for(new v = 0; v < ESP_MAX; v++)
    {
        if(!ValidTarget(v)) continue;
        for(new t = 0; t < ESP_MAX; t++)
        {
            if(EspOn[v][t] && EspIsGhost[v][t] && t != v && ValidTarget(t) && P[t][pGhost] && P[v][pLevel] >= 5) continue;
            EspDelete(v, t);
            if(t == v || !ValidTarget(t)) continue;
            // gorunmez admini SADECE adminler iskelet olarak gorur
            if(P[t][pGhost])
            {
                if(P[v][pLevel] < 5) continue;
                if(!IsPlayerStreamedIn(t, v)) continue;
                format(s, sizeof s, "[GORUNMEZ] %s (%d)\n{FFFFFF}  O\n /|\\ \n  |\n / \\ ", PN[t], t);
                EspLab[v][t] = CreatePlayer3DTextLabel(v, s, 0xB98CFFFF, 0.0, 0.0, -0.2, 150.0, t, INVALID_VEHICLE_ID, 0);
                EspIsGhost[v][t] = true;
                EspOn[v][t] = true;
            }
            else if(P[v][pEsp])
            {
                SetPlayerMarkerForPlayer(v, t, 0xFF3333FF);
                if(!IsPlayerStreamedIn(t, v)) continue;
                GetPlayerHealth(t, hp);
                GetPlayerArmour(t, ar);
                GetPlayerPos(t, x, y, z);
                format(s, sizeof s, "%s (%d)\n{33CC33}HP %.0f {3399FF}ZIRH %.0f\n{FFFFFF}%.0f m\n  O\n /|\\ \n / \\ ", PN[t], t, hp, ar, GetPlayerDistanceFromPoint(v, x, y, z));
                EspIsGhost[v][t] = false;
                EspLab[v][t] = CreatePlayer3DTextLabel(v, s, 0xFF3333FF, 0.0, 0.0, 0.0, 300.0, t, INVALID_VEHICLE_ID, 0);
                EspOn[v][t] = true;
            }
        }
    }
}

// ---------- Gorunmezlik: yurursun, oyuncular gormez, adminler iskelet gorur ----------
// RPC 163 (WorldPlayerRemove) karakteri sadece secilen oyuncunun ekranindan siler
stock HideFrom(ghost, viewer)
{
    new BitStream:bs = BS_New();
    BS_WriteValue(bs, PR_UINT16, ghost);
    PR_SendRPC(bs, viewer, 163);
    BS_Delete(bs);
}

stock GhostApply(ghost, viewer)
{
    if(ghost == viewer || !IsPlayerConnected(viewer) || P[viewer][pLevel] >= 5) return;
    ShowPlayerNameTagForPlayer(viewer, ghost, 0);
    SetPlayerMarkerForPlayer(viewer, ghost, 0xFFFFFF00);
    if(IsPlayerStreamedIn(ghost, viewer)) HideFrom(ghost, viewer);
}

stock GhostRefresh()
{
    for(new g = 0; g < MAX_PLAYERS; g++)
    {
        if(!IsPlayerConnected(g) || !P[g][pGhost]) continue;
        for(new v = 0; v < MAX_PLAYERS; v++) GhostApply(g, v);
    }
}

public OnPlayerStreamIn(playerid, forplayerid)
{
    if(P[playerid][pGhost]) GhostApply(playerid, forplayerid);
    return 1;
}

stock ToggleGhost(playerid)
{
    if(P[playerid][pGhost]) return GhostOff(playerid);
    if(P[playerid][pJail] > 0) return SendClientMessage(playerid, C_RED, "Hapiste kullanilamaz.");
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return SendClientMessage(playerid, C_RED, "Yaya olmalisin.");
    P[playerid][pGhost] = true;
    if(DutyLabel[playerid] != Text3D:INVALID_3DTEXT_ID) { Delete3DTextLabel(DutyLabel[playerid]); DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID; }
    for(new v = 0; v < MAX_PLAYERS; v++) GhostApply(playerid, v);
    AddLog(playerid, "gorunmez", "acti");
    return SendClientMessage(playerid, C_GREEN, "Gorunmezlik ACIK: oyuncular seni gormez, adminler iskelet gorur. Kapatmak: /gorunmez");
}

stock GhostOff(playerid)
{
    if(!P[playerid][pGhost]) return 0;
    P[playerid][pGhost] = false;
    for(new v = 0; v < MAX_PLAYERS; v++)
    {
        if(v == playerid || !IsPlayerConnected(v)) continue;
        ShowPlayerNameTagForPlayer(v, playerid, 1);
        SetPlayerMarkerForPlayer(v, playerid, GetPlayerColor(playerid));
    }
    if(P[playerid][pDuty])
    {
        DutyLabel[playerid] = Create3DTextLabel("ADMIN", C_RED, 0.0, 0.0, 0.0, 30.0, 0, 1);
        Attach3DTextLabelToPlayer(DutyLabel[playerid], playerid, 0.0, 0.0, 0.4);
    }
    // karakterin tekrar gorunmesi icin kisa sureligine dunya degistir (yeniden yuklenir)
    SetTimerEx("GhostShow", 1500, false, "ii", playerid, GetPlayerVirtualWorld(playerid));
    SetPlayerVirtualWorld(playerid, 900 + playerid);
    return SendClientMessage(playerid, C_GREEN, "Gorunmezlik KAPALI.");
}

public GhostShow(playerid, vw)
{
    if(IsPlayerConnected(playerid)) SetPlayerVirtualWorld(playerid, vw);
    return 1;
}

// ---------- Rapor ----------
stock AddRapor(playerid, const msg[])
{
    if(RapN >= MAX_RAPOR) return SendClientMessage(playerid, C_RED, "Rapor kutusu dolu, biraz sonra dene.");
    strmid(RapName[RapN], PN[playerid], 0, MAX_PLAYER_NAME - 1, MAX_PLAYER_NAME);
    format(RapTxt[RapN], 64, "%.55s", msg);
    CleanTD(RapTxt[RapN]);
    RapN++;
    new s[144];
    format(s, sizeof s, "[RAPOR] %s (%d): %.70s", PN[playerid], playerid, msg);
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i) && P[i][pLevel] >= 5) SendClientMessage(i, 0xFFCC00FF, s);
    return SendClientMessage(playerid, C_GREEN, "Raporun adminlere iletildi.");
}

stock TakeRapor(adminid, r)
{
    if(r < 0 || r >= RapN) return 0;
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!ValidTarget(i) || strcmp(PN[i], RapName[r], false)) continue;
        if(i != adminid && P[adminid][pLevel] >= 9)
        {
            new Float:x, Float:y, Float:z;
            GetPlayerPos(i, x, y, z);
            SetPlayerInterior(adminid, GetPlayerInterior(i));
            SetPlayerVirtualWorld(adminid, GetPlayerVirtualWorld(i));
            SetPlayerPos(adminid, x + 1.0, y, z);
        }
        SendClientMessage(i, C_GREEN, "Bir admin raporunla ilgileniyor.");
    }
    AddLog(adminid, "rapor kapatti", RapName[r]);
    for(new i = r; i < RapN - 1; i++)
    {
        strmid(RapName[i], RapName[i + 1], 0, MAX_PLAYER_NAME - 1, MAX_PLAYER_NAME);
        strmid(RapTxt[i], RapTxt[i + 1], 0, 63, 64);
    }
    RapN--;
    return 1;
}

// ---------- Panel cizimi ----------
stock UIAdd(playerid, PlayerText:t, act = 0)
{
    if(UIn[playerid] >= UI_MAX) { PlayerTextDrawDestroy(playerid, t); return; }
    UI[playerid][UIn[playerid]] = t;
    UIAct[playerid][UIn[playerid]] = act;
    UIn[playerid]++;
}

// Dokunmatik buton: sol hizali tiklanabilir kutu + ortada yazi
stock Btn(playerid, Float:x, Float:y, Float:w, Float:h, const str[], color, act)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, "_");
    PlayerTextDrawUseBox(playerid, t, 1);
    PlayerTextDrawBoxColor(playerid, t, color);
    PlayerTextDrawLetterSize(playerid, t, 0.3, (h - 3.0) / 9.0);
    PlayerTextDrawTextSize(playerid, t, x + w, h);
    PlayerTextDrawSetSelectable(playerid, t, 1);
    PlayerTextDrawShow(playerid, t);
    UIAdd(playerid, t, act);
    UIAdd(playerid, PTText(playerid, x + w / 2.0, y + h / 2.0 - 5.0, str, C_WHITE, 0.17, 2, 2));
}

stock Card(playerid, Float:x, Float:y, const title[], const value[])
{
    UIAdd(playerid, PTBox(playerid, x, y, 76.0, 54.0, P_CARD));
    UIAdd(playerid, PTText(playerid, x + 38.0, y + 6.0, title, C_GREY, 0.15, 2, 2));
    UIAdd(playerid, PTText(playerid, x + 38.0, y + 25.0, value, P_VALUE, 0.3, 2, 2));
}

// islem kodlari: 1-8 menu, 9 kapat, 100+ oyuncu sec, 200+ oyuncu islemi, 300+ komut, 400+ sunucu, 500+ arac, 600+ ekonomi, 700+ rapor
stock BuildPanel(playerid)
{
    new s[160], num[24], on = 0, adm = 0, ping = 0, pg = P[playerid][pPage];
    DestroyUI(playerid);
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i)) continue;
        on++;
        ping += GetPlayerPing(i);
        if(P[i][pLevel] >= 5) adm++;
    }
    UIAdd(playerid, PTBox(playerid, 94.0, 92.0, 456.0, 282.0, P_BG));
    UIAdd(playerid, PTBox(playerid, 94.0, 72.0, 456.0, 19.0, P_HEAD));
    UIAdd(playerid, PTText(playerid, 102.0, 76.0, "DUKTUR RP - ADMIN CONTROL CENTER", C_WHITE, 0.24, 2, 1));
    format(s, sizeof s, "%s  L%d", LvlTitle[P[playerid][pLevel]], P[playerid][pLevel]);
    UIAdd(playerid, PTText(playerid, 542.0, 77.0, s, C_WHITE, 0.17, 2, 3));

    static const menu[8][12] = {"ANA SAYFA", "OYUNCULAR", "KOMUTLAR", "RAPORLAR", "SUNUCU", "ARACLAR", "EKONOMI", "LOGLAR"};
    for(new i = 0; i < 8; i++)
        Btn(playerid, 102.0, 98.0 + i * 30.0, 100.0, 26.0, menu[i], (i == pg) ? P_SEL : P_BTN, i + 1);
    Btn(playerid, 102.0, 338.0, 100.0, 28.0, "KAPAT", P_DANGER, 9);

    switch(pg)
    {
        case PG_HOME:
        {
            new up = (GetTickCount() - ServerStart) / 1000;
            format(num, sizeof num, "%d", on);        Card(playerid, 214.0, 98.0, "AKTIF OYUNCU", num);
            format(num, sizeof num, "%d", adm);       Card(playerid, 296.0, 98.0, "AKTIF ADMIN", num);
            format(num, sizeof num, "%d", RapN);      Card(playerid, 378.0, 98.0, "ACIK RAPOR", num);
            format(num, sizeof num, "%d ms", on ? ping / on : 0); Card(playerid, 460.0, 98.0, "ORT. PING", num);
            format(num, sizeof num, "%ds %ddk", up / 3600, (up / 60) % 60); Card(playerid, 214.0, 158.0, "UPTIME", num);
            format(num, sizeof num, "%d", StBan);     Card(playerid, 296.0, 158.0, "TOPLAM BAN", num);
            format(num, sizeof num, "%d", StMute);    Card(playerid, 378.0, 158.0, "TOPLAM MUTE", num);
            format(num, sizeof num, "%d", StJail);    Card(playerid, 460.0, 158.0, "TOPLAM JAIL", num);
            UIAdd(playerid, PTBox(playerid, 214.0, 220.0, 326.0, 146.0, P_CARD));
            UIAdd(playerid, PTText(playerid, 222.0, 226.0, "SON ADMIN ISLEMLERI", P_VALUE, 0.18, 2, 1));
            for(new i = 0; i < 8 && i < LogN; i++)
                UIAdd(playerid, PTText(playerid, 222.0, 242.0 + i * 15.0, LogTxt[i], C_WHITE, 0.15, 2, 1));
            if(!LogN) UIAdd(playerid, PTText(playerid, 222.0, 242.0, "Henuz islem yok.", C_GREY, 0.15, 2, 1));
        }
        case PG_PLAYERS, PG_ECO:
        {
            new c = 0, skip = P[playerid][pListe] * 9, total = 0;
            for(new i = 0; i < MAX_PLAYERS; i++)
            {
                if(!ValidTarget(i)) continue;
                if(total++ < skip || c >= 9) continue;
                format(s, sizeof s, "%d %.16s", i, PN[i]);
                Btn(playerid, 214.0, 98.0 + c * 26.0, 112.0, 22.0, s, (P[playerid][pSel] == i) ? P_SEL : P_CARD, 100 + i);
                c++;
            }
            if(total > 9) Btn(playerid, 214.0, 338.0, 112.0, 28.0, "SONRAKI SAYFA", P_BTN, 99);
            UIAdd(playerid, PTBox(playerid, 338.0, 98.0, 202.0, 74.0, P_CARD));
            new t = P[playerid][pSel];
            if(ValidTarget(t))
            {
                format(s, sizeof s, "%s (%d)~n~Meslek: %s~n~Cuzdan: $%d~n~Banka: $%d~n~Ping: %d  Level: %d", PN[t], t, DeptName[P[t][pDept]], GetPlayerMoney(t), P[t][pBank], GetPlayerPing(t), P[t][pLevel]);
                UIAdd(playerid, PTText(playerid, 346.0, 103.0, s, C_WHITE, 0.17, 2, 1));
            }
            else UIAdd(playerid, PTText(playerid, 346.0, 128.0, "Soldan bir oyuncu sec", C_GREY, 0.18, 2, 1));
            if(pg == PG_PLAYERS)
            {
                static const acts[12][10] = {"HEAL", "GOTO", "BRING", "ZIRH", "FREEZE", "COZ", "MUTE", "UNMUTE", "JAIL 5DK", "SPEC", "KICK", "BAN"};
                for(new i = 0; i < 12; i++)
                    Btn(playerid, 338.0 + (i % 2) * 103.0, 178.0 + (i / 2) * 31.5, 99.0, 27.0, acts[i], (i >= 10) ? P_DANGER : P_BTN, 200 + i);
            }
            else
            {
                Btn(playerid, 338.0, 180.0, 202.0, 30.0, "PARA VER / AL", P_BTN, 600);
                Btn(playerid, 338.0, 216.0, 202.0, 30.0, "BANKA BAKIYESI AYARLA", P_BTN, 601);
                Btn(playerid, 338.0, 252.0, 99.0, 30.0, "+ $10.000", P_ON, 602);
                Btn(playerid, 441.0, 252.0, 99.0, 30.0, "+ $100.000", P_ON, 603);
            }
        }
        case PG_CMDS:
        {
            Btn(playerid, 214.0, 98.0, 106.0, 34.0, "GOD", P[playerid][pGod] ? P_ON : P_BTN, 300);
            Btn(playerid, 324.0, 98.0, 106.0, 34.0, "JETPACK", P[playerid][pJet] ? P_ON : P_BTN, 301);
            Btn(playerid, 434.0, 98.0, 106.0, 34.0, "ESP", P[playerid][pEsp] ? P_ON : P_BTN, 302);
            Btn(playerid, 214.0, 138.0, 106.0, 34.0, "GORUNMEZ", P[playerid][pGhost] ? P_ON : P_BTN, 303);
            Btn(playerid, 324.0, 138.0, 106.0, 34.0, "UCUS", P[playerid][pFly] ? P_ON : P_BTN, 304);
            Btn(playerid, 434.0, 138.0, 106.0, 34.0, "CANIMI DOLDUR", P_BTN, 305);
            UIAdd(playerid, PTBox(playerid, 214.0, 182.0, 326.0, 184.0, P_CARD));
            UIAdd(playerid, PTText(playerid, 222.0, 190.0, "KOMUT LISTESI", P_VALUE, 0.18, 2, 1));
            UIAdd(playerid, PTText(playerid, 222.0, 208.0, "/jetpack  /esp  /gorunmez  /god  /fly~n~/goto  /bring  /heal  /armor  /check~n~/kick  /ban  /mute  /jail  /unjail  /warn~n~/spectate  /specoff  /car  /dv  /fix~n~/modiekle  /modisil  /modiler~n~/mulkekle  /atmekle  /marketekle~n~/announce  /givecash  /setbank~n~Tum liste: /ahelp", C_WHITE, 0.17, 2, 1));
        }
        case PG_REPORTS:
        {
            if(!RapN) UIAdd(playerid, PTText(playerid, 222.0, 104.0, "Acik rapor yok. Oyuncular: /rapor [mesaj]", C_GREY, 0.18, 2, 1));
            else UIAdd(playerid, PTText(playerid, 222.0, 358.0, "Rapora dokun: oyuncuya git ve kapat", C_GREY, 0.15, 2, 1));
            for(new i = 0; i < RapN; i++)
            {
                format(s, sizeof s, "%.20s: %.40s", RapName[i], RapTxt[i]);
                Btn(playerid, 214.0, 98.0 + i * 32.0, 326.0, 28.0, s, P_CARD, 700 + i);
            }
        }
        case PG_SERVER:
        {
            format(s, sizeof s, "Hava: %d     Saat: %d:00", CurWeather, CurHour);
            UIAdd(playerid, PTText(playerid, 377.0, 104.0, s, P_VALUE, 0.24, 2, 2));
            static const sv[6][16] = {"HAVA DEGISTIR", "SAAT +1", "GUNDUZ", "GECE", "DUYURU YAZ", "HEPSINI KAYDET"};
            for(new i = 0; i < 6; i++)
                Btn(playerid, 214.0 + (i % 2) * 165.0, 130.0 + (i / 2) * 42.0, 161.0, 36.0, sv[i], P_BTN, 400 + i);
        }
        case PG_CARS:
        {
            static const cars[9][10] = {"SULTAN", "ELEGY", "INFERNUS", "TURISMO", "NRG-500", "SANCHEZ", "BUFFALO", "POLIS", "MAVERICK"};
            for(new i = 0; i < 9; i++)
                Btn(playerid, 214.0 + (i % 3) * 110.0, 98.0 + (i / 3) * 40.0, 106.0, 34.0, cars[i], P_BTN, 500 + i);
            Btn(playerid, 214.0, 232.0, 106.0, 34.0, "TAMIR ET", P_ON, 520);
            Btn(playerid, 324.0, 232.0, 106.0, 34.0, "DUZELT", P_ON, 521);
            Btn(playerid, 434.0, 232.0, 106.0, 34.0, "ARACI SIL", P_DANGER, 522);
        }
        case PG_LOGS:
        {
            UIAdd(playerid, PTBox(playerid, 214.0, 98.0, 326.0, 268.0, P_CARD));
            for(new i = 0; i < LogN; i++)
                UIAdd(playerid, PTText(playerid, 222.0, 106.0 + i * 22.0, LogTxt[i], C_WHITE, 0.16, 2, 1));
            if(!LogN) UIAdd(playerid, PTText(playerid, 222.0, 106.0, "Henuz islem yok.", C_GREY, 0.16, 2, 1));
        }
    }
}

stock OpenPanel(playerid)
{
    if(P[playerid][pMode] != 0) return SendClientMessage(playerid, C_RED, "Once acik menuyu kapat.");
    P[playerid][pMode] = 2;
    P[playerid][pSel] = -1;
    P[playerid][pPage] = PG_HOME;
    P[playerid][pListe] = 0;
    P[playerid][pPickDlg] = false;
    BuildPanel(playerid);
    SelectTextDraw(playerid, PNL_HOVER);
    return 1;
}

stock ClosePanel(playerid)
{
    P[playerid][pMode] = 0;
    P[playerid][pPickDlg] = false;
    DestroyUI(playerid);
    CancelSelectTextDraw(playerid);
}

stock PanelDialog(playerid, dlg, const title[], const info[])
{
    P[playerid][pPickDlg] = true;
    return ShowPlayerDialog(playerid, dlg, DIALOG_STYLE_INPUT, title, info, "Tamam", "Geri");
}

stock PanelInput(playerid, dlg, const text[])
{
    new s[144], t = P[playerid][pSel];
    if(dlg == D_DUYURU)
    {
        if(!Need(playerid, 13) || !text[0]) return 0;
        format(s, sizeof s, "[DUYURU] %.110s", text);
        SendClientMessageToAll(0xFFFF33FF, s);
        AddLog(playerid, "duyuru", text);
        return 1;
    }
    if(!Need(playerid, 13) || !ValidTarget(t)) return 0;
    new m = strval(text);
    if(dlg == D_PARA) GivePlayerMoney(t, m);
    else if(m >= 0) P[t][pBank] = m;
    SavePlayer(t);
    AddLog(playerid, dlg == D_PARA ? "para" : "banka", PN[t]);
    return 1;
}

stock PanelPlayer(playerid, i)
{
    new t = P[playerid][pSel], Float:x, Float:y, Float:z;
    if(!ValidTarget(t)) return SendClientMessage(playerid, C_RED, "Once listeden oyuncu sec.");
    static const need[12] = {9, 9, 9, 9, 10, 10, 10, 10, 10, 8, 10, 11};
    if(!Need(playerid, need[i])) return 0;
    if(t != playerid && P[t][pLevel] > P[playerid][pLevel]) return SendClientMessage(playerid, C_RED, "Senden yuksek level admine islem yapamazsin.");
    switch(i)
    {
        case 0: SetPlayerHealth(t, 100.0);
        case 1, 2:
        {
            new src = (i == 1) ? t : playerid, dst = (i == 1) ? playerid : t;
            GetPlayerPos(src, x, y, z);
            SetPlayerInterior(dst, GetPlayerInterior(src));
            SetPlayerVirtualWorld(dst, GetPlayerVirtualWorld(src));
            SetPlayerPos(dst, x + 1.0, y, z);
        }
        case 3: SetPlayerArmour(t, 100.0);
        case 4: TogglePlayerControllable(t, 0);
        case 5: TogglePlayerControllable(t, 1);
        case 6: { P[t][pMuted] = true; StMute++; SaveStats(); AddLog(playerid, "mute", PN[t]); }
        case 7: P[t][pMuted] = false;
        case 8: JailPlayer(playerid, t, 5);
        case 9:
        {
            if(t == playerid) return 0;
            ClosePanel(playerid);
            return SpecStart(playerid, t);
        }
        case 10: { AddLog(playerid, "kick", PN[t]); Kick(t); }
        case 11: { StBan++; SaveStats(); AddLog(playerid, "ban", PN[t]); BanKaydet(t, PN[playerid]); Ban(t); }
    }
    return 1;
}

stock PanelAction(playerid, act)
{
    if(!act || P[playerid][pLevel] < 5) return 0;
    if(act <= 8) { P[playerid][pPage] = act - 1; P[playerid][pListe] = 0; }
    else if(act == 9) { ClosePanel(playerid); return 1; }
    else if(act == 99)
    {
        new n = 0;
        for(new i = 0; i < MAX_PLAYERS; i++) if(ValidTarget(i)) n++;
        P[playerid][pListe]++;
        if(P[playerid][pListe] * 9 >= n) P[playerid][pListe] = 0;
    }
    else if(act < 200) P[playerid][pSel] = act - 100;
    else if(act < 300)
    {
        PanelPlayer(playerid, act - 200);
        if(P[playerid][pMode] != 2) return 1;
    }
    else if(act < 400)
    {
        if(act == 305) { if(Need(playerid, 9)) SetPlayerHealth(playerid, 100.0); }
        else if(Need(playerid, 11))
        {
            if(act == 300) P[playerid][pGod] = !P[playerid][pGod];
            else
            {
                // karakteri degistiren islemlerde panel kapanir
                ClosePanel(playerid);
                if(act == 301) ToggleJet(playerid);
                else if(act == 302) ToggleEsp(playerid);
                else if(act == 303) ToggleGhost(playerid);
                else if(act == 304) OnPlayerCommandText(playerid, "/fly");
                return 1;
            }
        }
    }
    else if(act < 500)
    {
        if(Need(playerid, 13))
        {
            switch(act - 400)
            {
                case 0: { CurWeather = (CurWeather + 1) % 21; SetWeather(CurWeather); }
                case 1: { CurHour = (CurHour + 1) % 24; SetWorldTime(CurHour); }
                case 2: { CurHour = 12; SetWorldTime(CurHour); }
                case 3: { CurHour = 0; SetWorldTime(CurHour); }
                case 4: return PanelDialog(playerid, D_DUYURU, "Duyuru", "Duyuru mesajini yaz:");
                case 5:
                {
                    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
                    SaveProps(); SaveDepts(); SaveMekans(); SaveAtms(); SaveMods(); SaveStats();
                    SendClientMessage(playerid, C_GREEN, "Her sey kaydedildi.");
                }
            }
        }
    }
    else if(act < 600)
    {
        if(Need(playerid, 11))
        {
            new v = GetPlayerVehicleID(playerid), Float:ang;
            if(act < 520)
            {
                static const mdl[9] = {560, 562, 411, 451, 522, 468, 402, 596, 487};
                new Float:x, Float:y, Float:z;
                GetPlayerPos(playerid, x, y, z);
                GetPlayerFacingAngle(playerid, ang);
                if(v) VehDestroy(v);
                v = NewVeh(mdl[act - 500], x, y, z + 0.5, ang, 0, 0);
                SetVehicleVirtualWorld(v, GetPlayerVirtualWorld(playerid));
                LinkVehicleToInterior(v, GetPlayerInterior(playerid));
                ClosePanel(playerid);
                return PutPlayerInVehicle(playerid, v, 0);
            }
            if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
            if(act == 520) RepairVehicle(v);
            else if(act == 521) { GetVehicleZAngle(v, ang); SetVehicleZAngle(v, ang); }
            else VehDestroy(v);
        }
    }
    else if(act < 700)
    {
        new t = P[playerid][pSel];
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_RED, "Once listeden oyuncu sec.");
        if(!Need(playerid, 13)) return 0;
        if(act == 600) return PanelDialog(playerid, D_PARA, "Para Ver / Al", "Miktari yaz (almak icin basina - koy):");
        if(act == 601) return PanelDialog(playerid, D_BANKA, "Banka", "Yeni banka bakiyesini yaz:");
        GivePlayerMoney(t, act == 602 ? 10000 : 100000);
        AddLog(playerid, "para verdi", PN[t]);
    }
    else TakeRapor(playerid, act - 700);
    BuildPanel(playerid);
    return 1;
}

// =====================================================
//  MODIFIYE ATOLYESI  (mod.cfg)
// =====================================================
stock RefreshMod(m)
{
    if(ModPick[m] != -1) DestroyPickup(ModPick[m]);
    ModPick[m] = -1;
    Delete3DTextLabel(ModLab[m]);
    ModLab[m] = Text3D:INVALID_3DTEXT_ID;
    if(!ModUsed[m]) return;
    ModPick[m] = CreatePickup(1239, 1, ModX[m] + 3.5, ModY[m], ModZ[m], 0);
    ModLab[m] = Create3DTextLabel("{B98CFF}DUKTUR CUSTOMS\n{FFFFFF}Aracinla icine gir", C_WHITE, ModX[m], ModY[m], ModZ[m] + 1.2, 35.0, 0, 0);
}

stock SaveMods()
{
    new File:h = fopen("mod.cfg", io_write), s[96];
    if(!h) return;
    for(new m = 0; m < MAX_MOD; m++)
    {
        if(!ModUsed[m]) continue;
        format(s, sizeof s, "%d|%.2f|%.2f|%.2f\r\n", m, ModX[m], ModY[m], ModZ[m]);
        fwrite(h, s);
    }
    fclose(h);
}

stock LoadMods()
{
    for(new m = 0; m < MAX_MOD; m++) { ModPick[m] = -1; ModLab[m] = Text3D:INVALID_3DTEXT_ID; }
    new File:h = fopen("mod.cfg", io_read), line[96], v[24];
    if(!h) return;
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new m = strval(v);
        if(m < 0 || m >= MAX_MOD) continue;
        GetPiece(line, 1, v); ModX[m] = floatstr(v);
        GetPiece(line, 2, v); ModY[m] = floatstr(v);
        GetPiece(line, 3, v); ModZ[m] = floatstr(v);
        ModUsed[m] = true;
        RefreshMod(m);
    }
    fclose(h);
}

stock NearMod(playerid, Float:range)
{
    if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return -1;
    for(new m = 0; m < MAX_MOD; m++)
        if(ModUsed[m] && IsPlayerInRangeOfPoint(playerid, range, ModX[m], ModY[m], ModZ[m])) return m;
    return -1;
}

// Haritada en yakin 2 atolye gosterilir (ikon slotu 97-98, 99 kurye)
stock ModIcons(playerid)
{
    new bool:used[MAX_MOD];
    for(new k = 0; k < 2; k++)
    {
        new best = -1, Float:bd = 100000.0;
        for(new m = 0; m < MAX_MOD; m++)
        {
            if(!ModUsed[m] || used[m]) continue;
            new Float:d = GetPlayerDistanceFromPoint(playerid, ModX[m], ModY[m], ModZ[m]);
            if(d < bd) { bd = d; best = m; }
        }
        if(best == -1) RemovePlayerMapIcon(playerid, 97 + k);
        else
        {
            used[best] = true;
            SetPlayerMapIcon(playerid, 97 + k, ModX[best], ModY[best], ModZ[best], 27, 0, MAPICON_GLOBAL);
        }
    }
}

// Sadece normal arabalar (motor, bisiklet, tekne, hava araci, romork haric)
stock IsCar(model)
{
    switch(model)
    {
        case 417, 425, 430, 435, 441, 446..454, 460..465, 468, 469, 471, 472, 473, 476, 481, 484, 487, 488, 493, 497, 501,
             509..513, 519..523, 537, 538, 548, 553, 563, 564, 569, 570, 577, 581, 584, 586, 590..595, 606..608, 610, 611:
        {
            // 451 (Turismo) arabadir
            if(model != 451) return 0;
        }
    }
    return 1;
}

stock HasPaintjob(model)
{
    switch(model)
    {
        case 483, 534..536, 558..562, 565, 567, 575, 576: return 1;
    }
    return 0;
}

new const ModCatName[7][14] = {"TAMIR", "ANA RENK", "IKINCI RENK", "JANTLAR", "NITRO", "EKSTRA", "KAPLAMA"};
new const ColName[14][12] = {"Siyah", "Beyaz", "Kirmizi", "Koyu Yesil", "Mor", "Sari", "Mavi", "Gri", "Turuncu", "Pembe", "Lacivert", "Bordo", "Acik Yesil", "Kahve"};
new const ColId[14] = {0, 1, 3, 4, 5, 6, 7, 8, 219, 126, 79, 31, 128, 30};
new const WheelName[17][12] = {"Offroad", "Shadow", "Mega", "Rimshine", "Wires", "Classic", "Twist", "Cutter", "Switch", "Grove", "Import", "Dollar", "Trance", "Atomic", "Ahab", "Virtual", "Access"};
new const WheelId[17] = {1025, 1073, 1074, 1075, 1076, 1077, 1078, 1079, 1080, 1081, 1082, 1083, 1084, 1085, 1096, 1097, 1098};

stock ModCount(cat)
{
    switch(cat)
    {
        case 0: return 1;
        case 1, 2: return sizeof ColId;
        case 3: return sizeof WheelId;
        case 4: return 3;
        case 5: return 2;
        case 6: return 3;
    }
    return 0;
}

stock ModItem(cat, i, name[], &price, size = sizeof name)
{
    switch(cat)
    {
        case 0: { format(name, size, "Tam Tamir"); price = 500; }
        case 1, 2: { format(name, size, "%s", ColName[i]); price = 1000; }
        case 3: { format(name, size, "%s Jant", WheelName[i]); price = 5000; }
        case 4: { format(name, size, "Nitro x%d", i == 0 ? 2 : (i == 1 ? 5 : 10)); price = 5000 + i * 5000; }
        case 5:
        {
            if(i == 0) { format(name, size, "Hidrolik"); price = 8000; }
            else { format(name, size, "Bass Ses"); price = 3000; }
        }
        case 6: { format(name, size, "Kaplama %d", i + 1); price = 7500; }
    }
}

// Satin alinmamis onizlemeyi geri al
stock ModRevert(playerid)
{
    new v = P[playerid][pModVeh], cat = P[playerid][pModCat];
    if(P[playerid][pModItem] == -1 || !v) return;
    switch(cat)
    {
        case 1, 2: ChangeVehicleColor(v, VehC1[v], VehC2[v]);
        case 3, 4, 5:
        {
            new slot = cat == 3 ? 7 : (cat == 4 ? 5 : (P[playerid][pModItem] == 0 ? 9 : 10));
            new cur = GetVehicleComponentInSlot(v, slot);
            if(cur > 0) RemoveVehicleComponent(v, cur);
            if(ModOld[playerid][0] > 0) AddVehicleComponent(v, ModOld[playerid][0]);
        }
        case 6: ChangeVehiclePaintjob(v, ModOld[playerid][1]);
    }
    P[playerid][pModItem] = -1;
}

stock ModPreview(playerid, i)
{
    ModRevert(playerid);
    new v = P[playerid][pModVeh], cat = P[playerid][pModCat], comp = 0;
    P[playerid][pModItem] = i;
    switch(cat)
    {
        case 1: ChangeVehicleColor(v, ColId[i], VehC2[v]);
        case 2: ChangeVehicleColor(v, VehC1[v], ColId[i]);
        case 3: comp = WheelId[i];
        case 4: comp = i == 0 ? 1009 : (i == 1 ? 1008 : 1010);
        case 5: comp = i == 0 ? 1087 : 1086;
        case 6: { ModOld[playerid][1] = GetVehiclePaintjobSafe(v); ChangeVehiclePaintjob(v, i); }
    }
    if(comp)
    {
        new slot = cat == 3 ? 7 : (cat == 4 ? 5 : (i == 0 ? 9 : 10));
        ModOld[playerid][0] = GetVehicleComponentInSlot(v, slot);
        AddVehicleComponent(v, comp);
    }
}

stock GetVehiclePaintjobSafe(v) return VehPJ[v] ? VehPJ[v] - 1 : 3;

stock ModBuy(playerid)
{
    new i = P[playerid][pModItem], cat = P[playerid][pModCat], v = P[playerid][pModVeh], name[24], price, s[96];
    if(i == -1) return SendClientMessage(playerid, C_RED, "Once bir parca sec.");
    ModItem(cat, i, name, price);
    if(GetPlayerMoney(playerid) < price) return SendClientMessage(playerid, C_RED, "Yeterli nakit paran yok.");
    GivePlayerMoney(playerid, -price);
    if(cat == 0) RepairVehicle(v);
    else if(cat == 1) VehC1[v] = ColId[i];
    else if(cat == 2) VehC2[v] = ColId[i];
    else if(cat == 6) VehPJ[v] = i + 1;
    P[playerid][pModItem] = -1;
    OvCapture(v);
    PlayerPlaySound(playerid, 1133, 0.0, 0.0, 0.0);
    format(s, sizeof s, "Modifiye: %s alindi ($%d).", name, price);
    return SendClientMessage(playerid, C_GREEN, s);
}

// islem kodlari: 1 cikis, 2 geri, 3 satin al, 4 sayfa, 10+ kategori, 100+ parca
stock ModUI(playerid)
{
    new s[80], name[24], price, cat = P[playerid][pModCat];
    DestroyUI(playerid);
    UIAdd(playerid, PTBox(playerid, 24.0, 100.0, 170.0, 22.0, P_HEAD));
    UIAdd(playerid, PTText(playerid, 109.0, 105.0, "DUKTUR CUSTOMS", C_WHITE, 0.26, 2, 2));
    UIAdd(playerid, PTBox(playerid, 24.0, 124.0, 170.0, 262.0, P_BG));
    if(cat == -1)
    {
        for(new i = 0; i < 7; i++) Btn(playerid, 30.0, 130.0 + i * 31.0, 158.0, 27.0, ModCatName[i], P_BTN, 10 + i);
        Btn(playerid, 30.0, 352.0, 158.0, 28.0, "ATOLYEDEN CIK", P_DANGER, 1);
    }
    else
    {
        new n = ModCount(cat), first = P[playerid][pModPg] * MOD_ROWS;
        for(new r = 0; r < MOD_ROWS && first + r < n; r++)
        {
            ModItem(cat, first + r, name, price);
            format(s, sizeof s, "%s   $%d", name, price);
            Btn(playerid, 30.0, 129.0 + r * 24.0, 158.0, 20.0, s, (P[playerid][pModItem] == first + r) ? P_SEL : P_CARD, 100 + first + r);
        }
        if(n > MOD_ROWS) Btn(playerid, 30.0, 324.0, 158.0, 20.0, "DIGER SAYFA", P_BTN, 4);
        Btn(playerid, 30.0, 352.0, 77.0, 28.0, "GERI", P_BTN, 2);
        Btn(playerid, 111.0, 352.0, 77.0, 28.0, "SATIN AL", P_ON, 3);
    }
    format(s, sizeof s, "Nakit: $%d", GetPlayerMoney(playerid));
    UIAdd(playerid, PTText(playerid, 109.0, 392.0, s, 0x33CC33FF, 0.24, 2, 2));
}

stock ModOpen(playerid, m)
{
    new v = GetPlayerVehicleID(playerid);
    if(P[playerid][pMode] != 0 || !v || GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 0;
    if(v == P[playerid][pTestVeh]) return SendClientMessage(playerid, C_RED, "Test araci modifiye edilemez.");
    if(!IsCar(GetVehicleModel(v))) return SendClientMessage(playerid, C_RED, "Bu arac modifiye edilemez (sadece arabalar).");
    new Float:a = 0.0, Float:x = ModX[m], Float:y = ModY[m], Float:z = ModZ[m];
    P[playerid][pMode] = 3;
    P[playerid][pModVeh] = v;
    P[playerid][pModCat] = -1;
    P[playerid][pModItem] = -1;
    P[playerid][pModPg] = 0;
    // ozel dunya: baskasi menudeki araca carpamaz
    SetPlayerVirtualWorld(playerid, 500 + playerid);
    SetVehicleVirtualWorld(v, 500 + playerid);
    SetVehiclePos(v, x, y, z);
    SetVehicleZAngle(v, a);
    PutPlayerInVehicle(playerid, v, 0);
    TogglePlayerControllable(playerid, 0);
    SetPlayerCameraPos(playerid, x + 4.5, y + 5.5, z + 1.8);
    SetPlayerCameraLookAt(playerid, x - 1.0, y, z);
    ModUI(playerid);
    SelectTextDraw(playerid, PNL_HOVER);
    return 1;
}

stock ModClose(playerid)
{
    ModRevert(playerid);
    new v = P[playerid][pModVeh];
    P[playerid][pMode] = 0;
    P[playerid][pModVeh] = 0;
    P[playerid][pModLast] = 1;
    DestroyUI(playerid);
    CancelSelectTextDraw(playerid);
    SetPlayerVirtualWorld(playerid, 0);
    if(v) SetVehicleVirtualWorld(v, 0);
    TogglePlayerControllable(playerid, 1);
    SetCameraBehindPlayer(playerid);
}

stock ModAction(playerid, act)
{
    if(!act) return 0;
    if(GetPlayerVehicleID(playerid) != P[playerid][pModVeh] || act == 1) { ModClose(playerid); return 1; }
    if(act == 2) { ModRevert(playerid); P[playerid][pModCat] = -1; }
    else if(act == 3) ModBuy(playerid);
    else if(act == 4)
    {
        P[playerid][pModPg]++;
        if(P[playerid][pModPg] * MOD_ROWS >= ModCount(P[playerid][pModCat])) P[playerid][pModPg] = 0;
    }
    else if(act < 100)
    {
        new cat = act - 10;
        if(cat == 6 && !HasPaintjob(GetVehicleModel(P[playerid][pModVeh])))
            return SendClientMessage(playerid, C_RED, "Bu araca kaplama takilmaz (orn: Elegy, Jester, Sultan, Flash, Uranus).");
        P[playerid][pModCat] = cat;
        P[playerid][pModPg] = 0;
        P[playerid][pModItem] = -1;
    }
    else ModPreview(playerid, act - 100);
    ModUI(playerid);
    return 1;
}

public OnVehicleSpawn(vehicleid)
{
    VehPJ[vehicleid] = 0;
    if(!VehOwn[vehicleid]) BzEksik[vehicleid] = 0.0;
    if(VehOwn[vehicleid])
    {
        // sahipli arac yeniden dogunca park yerine doner, modifiyeleri geri gelir
        new i = VehOwn[vehicleid] - 1;
        SetVehiclePos(vehicleid, OvX[i], OvY[i], OvZ[i]);
        SetVehicleZAngle(vehicleid, OvA[i]);
        OvApply(i, vehicleid);
    }
    return 1;
}

// ---------- Zamanlayicilar ----------
public FastTick()
{
    GhostRefresh();
    EspUpdate();
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged]) continue;
        // ATM'den uzaklasinca menu tekrar acilabilir
        if(P[i][pAtmIn] && NearAtm(i) == -1) P[i][pAtmIn] = false;
        if(P[i][pMode] == 0) NpcYakin(i);
        if(P[i][pMode] == 0)
        {
            new m = NearMod(i, 4.5);
            if(m == -1) P[i][pModLast] = 0;
            else if(!P[i][pModLast] && GetPlayerState(i) == PLAYER_STATE_DRIVER)
            {
                P[i][pModLast] = 1;
                ModOpen(i, m);
            }
        }
    }
    return 1;
}

public SecTick()
{
    new s[64];
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged]) continue;
        ModIcons(i);
        EkTik(i);
        if(KrDurum[i])
        {
            new Float:kh = 0.0;
            GetVehicleHealth(KrVeh[i], kh);
            if(P[i][pJail] > 0) KrBitir(i, "Hapse girdin");
            else if(kh < 250.0) KrBitir(i, "Kurye araci hasar gordu");
        }
        if(P[i][pJail] > 0)
        {
            P[i][pJail]--;
            if(!P[i][pJail]) { UnJail(i); continue; }
            if(GetPlayerInterior(i) != 6 || !IsPlayerInRangeOfPoint(i, 6.0, JAIL_X, JAIL_Y, JAIL_Z)) PutInJail(i);
            format(s, sizeof s, "~r~HAPIS ~w~%d:%02d", P[i][pJail] / 60, P[i][pJail] % 60);
            GameTextForPlayer(i, s, 1100, 4);
        }
    }
    return 1;
}

// =====================================================
//  SABIT NPC'LER - casino, club ve berberde kendiliginden gelir
// =====================================================
#define NPC_PER     6       // mekan basina en fazla NPC
#define MAX_NPC     216     // MAX_MEKAN * NPC_PER
#define NT_DANS     0
#define NT_BARMEN   1
#define NT_KUMAR    2
#define NT_BERBER   3
#define ICKI_SAYISI 3
#define BERBER_UCRET 500
#define MAX_HZ      30

enum E_NPC { npPre, npTip, npSkin, Float:npX, Float:npY, Float:npZ }
new const NpcPlan[][E_NPC] =
{
    {IP_DRAGONS,  NT_BARMEN, 171, 2022.00, 1013.00, 996.88},
    {IP_DRAGONS,  NT_DANS,    87, 2018.00, 1013.20, 996.88},
    {IP_DRAGONS,  NT_DANS,   178, 2020.00, 1020.80, 996.88},
    {IP_DRAGONS,  NT_KUMAR,  172, 2022.00, 1021.00, 996.88},

    {IP_CALIGULA, NT_BARMEN, 171, 2238.50, 1711.00, 1012.40},
    {IP_CALIGULA, NT_DANS,   244, 2229.80, 1709.50, 1012.40},
    {IP_CALIGULA, NT_DANS,   246, 2237.50, 1707.50, 1012.40},
    {IP_CALIGULA, NT_KUMAR,  172, 2229.00, 1713.00, 1012.40},

    {IP_ALHAMBRA, NT_BARMEN, 171, 499.90,  -20.60,  1000.68},
    {IP_ALHAMBRA, NT_DANS,    87, 487.50,  -14.00,  1000.68},
    {IP_ALHAMBRA, NT_DANS,   178, 491.00,  -12.00,  1000.68},
    {IP_ALHAMBRA, NT_DANS,   244, 484.50,  -11.50,  1000.68},

    {IP_PIGPEN,   NT_BARMEN, 172, 1201.80, -9.50,   1000.92},
    {IP_PIGPEN,   NT_DANS,   246, 1208.50, -8.50,   1000.92},
    {IP_PIGPEN,   NT_DANS,    87, 1208.50, -4.50,   1000.92},
    {IP_PIGPEN,   NT_DANS,   178, 1204.80, -5.00,   1000.92},

    {IP_BERBER,   NT_BERBER,  60, 411.63,  -18.40,  1001.80}
};

new const NpcAd[4][8] = {"DANSOZ", "BARMEN", "KRUPIYE", "BERBER"};
// Sadece dansci kullanir
new const NpcDans[10][12] = {"STR_Loop_A", "strip_A", "strip_B", "STR_Loop_B", "strip_C", "strip_D", "STR_Loop_C", "strip_E", "strip_F", "strip_G"};
new const IckiAd[ICKI_SAYISI][8] = {"Bira", "Sarap", "Sprunk"};
new const IckiFiyat[ICKI_SAYISI] = {50, 120, 20};
new const Bahsis[4] = {50, 100, 500, 1000};
new const TarzErkek[12] = {29, 7, 14, 20, 21, 22, 23, 46, 60, 101, 170, 188};
new const TarzKadin[12] = {12, 40, 41, 55, 56, 91, 93, 169, 192, 193, 226, 233};

new bool:NpcUsed[MAX_NPC], bool:NpcMesgul[MAX_NPC], NpcId[MAX_NPC], NpcType[MAX_NPC], NpcAn[MAX_NPC], NpcBekle[MAX_NPC];
new Float:NpcX[MAX_NPC], Float:NpcY[MAX_NPC], Float:NpcZ[MAX_NPC], Float:NpcA[MAX_NPC];
new Text3D:NpcLab[MAX_NPC];
// adminin /npctasi ile degistirdigi konumlar -> npcyer.cfg
new bool:NyVar[MAX_NPC], NyPre[MAX_NPC], Float:NyX[MAX_NPC], Float:NyY[MAX_NPC], Float:NyZ[MAX_NPC], Float:NyA[MAX_NPC];
// oyuncunun devam eden islemi
new SrvNpc[MAX_PLAYERS], SrvNo[MAX_PLAYERS], SrvSec[MAX_PLAYERS], SrvTok[MAX_PLAYERS], NpcSon[MAX_PLAYERS];

stock SaveNpcYer()
{
    new File:h = fopen("npcyer.cfg", io_write), s[96];
    if(!h) return 0;
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(!NyVar[n]) continue;
        format(s, sizeof s, "%d|%d|%.2f|%.2f|%.2f|%.2f\r\n", n, NyPre[n], NyX[n], NyY[n], NyZ[n], NyA[n]);
        fwrite(h, s);
    }
    fclose(h);
    return 1;
}

stock LoadNpcYer()
{
    new File:h = fopen("npcyer.cfg", io_read), line[96], v[24];
    if(!h) return 0;
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new n = strval(v);
        if(n < 0 || n >= MAX_NPC) continue;
        GetPiece(line, 1, v); NyPre[n] = strval(v);
        GetPiece(line, 2, v); NyX[n] = floatstr(v);
        GetPiece(line, 3, v); NyY[n] = floatstr(v);
        GetPiece(line, 4, v); NyZ[n] = floatstr(v);
        GetPiece(line, 5, v); NyA[n] = floatstr(v);
        NyVar[n] = true;
    }
    fclose(h);
    return 1;
}

stock NpcAnim(n)
{
    new a = NpcId[n];
    switch(NpcType[n])
    {
        case NT_DANS: ApplyActorAnimation(a, "STRIP", NpcDans[NpcAn[n] % sizeof NpcDans], 4.1, 1, 0, 0, 0, 0);
        case NT_BARMEN: ApplyActorAnimation(a, "BAR", "Barman_idle", 4.1, 1, 0, 0, 0, 0);
        case NT_KUMAR: ApplyActorAnimation(a, "CASINO", "cards_loop", 4.1, 1, 0, 0, 0, 0);
        case NT_BERBER: ApplyActorAnimation(a, "PED", "IDLE_chat", 4.1, 1, 0, 0, 0, 0);
    }
}

// Bir mekanin NPC'lerini yeniden kurar
stock NpcMekan(m)
{
    for(new k = 0; k < NPC_PER; k++)
    {
        new n = m * NPC_PER + k;
        if(!NpcUsed[n]) continue;
        DestroyActor(NpcId[n]);
        Delete3DTextLabel(NpcLab[n]);
        NpcUsed[n] = false;
        NpcMesgul[n] = false;
    }
    if(!MkUsed[m] || (MkType[m] != MK_CASINO && MkType[m] != MK_CLUB && MkType[m] != MK_BERBER)) return;
    new pre = MkPre[m], k = 0, s[64];
    for(new i = 0; i < sizeof NpcPlan && k < NPC_PER; i++)
    {
        if(NpcPlan[i][npPre] != pre) continue;
        new n = m * NPC_PER + k;
        k++;
        NpcType[n] = NpcPlan[i][npTip];
        NpcX[n] = NpcPlan[i][npX]; NpcY[n] = NpcPlan[i][npY]; NpcZ[n] = NpcPlan[i][npZ];
        NpcA[n] = atan2(IPY[pre] - NpcY[n], IPX[pre] - NpcX[n]) - 90.0; // girise baksin
        if(NyVar[n] && NyPre[n] == pre) { NpcX[n] = NyX[n]; NpcY[n] = NyY[n]; NpcZ[n] = NyZ[n]; NpcA[n] = NyA[n]; }
        NpcId[n] = CreateActor(NpcPlan[i][npSkin], NpcX[n], NpcY[n], NpcZ[n], NpcA[n]);
        SetActorVirtualWorld(NpcId[n], MK_VW + m);
        SetActorInvulnerable(NpcId[n], 1);
        if(NpcType[n] == NT_BARMEN) format(s, sizeof s, "BARMEN\n{FFFFFF}Icki icin yaklas");
        else if(NpcType[n] == NT_DANS) format(s, sizeof s, "DANSOZ\n{FFFFFF}Bahsis icin yaklas");
        else if(NpcType[n] == NT_KUMAR) format(s, sizeof s, "KRUPIYE\n{FFFFFF}Oynamak icin yaklas");
        else format(s, sizeof s, "BERBER\n{FFFFFF}Tras icin yaklas");
        NpcLab[n] = Create3DTextLabel(s, 0xFFCC00FF, NpcX[n], NpcY[n], NpcZ[n] + 1.15, 8.0, MK_VW + m, 1);
        NpcUsed[n] = true;
        NpcAn[n] = random(sizeof NpcDans);
        NpcBekle[n] = 12 + random(8);
        NpcAnim(n);
    }
}

public OnActorStreamIn(actorid, forplayerid)
{
    for(new n = 0; n < MAX_NPC; n++)
        if(NpcUsed[n] && NpcId[n] == actorid) { if(!NpcMesgul[n]) NpcAnim(n); break; }
    return 1;
}

// Dansci 6-10 saniyede bir hareket degistirir
public NpcTick()
{
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(!NpcUsed[n] || NpcType[n] != NT_DANS || NpcMesgul[n]) continue;
        if(--NpcBekle[n] > 0) continue;
        NpcBekle[n] = 12 + random(8);
        NpcAn[n]++;
        NpcAnim(n);
    }
    return 1;
}

// Animasyonlarin oyuncuda yuklu olmasi gerekir
stock NpcPreload(playerid)
{
    ApplyAnimation(playerid, "STRIP", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "CASINO", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "BAR", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "HAIRCUTS", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "PED", "null", 4.1, 0, 0, 0, 0, 0);
}

// Oyuncunun mekaninda, menzildeki en yakin NPC
stock NpcBul(playerid)
{
    new m = P[playerid][pInMek], best = -1, Float:bd = 100.0;
    if(m < 0 || m >= MAX_MEKAN || GetPlayerVirtualWorld(playerid) != MK_VW + m) return -1;
    for(new k = 0; k < NPC_PER; k++)
    {
        new n = m * NPC_PER + k;
        if(!NpcUsed[n]) continue;
        new Float:d = GetPlayerDistanceFromPoint(playerid, NpcX[n], NpcY[n], NpcZ[n]);
        new Float:menzil = (NpcType[n] == NT_BARMEN) ? 3.0 : 2.4;
        if(d < menzil && d < bd) { bd = d; best = n; }
    }
    return best;
}

stock NpcMenu(playerid, n)
{
    new s[400], r[48];
    if(NpcType[n] == NT_KUMAR) return ShowCasino(playerid);
    P[playerid][pTmp] = n;
    if(NpcType[n] == NT_BARMEN)
    {
        for(new i = 0; i < ICKI_SAYISI; i++) { format(r, sizeof r, "%s  -  $%d\n", IckiAd[i], IckiFiyat[i]); strcat(s, r); }
        return ShowPlayerDialog(playerid, D_BAR, DIALOG_STYLE_LIST, "Barmen", s, "Satin Al", "Kapat");
    }
    if(NpcType[n] == NT_DANS)
    {
        for(new i = 0; i < sizeof Bahsis; i++) { format(r, sizeof r, "$%d bahsis ver\n", Bahsis[i]); strcat(s, r); }
        return ShowPlayerDialog(playerid, D_DANS, DIALOG_STYLE_LIST, "Para Ver", s, "Ver", "Kapat");
    }
    for(new i = 0; i < 12; i++) { format(r, sizeof r, "Tarz %d  -  $%d\n", i + 1, BERBER_UCRET); strcat(s, r); }
    return ShowPlayerDialog(playerid, D_BERBER, DIALOG_STYLE_LIST, "Berber - Yeni Tarz", s, "Sec", "Kapat");
}

// FastTick'ten cagrilir: yaklasinca menu bir kez acilir, uzaklasinca sifirlanir
stock NpcYakin(playerid)
{
    if(SrvNpc[playerid] != -1) return;
    new son = NpcSon[playerid];
    if(son != -1)
    {
        if(NpcUsed[son] && P[playerid][pInMek] == son / NPC_PER &&
            GetPlayerDistanceFromPoint(playerid, NpcX[son], NpcY[son], NpcZ[son]) < 3.6) return;
        NpcSon[playerid] = -1;
    }
    new n = NpcBul(playerid);
    if(n == -1) return;
    NpcSon[playerid] = n;
    NpcMenu(playerid, n);
}

// Islemi bitirir, NPC eski haline doner
stock SrvBitir(playerid)
{
    new n = SrvNpc[playerid];
    SrvTok[playerid]++;
    SrvNpc[playerid] = -1;
    if(n == -1 || !NpcUsed[n]) return;
    NpcMesgul[n] = false;
    SetActorFacingAngle(NpcId[n], NpcA[n]);
    NpcAnim(n);
}

// Menuden secim yapildi
stock SrvBasla(playerid, n, sec)
{
    if(n < 0 || n >= MAX_NPC || !NpcUsed[n] || P[playerid][pInMek] != n / NPC_PER ||
        GetPlayerDistanceFromPoint(playerid, NpcX[n], NpcY[n], NpcZ[n]) > 4.5)
        return SendClientMessage(playerid, C_RED, "Uzaklastin.");
    if(SrvNpc[playerid] != -1 || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 1;
    if(NpcMesgul[n]) return SendClientMessage(playerid, C_GREY, "Su an baskasiyla ilgileniyor, biraz bekle.");
    new price = 0, a = NpcId[n];
    if(NpcType[n] == NT_BARMEN) { if(sec < 0 || sec >= ICKI_SAYISI) return 1; price = IckiFiyat[sec]; }
    else if(NpcType[n] == NT_DANS) { if(sec < 0 || sec >= sizeof Bahsis) return 1; price = Bahsis[sec]; }
    else if(NpcType[n] == NT_BERBER)
    {
        if(sec < 0 || sec >= 12) return 1;
        new d = P[playerid][pDept];
        if(P[playerid][pDuty] || (d && P[playerid][pSkin] == DeptSkin[d]))
            return SendClientMessage(playerid, C_RED, "Once uniformani cikar (sivil kiyafet).");
        price = BERBER_UCRET;
    }
    else return 1;
    if(GetPlayerMoney(playerid) < price) return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
    GivePlayerMoney(playerid, -price);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new Float:yuz = atan2(y - NpcY[n], x - NpcX[n]) - 90.0;   // NPC'nin musteriye bakma acisi
    SetPlayerFacingAngle(playerid, yuz + 180.0);
    NpcMesgul[n] = true;
    SrvNpc[playerid] = n; SrvSec[playerid] = sec; SrvNo[playerid] = 0;
    SrvTok[playerid]++;
    new ms;
    if(NpcType[n] == NT_BARMEN)
    {
        // barmen arkasini donup raftan sise alir
        SetActorFacingAngle(a, yuz + 180.0);
        ApplyActorAnimation(a, "BAR", "Barserve_bottle", 4.1, 0, 0, 0, 1, 0);
        ApplyAnimation(playerid, "BAR", "Barcustom_order", 4.1, 0, 0, 0, 1, 0, 1);
        ms = 2500;
    }
    else if(NpcType[n] == NT_DANS)
    {
        SetActorFacingAngle(a, yuz);
        ApplyActorAnimation(a, "STRIP", "STR_C1", 4.1, 1, 0, 0, 0, 0);
        ApplyAnimation(playerid, "STRIP", "PLY_CASH", 4.1, 0, 0, 0, 0, 0, 1);
        new s[48];
        format(s, sizeof s, "~g~-$%d BAHSIS", price);
        GameTextForPlayer(playerid, s, 2500, 4);
        ms = 2500;
    }
    else
    {
        SetActorFacingAngle(a, yuz);
        ApplyActorAnimation(a, "HAIRCUTS", "BRB_Cut", 4.1, 1, 0, 0, 0, 0);
        ApplyAnimation(playerid, "HAIRCUTS", "BRB_Sit_Loop", 4.1, 1, 0, 0, 0, 0, 1);
        GameTextForPlayer(playerid, "~y~Tras oluyorsun...", 4000, 4);
        ms = 5000;
    }
    SetTimerEx("SrvAdim", ms, false, "ii", playerid, SrvTok[playerid]);
    return 1;
}

public SrvAdim(playerid, token)
{
    if(!IsPlayerConnected(playerid) || token != SrvTok[playerid]) return 1;
    new n = SrvNpc[playerid];
    if(n == -1) return 1;
    if(!NpcUsed[n] || GetPlayerVirtualWorld(playerid) != MK_VW + n / NPC_PER) { ClearAnimations(playerid); SrvBitir(playerid); return 1; }
    new a = NpcId[n], sec = SrvSec[playerid], Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new Float:yuz = atan2(y - NpcY[n], x - NpcX[n]) - 90.0;
    SrvNo[playerid]++;
    if(NpcType[n] == NT_BARMEN)
    {
        if(SrvNo[playerid] == 1)
        {
            // on tarafa donup ickiyi verir
            SetActorFacingAngle(a, yuz);
            ApplyActorAnimation(a, "BAR", "Barserve_give", 4.1, 0, 0, 0, 1, 0);
            ApplyAnimation(playerid, "BAR", "Barcustom_get", 4.1, 0, 0, 0, 1, 0, 1);
            SetTimerEx("SrvAdim", 2000, false, "ii", playerid, token);
            return 1;
        }
        ClearAnimations(playerid);
        SetPlayerSpecialAction(playerid, sec == 0 ? SPECIAL_ACTION_DRINK_BEER : (sec == 1 ? SPECIAL_ACTION_DRINK_WINE : SPECIAL_ACTION_DRINK_SPRUNK));
        new s[64];
        format(s, sizeof s, "%s aldin. Icmek icin ates tusuna bas.", IckiAd[sec]);
        SendClientMessage(playerid, C_GREEN, s);
    }
    else if(NpcType[n] == NT_DANS)
    {
        if(SrvNo[playerid] == 1)
        {
            ClearAnimations(playerid);
            ApplyActorAnimation(a, "STRIP", "strip_G", 4.1, 1, 0, 0, 0, 0);
            SetTimerEx("SrvAdim", 5000, false, "ii", playerid, token);
            return 1;
        }
    }
    else
    {
        ClearAnimations(playerid);
        new skin = P[playerid][pGender] == 0 ? TarzErkek[sec] : TarzKadin[sec];
        P[playerid][pSkin] = skin;
        P[playerid][pCiv] = skin;
        SetPlayerSkin(playerid, skin);
        SavePlayer(playerid);
        SendClientMessage(playerid, C_GREEN, "Yeni tarzin hazir.");
    }
    SrvBitir(playerid);
    return 1;
}

// =====================================================
//  HIZ SAYACI ve HIZ LIMITI  - hiz.cfg
// =====================================================
new bool:HzUsed[MAX_HZ], HzLim[MAX_HZ], Float:HzX[MAX_HZ], Float:HzY[MAX_HZ], Float:HzR[MAX_HZ];
new bool:SpdOn[MAX_PLAYERS], PlayerText:SpdTD[MAX_PLAYERS][4], SpdWarn[MAX_PLAYERS];

stock SaveHz()
{
    new File:h = fopen("hiz.cfg", io_write), s[96];
    if(!h) return;
    for(new i = 0; i < MAX_HZ; i++)
    {
        if(!HzUsed[i]) continue;
        format(s, sizeof s, "%d|%d|%.2f|%.2f|%.2f\r\n", i, HzLim[i], HzX[i], HzY[i], HzR[i]);
        fwrite(h, s);
    }
    fclose(h);
}

stock LoadHz()
{
    new File:h = fopen("hiz.cfg", io_read), line[96], v[24];
    if(!h) return;
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new i = strval(v);
        if(i < 0 || i >= MAX_HZ) continue;
        GetPiece(line, 1, v); HzLim[i] = strval(v);
        GetPiece(line, 2, v); HzX[i] = floatstr(v);
        GetPiece(line, 3, v); HzY[i] = floatstr(v);
        GetPiece(line, 4, v); HzR[i] = floatstr(v);
        HzUsed[i] = true;
    }
    fclose(h);
}

// Once admin bolgeleri (en kucuk alan oncelikli), sonra sehir ici 80 / sehir disi 120
stock SpeedLimit(playerid)
{
    new Float:x, Float:y, Float:z, lim = 0, Float:best = 100000.0;
    GetPlayerPos(playerid, x, y, z);
    for(new i = 0; i < MAX_HZ; i++)
        if(HzUsed[i] && HzR[i] < best && IsPlayerInRangeOfPoint(playerid, HzR[i], HzX[i], HzY[i], z)) { best = HzR[i]; lim = HzLim[i]; }
    if(lim) return lim;
    if(x > 50.0 && x < 2930.0 && y > -2750.0 && y < -850.0) return 80;     // Los Santos
    if(x > -2800.0 && x < -1500.0 && y > -300.0 && y < 1450.0) return 80;  // San Fierro
    if(x > 900.0 && x < 2900.0 && y > 650.0 && y < 2900.0) return 80;      // Las Venturas
    return 120;
}

stock SpeedHide(playerid)
{
    if(!SpdOn[playerid]) return;
    for(new i = 0; i < 4; i++) PlayerTextDrawDestroy(playerid, SpdTD[playerid][i]);
    SpdOn[playerid] = false;
}

public SpeedTick()
{
    new s[48], Float:vx, Float:vy, Float:vz;
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!IsPlayerConnected(p)) continue;
        new st = GetPlayerState(p);
        if(!P[p][pLogged] || P[p][pMode] != 0 || (st != PLAYER_STATE_DRIVER && st != PLAYER_STATE_PASSENGER))
        {
            SpeedHide(p);
            continue;
        }
        if(!SpdOn[p])
        {
            SpdTD[p][0] = PTBox(p, 260.0, 372.0, 120.0, 54.0, 0x0D0A1CCC);
            SpdTD[p][1] = PTText(p, 297.0, 376.0, "0", C_WHITE, 0.6, 3, 2);
            SpdTD[p][2] = PTText(p, 297.0, 405.0, "KM/H", C_GREY, 0.2, 2, 2);
            SpdTD[p][3] = PTText(p, 352.0, 380.0, "_", C_WHITE, 0.26, 2, 2);
            SpdOn[p] = true;
        }
        GetVehicleVelocity(GetPlayerVehicleID(p), vx, vy, vz);
        new kmh = floatround(floatsqroot(vx * vx + vy * vy + vz * vz) * 180.0);
        new lim = SpeedLimit(p), bool:over = (kmh > lim);
        new bzv = GetPlayerVehicleID(p);
        if(BzMotorlu(GetVehicleModel(bzv)))
        {
            new bz = floatround(100.0 - BzEksik[bzv], floatround_ceil);
            format(s, sizeof s, "KM/H  %sBENZIN %d", bz <= 20 ? ("~r~") : ("~y~"), bz);
        }
        else format(s, sizeof s, "KM/H");
        PlayerTextDrawSetString(p, SpdTD[p][2], s);
        format(s, sizeof s, "%s%d", over ? ("~r~") : ("~w~"), kmh);
        PlayerTextDrawSetString(p, SpdTD[p][1], s);
        format(s, sizeof s, "~r~LIMIT~n~~w~%d%s", lim, over ? ("~n~~r~YAVASLA") : (""));
        PlayerTextDrawSetString(p, SpdTD[p][3], s);
        if(over && st == PLAYER_STATE_DRIVER && GetTickCount() - SpdWarn[p] > 4000)
        {
            SpdWarn[p] = GetTickCount();
            PlayerPlaySound(p, 1085, 0.0, 0.0, 0.0);
        }
    }
    return 1;
}

// =====================================================
//  KURYE MESLEGI
//  Haritadaki kamyon ikonuna git -> oka yuru veya /kurye
//  Paketi al -> teslim et -> para kazan. Bitirmek: /kuryebitir
// =====================================================
#define KR_X         1752.0      // ise baslama noktasi (Unity Station onu)
#define KR_Y         -1894.0
#define KR_Z         13.55
#define KR_AX        1760.0      // kurye aracinin cikacagi yer
#define KR_AY        -1894.0
#define KR_AA        270.0
#define KR_MODEL     482         // Burrito
#define KR_ICON      99          // harita ikon slotu
#define KR_ICON_TIP  51          // kamyon ikonu
#define KR_TABAN     1500        // taban ucret
#define KR_METRE     2           // metre basina ek ucret

new const KrAd[][] = {
    "Idlewood 24/7", "Ganton Spor Salonu", "Havalimani", "Belediye", "Hastane",
    "Polis Merkezi", "Idlewood Pizzaci", "Santa Maria Sahili", "Vinewood Burger", "Grove Street"
};
new const Float:KrPos[][3] = {
    {1833.0, -1842.5, 13.4}, {2229.0, -1722.0, 13.4}, {1642.3, -2334.6, 13.4}, {1481.0, -1740.0, 13.4}, {1180.0, -1338.0, 13.4},
    {1535.0, -1673.0, 13.3}, {2105.0, -1806.0, 13.4}, {370.0, -1790.0, 5.4}, {1199.0, -920.0, 43.0}, {2495.0, -1668.0, 13.3}
};

new KrPickup = -1;

stock KrKur()
{
    KrPickup = CreatePickup(1239, 1, KR_X, KR_Y, KR_Z, 0);
    Create3DTextLabel("KURYE ISI\n{FFFFFF}Ise baslamak icin oka yuru veya /kurye", 0xFFCC00FF, KR_X, KR_Y, KR_Z + 0.8, 25.0, 0, 0);
}

stock KrHedef(playerid, n, const baslik[])
{
    new s[128];
    SetPlayerRaceCheckpoint(playerid, 1, KrPos[n][0], KrPos[n][1], KrPos[n][2], 0.0, 0.0, 0.0, 5.0);
    GpsSet(playerid, KrPos[n][0], KrPos[n][1], KrPos[n][2], 0);
    format(s, sizeof s, "[KURYE] %s: %s (haritadaki kirmizi isaret)", baslik, KrAd[n]);
    SendClientMessage(playerid, C_GREEN, s);
}

stock KrYeniSiparis(playerid)
{
    KrAl[playerid] = random(sizeof KrPos);
    KrVer[playerid] = (KrAl[playerid] + 1 + random(sizeof KrPos - 1)) % sizeof KrPos;   // alis ile ayni olmaz
    KrDurum[playerid] = 1;
    KrHedef(playerid, KrAl[playerid], "Paketi al");
}

stock KrBitir(playerid, const neden[])
{
    if(!KrDurum[playerid]) return 0;
    KrDurum[playerid] = 0;
    DisablePlayerRaceCheckpoint(playerid);
    GpsStop(playerid);
    if(KrVeh[playerid]) { VehDestroy(KrVeh[playerid]); KrVeh[playerid] = 0; }
    new s[128];
    format(s, sizeof s, "[KURYE] Is bitti: %s", neden);
    SendClientMessage(playerid, C_GREY, s);
    return 1;
}

stock KrBasla(playerid)
{
    if(KrDurum[playerid]) return SendClientMessage(playerid, C_RED, "Zaten kuryesin. Birakmak icin /kuryebitir");
    if(Is[playerid]) return SendClientMessage(playerid, C_RED, "Once diger isini birak: /isbitir");
    if(P[playerid][pJail] > 0) return SendClientMessage(playerid, C_RED, "Hapiste calisamazsin.");
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0
        || !IsPlayerInRangeOfPoint(playerid, 6.0, KR_X, KR_Y, KR_Z))
        return SendClientMessage(playerid, C_RED, "Yaya olarak kurye noktasinda olmalisin (haritadaki kamyon ikonu).");
    new v = NewVeh(KR_MODEL, KR_AX, KR_AY + float(playerid % 5) * 4.0, KR_Z + 0.3, KR_AA, 6, 1);
    if(v == INVALID_VEHICLE_ID || v == 0) return SendClientMessage(playerid, C_RED, "Arac olusturulamadi.");
    KrVeh[playerid] = v;
    PutPlayerInVehicle(playerid, v, 0);
    KrYeniSiparis(playerid);
    return 1;
}

public OnPlayerEnterRaceCheckpoint(playerid)
{
    EkCheckpoint(playerid);
    if(!KrDurum[playerid]) return 1;
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != KrVeh[playerid])
    {
        GameTextForPlayer(playerid, "~r~KURYE ARACIYLA GEL", 2500, 4);
        return 1;
    }
    DisablePlayerRaceCheckpoint(playerid);
    GpsStop(playerid);
    PlayerPlaySound(playerid, 1058, 0.0, 0.0, 0.0);
    if(KrDurum[playerid] == 1)
    {
        KrDurum[playerid] = 2;
        GameTextForPlayer(playerid, "~y~PAKET ALINDI", 2500, 4);
        KrHedef(playerid, KrVer[playerid], "Teslim et");
        return 1;
    }
    new a = KrAl[playerid], b = KrVer[playerid], s[128];
    new Float:dx = KrPos[a][0] - KrPos[b][0], Float:dy = KrPos[a][1] - KrPos[b][1];
    new ucret = KR_TABAN + floatround(floatsqroot(dx * dx + dy * dy)) * KR_METRE;
    GivePlayerMoney(playerid, ucret);
    XpVer(playerid, 10);
    SavePlayer(playerid);
    format(s, sizeof s, "[KURYE] Teslimat tamam! Kazanc: $%d. Birakmak icin /kuryebitir", ucret);
    SendClientMessage(playerid, C_GREEN, s);
    GameTextForPlayer(playerid, "~g~TESLIM EDILDI", 2500, 4);
    KrYeniSiparis(playerid);
    return 1;
}

// =====================================================
//  BENZIN SISTEMI
//  Benzinlikte arac dururken /benzin (tekrar yazinca durur)
//  Yolda kalirsan: /benzincagir
// =====================================================
#define BZ_LITRE     20          // 1 litre fiyati
#define BZ_YARDIM    1500        // yol yardimi ucreti (20 litre)
#define BZ_ICON      95          // en yakin benzinlik (sari kare)
#define BZ_MENZIL    15.0

new const Float:BzYer[][3] = {
    {1941.0, -1774.0, 13.4}, {1004.0, -939.0, 42.1}, {-90.0, -1169.0, 2.4}, {672.0, -565.0, 16.3},
    {1381.0, 459.0, 19.9}, {70.0, 1219.0, 18.8}, {611.0, 1695.0, 7.0}, {-1606.0, -2713.0, 48.5},
    {-2244.0, -2561.0, 31.9}, {-1676.0, 414.0, 7.2}, {-2026.0, 157.0, 29.0}, {-2410.0, 975.0, 45.3},
    {-1329.0, 2677.0, 50.0}, {-1471.0, 1864.0, 32.6}, {2115.0, 920.0, 10.8}, {2202.0, 2475.0, 10.8},
    {1596.0, 2200.0, 10.8}, {2640.0, 1106.0, 10.8}, {2147.0, 2748.0, 10.8}
};

stock BzKur()
{
    for(new i = 0; i < sizeof BzYer; i++)
    {
        CreatePickup(1650, 1, BzYer[i][0], BzYer[i][1], BzYer[i][2], 0);
        Create3DTextLabel("BENZINLIK\n{FFFFFF}Aracta dur ve /benzin yaz", 0xFFCC00FF, BzYer[i][0], BzYer[i][1], BzYer[i][2] + 0.8, 30.0, 0, 0);
    }
    SetTimer("BenzinTick", 500, true);
    SetTimer("KazaTick", 150, true);
}

// benzin kullanan arac mi (bisiklet, hava, deniz, romork, oyuncak haric)
stock BzMotorlu(model)
{
    switch(model)
    {
        case 417, 425, 430, 435, 441, 446, 447, 449, 450, 452, 453, 454, 460, 464, 465, 469, 472, 473, 476, 481, 484, 487, 488,
             493, 497, 501, 509, 510, 511, 512, 513, 519, 520, 537, 538, 548, 553, 563, 564, 569, 570, 577, 584, 590..595,
             606..608, 610, 611: return 0;
    }
    return 1;
}

stock BzIcon(playerid)
{
    new best = 0, Float:bd = 100000.0;
    for(new i = 0; i < sizeof BzYer; i++)
    {
        new Float:d = GetPlayerDistanceFromPoint(playerid, BzYer[i][0], BzYer[i][1], BzYer[i][2]);
        if(d < bd) { bd = d; best = i; }
    }
    SetPlayerMapIcon(playerid, BZ_ICON, BzYer[best][0], BzYer[best][1], BzYer[best][2], 0, 0xFFFF00FF, MAPICON_GLOBAL);
}

stock bool:BzYakin(playerid)
{
    for(new i = 0; i < sizeof BzYer; i++)
        if(IsPlayerInRangeOfPoint(playerid, BZ_MENZIL, BzYer[i][0], BzYer[i][1], BzYer[i][2])) return true;
    return false;
}

stock BzMotor(v, durum)
{
    new eng, lig, alm, dor, bon, boo, obj;
    GetVehicleParamsEx(v, eng, lig, alm, dor, bon, boo, obj);
    SetVehicleParamsEx(v, durum, lig, alm, dor, bon, boo, obj);
}

stock BzHiz(v)
{
    new Float:x, Float:y, Float:z;
    GetVehicleVelocity(v, x, y, z);
    return floatround(floatsqroot(x * x + y * y + z * z) * 180.0);
}

stock BzKomut(playerid)
{
    if(BzDolum[playerid]) { BzDolum[playerid] = 0; return SendClientMessage(playerid, C_GREY, "[BENZIN] Dolum durduruldu."); }
    new v = GetPlayerVehicleID(playerid);
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || !BzMotorlu(GetVehicleModel(v))) return SendClientMessage(playerid, C_RED, "Motorlu bir aracin surucusu olmalisin.");
    if(!BzYakin(playerid)) return SendClientMessage(playerid, C_RED, "Bir benzinlikte olmalisin (haritadaki sari kare).");
    if(BzHiz(v) > 3) return SendClientMessage(playerid, C_RED, "Once araci durdur.");
    if(BzEksik[v] < 1.0) return SendClientMessage(playerid, C_GREY, "Depo zaten dolu.");
    BzDolum[playerid] = v;
    return SendClientMessage(playerid, C_GREEN, "[BENZIN] Dolum basladi. Durdurmak icin tekrar /benzin");
}

stock BzCagir(playerid)
{
    new v = GetPlayerVehicleID(playerid);
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || !BzMotorlu(GetVehicleModel(v))) return SendClientMessage(playerid, C_RED, "Benzini biten aracin surucu koltugunda olmalisin.");
    if(BzEksik[v] < 95.0) return SendClientMessage(playerid, C_RED, "Benzinin henuz bitmedi.");
    if(GetPlayerMoney(playerid) < BZ_YARDIM) return SendClientMessage(playerid, C_RED, "Yol yardimi icin $1500 gerekli.");
    GivePlayerMoney(playerid, -BZ_YARDIM);
    BzEksik[v] = 80.0;
    BzMotor(v, 1);
    return SendClientMessage(playerid, C_GREEN, "[BENZIN] Yol yardimi 20 litre getirdi.");
}

public BenzinTick()
{
    new bool:islendi[MAX_VEHICLES + 1];
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!IsPlayerConnected(p) || !P[p][pLogged]) continue;
        BzIcon(p);
        new v = GetPlayerVehicleID(p);
        if(GetPlayerState(p) != PLAYER_STATE_DRIVER || v <= 0 || v > MAX_VEHICLES || !BzMotorlu(GetVehicleModel(v))) { BzDolum[p] = 0; continue; }
        if(islendi[v]) continue;
        islendi[v] = true;
        new kmh = BzHiz(v);
        if(BzDolum[p])
        {
            if(BzDolum[p] != v || kmh > 3 || !BzYakin(p) || GetPlayerMoney(p) < BZ_LITRE * 4)
            {
                BzDolum[p] = 0;
                SendClientMessage(p, C_GREY, "[BENZIN] Dolum durdu (hareket ettin ya da paran yetmiyor).");
            }
            else
            {
                new Float:ekle = BzEksik[v] < 4.0 ? BzEksik[v] : 4.0, s[64];
                BzEksik[v] -= ekle;
                GivePlayerMoney(p, -floatround(ekle * BZ_LITRE, floatround_ceil));
                format(s, sizeof s, "~y~BENZIN ~w~%d%%", floatround(100.0 - BzEksik[v]));
                GameTextForPlayer(p, s, 900, 4);
                PlayerPlaySound(p, 1134, 0.0, 0.0, 0.0);
                if(BzEksik[v] < 0.5)
                {
                    BzEksik[v] = 0.0; BzDolum[p] = 0;
                    BzMotor(v, 1);
                    SavePlayer(p);
                    SendClientMessage(p, C_GREEN, "[BENZIN] Depo doldu.");
                }
                continue;
            }
        }
        if(BzEksik[v] >= 100.0)
        {
            BzMotor(v, 0);
            GameTextForPlayer(p, "~r~BENZIN BITTI~n~~w~/benzincagir", 900, 4);
            continue;
        }
        new Float:once = BzEksik[v];
        BzEksik[v] += 0.02 + float(kmh) * 0.0006;      // tuketim: sayilari buyutursen hizli biter
        if(once < 80.0 && BzEksik[v] >= 80.0) SendClientMessage(p, C_RED, "[BENZIN] Benzin azaldi! En yakin benzinlige git (sari kare).");
        if(BzEksik[v] >= 100.0)
        {
            BzEksik[v] = 100.0;
            BzMotor(v, 0);
            SendClientMessage(p, C_RED, "[BENZIN] Benzin bitti! /benzincagir");
        }
    }
    return 1;
}

// =====================================================
//  KAZA SISTEMI  (100 km/h ustunde carpma)
//  firlama -> yerde yuvarlanma -> baygin yatma -> ayaga kalkma
// =====================================================
#define KAZA_HIZ     100         // kaza icin gereken en az hiz
#define KAZA_DUSUS   45          // aniden kaybedilmesi gereken hiz

stock KazaSifirla(playerid)
{
    KazaDurum[playerid] = 0; KazaTok[playerid]++; KazaArac[playerid] = 0;
    for(new i = 0; i < 3; i++) KazaHiz[playerid][i] = 0;
}

// kazadan sonra arac tekrar surulebilsin: yanmasin, ters kalmasin, motor calissin
stock KazaAracDuzelt(v)
{
    if(v <= 0 || v > MAX_VEHICLES || !GetVehicleModel(v)) return;
    new Float:can, Float:a, bool:bos = true;
    GetVehicleHealth(v, can);
    if(can < 400.0) SetVehicleHealth(v, 400.0);
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i) && IsPlayerInVehicle(i, v)) bos = false;
    if(bos)
    {
        GetVehicleZAngle(v, a);
        SetVehicleZAngle(v, a);      // takla attiysa duzeltir
    }
    if(BzEksik[v] < 100.0) BzMotor(v, 1);
}

// kamera aracin etrafinda donerek araci takip eder
stock KazaKamera(playerid)
{
    new v = KazaV[playerid];
    if(v <= 0 || !GetVehicleModel(v)) return;
    new Float:x, Float:y, Float:z;
    GetVehiclePos(v, x, y, z);
    KazaAci[playerid] += 2.0;
    new Float:cx = x + 9.0 * floatsin(KazaAci[playerid], degrees);
    new Float:cy = y + 9.0 * floatcos(KazaAci[playerid], degrees);
    new Float:cz = z + 3.5;
    InterpolateCameraPos(playerid, KazaCam[playerid][0], KazaCam[playerid][1], KazaCam[playerid][2], cx, cy, cz, 160, CAMERA_MOVE);
    InterpolateCameraLookAt(playerid, KazaBak[playerid][0], KazaBak[playerid][1], KazaBak[playerid][2], x, y, z, 160, CAMERA_MOVE);
    KazaCam[playerid][0] = cx; KazaCam[playerid][1] = cy; KazaCam[playerid][2] = cz;
    KazaBak[playerid][0] = x; KazaBak[playerid][1] = y; KazaBak[playerid][2] = z;
}

stock KazaBitir(playerid)
{
    if(!KazaDurum[playerid]) return;
    KazaAracDuzelt(KazaV[playerid]);
    KazaSifirla(playerid);
    SetPlayerDrunkLevel(playerid, 0);
    TogglePlayerControllable(playerid, 1);
    ClearAnimations(playerid, 1);
    SetCameraBehindPlayer(playerid);
}

stock KazaBaslat(playerid, v, hiz, sira)
{
    new Float:x, Float:y, Float:z, Float:a, Float:vx, Float:vy, Float:vz, Float:can;
    TelKapat(playerid);
    if(Kemer[playerid])
    {
        KazaSon[playerid] = GetTickCount();
        GetPlayerHealth(playerid, can);
        if(!P[playerid][pGod]) SetPlayerHealth(playerid, can > 15.0 ? can - 8.0 : can);
        PlayerPlaySound(playerid, 1159, 0.0, 0.0, 0.0);
        GameTextForPlayer(playerid, "~y~KEMER SENI KORUDU", 2500, 4);
        return;
    }
    GetVehiclePos(v, x, y, z);
    GetVehicleZAngle(v, a);
    GetVehicleVelocity(v, vx, vy, vz);
    KazaDurum[playerid] = 1; KazaTok[playerid]++; KazaSon[playerid] = GetTickCount();
    BzDolum[playerid] = 0;
    // surucu sola, yolcular saga/yukari firlar (duvarin icine girmesin diye yandan)
    new Float:yon = (sira % 2) ? 1.0 : -1.0, Float:uzak = 2.4 + float(sira / 2) * 1.0;
    new Float:px = x + yon * uzak * floatcos(a, degrees), Float:py = y + yon * uzak * floatsin(a, degrees);
    SetPlayerPos(playerid, px, py, z + 1.2);
    SetPlayerFacingAngle(playerid, a);
    SetPlayerVelocity(playerid, vx * 0.5 + yon * 0.12 * floatcos(a, degrees), vy * 0.5 + yon * 0.12 * floatsin(a, degrees), 0.25);
    // sinematik kamera: araci takip eder
    KazaV[playerid] = v;
    KazaAci[playerid] = a + 90.0 * yon;
    KazaCam[playerid][0] = x + 9.0 * floatsin(KazaAci[playerid], degrees);
    KazaCam[playerid][1] = y + 9.0 * floatcos(KazaAci[playerid], degrees);
    KazaCam[playerid][2] = z + 3.5;
    KazaBak[playerid][0] = x; KazaBak[playerid][1] = y; KazaBak[playerid][2] = z;
    SetPlayerCameraPos(playerid, KazaCam[playerid][0], KazaCam[playerid][1], KazaCam[playerid][2]);
    SetPlayerCameraLookAt(playerid, x, y, z);
    if(!P[playerid][pGod])
    {
        GetPlayerHealth(playerid, can);
        can -= float(hiz) / 5.0;        // 100 km/h = 20 hasar
        if(can < 5.0) can = 5.0;
        SetPlayerHealth(playerid, can);
    }
    SetPlayerDrunkLevel(playerid, 6000);     // ekran sallanir
    PlayerPlaySound(playerid, 1159, 0.0, 0.0, 0.0);
    GameTextForPlayer(playerid, "~r~KAZA!", 2000, 6);
    SetTimerEx("KazaAdim", 120, false, "iii", playerid, KazaTok[playerid], 1);
}

public KazaAdim(playerid, token, adim)
{
    if(!IsPlayerConnected(playerid) || !KazaDurum[playerid] || KazaTok[playerid] != token) return 1;
    new sure = 0;
    switch(adim)
    {
        case 1: { ApplyAnimation(playerid, "PED", "BIKE_fallR", 4.1, 0, 1, 1, 1, 0, 1); sure = 900; }
        case 2: { ApplyAnimation(playerid, "PED", "KO_skid_front", 4.1, 0, 1, 1, 1, 0, 1); PlayerPlaySound(playerid, 1130, 0.0, 0.0, 0.0); sure = 1400; }
        case 3:
        {
            TogglePlayerControllable(playerid, 0);
            ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.1, 1, 0, 0, 0, 0, 1);
            GameTextForPlayer(playerid, "~w~Basin donuyor...", 2500, 4);
            sure = 3500;
        }
        case 4:
        {
            TogglePlayerControllable(playerid, 1);
            SetPlayerDrunkLevel(playerid, 2500);
            ApplyAnimation(playerid, "PED", "getup_front", 4.1, 0, 0, 0, 0, 0, 1);
            sure = 1500;
        }
        default:
        {
            KazaBitir(playerid);
            return 1;
        }
    }
    SetTimerEx("KazaAdim", sure, false, "iii", playerid, token, adim + 1);
    return 1;
}

public KazaTick()
{
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!IsPlayerConnected(p) || !P[p][pLogged]) continue;
        if(KazaDurum[p]) { KazaKamera(p); continue; }
        new v = GetPlayerVehicleID(p);
        if(P[p][pMode] != 0 || GetPlayerState(p) != PLAYER_STATE_DRIVER || !BzMotorlu(GetVehicleModel(v))) { KazaArac[p] = 0; continue; }
        new Float:can, kmh = BzHiz(v);
        GetVehicleHealth(v, can);
        if(KazaArac[p] != v)
        {
            KazaArac[p] = v; KazaCan[p] = can;
            KazaHiz[p][0] = kmh; KazaHiz[p][1] = kmh; KazaHiz[p][2] = kmh;
            continue;
        }
        new onceki = KazaHiz[p][0];
        if(KazaHiz[p][1] > onceki) onceki = KazaHiz[p][1];
        if(KazaHiz[p][2] > onceki) onceki = KazaHiz[p][2];
        // hizli gidiyordu + aniden yavasladi + arac hasar aldi = kaza (fren yapinca tetiklenmez)
        if(onceki >= KAZA_HIZ && onceki - kmh >= KAZA_DUSUS && KazaCan[p] - can >= 20.0 && GetTickCount() - KazaSon[p] > 3000)
        {
            new sira = 1;
            for(new i = 0; i < MAX_PLAYERS; i++)
                if(i != p && IsPlayerConnected(i) && !KazaDurum[i] && P[i][pMode] == 0 && GetPlayerState(i) == PLAYER_STATE_PASSENGER && GetPlayerVehicleID(i) == v)
                    KazaBaslat(i, v, onceki, sira++);
            KazaBaslat(p, v, onceki, 0);
            KazaAracDuzelt(v);
            continue;
        }
        KazaHiz[p][2] = KazaHiz[p][1]; KazaHiz[p][1] = KazaHiz[p][0]; KazaHiz[p][0] = kmh;
        // hasar bilgisi hizdan once/sonra gelebilir, kisa sure eski degeri tut
        if(kmh >= onceki - 10 || onceki < KAZA_HIZ) KazaCan[p] = can;
    }
    return 1;
}

// =====================================================
//  EK SISTEMLER (v20): telefon, anim, yarali, kemer, meslekler,
//  aclik-susuzluk, canta, ehliyet, polis, soygun
// =====================================================
#define D_ANIM      5000
#define D_CANTA     5001
#define D_ESYA      5002
#define D_VERID     5003
#define D_BAKKAL    5004
#define D_ARA       5005
#define D_SMSID     5006
#define D_SMSYAZ    5007
#define D_HAVALEID  5008
#define D_HAVALE    5009
#define D_HARITA    5010
#define D_TELBILGI  5011
#define ES_N        4
#define IS_BALIK    1
#define IS_MADEN    2
#define IS_COP      3
#define IS_TAKSI    4
#define IS_SINAV    5

new const EsAd[ES_N][] = { "Burger", "Su", "Ilk Yardim Kiti", "Balik" };
new const EsFiyat[ES_N] = { 150, 80, 900, 0 };
new const IsAd[5][] = { "Balikcilik", "Maden", "Copculuk", "Taksi", "Ehliyet Kursu" };
new Float:IsYer[5][3] = {
    {383.0, -2087.5, 7.8}, {588.0, 875.0, -42.5}, {2195.0, -1975.0, 13.55}, {1790.0, -1912.0, 13.4}, {1360.0, -1650.0, 13.4}
};
new IsPick[5] = { -1, ... }, Text3D:IsLab[5];
new const TelRenk[3] = { 0x1E3C72FF, 0x6A1B4DFF, 0x111111FF };

stock EkBaglan(playerid)
{
    for(new i = 0; i < ES_N; i++) Esya[playerid][i] = 0;
    Aclik[playerid] = 100; Susuz[playerid] = 100; Ehliyet[playerid] = 0; Aranan[playerid] = 0; TelTema[playerid] = 0;
    Yarali[playerid] = 0; Kemer[playerid] = 0; Kelepce[playerid] = 0; Is[playerid] = 0; IsAsama[playerid] = 0;
    IsVeh[playerid] = 0; IsActor[playerid] = -1; IsObj[playerid] = -1; TelDurum[playerid] = 0; TelEs[playerid] = -1;
    Soygun[playerid] = 0; SoygunSon[playerid] = 0;
}

stock EkYukle(playerid)
{
    new f[64], line[128], v[24];
    format(f, sizeof f, "ex_%s.ini", PN[playerid]);
    new File:h = fopen(f, io_read);
    if(!h) { Esya[playerid][0] = 3; Esya[playerid][1] = 3; return; }
    fread(h, line);
    fclose(h);
    for(new i = 0; i < ES_N; i++) { GetField(line, i, v); Esya[playerid][i] = strval(v); }
    GetField(line, 4, v); Aclik[playerid] = strval(v);
    GetField(line, 5, v); Susuz[playerid] = strval(v);
    GetField(line, 6, v); Ehliyet[playerid] = strval(v);
    GetField(line, 7, v); Aranan[playerid] = strval(v);
    GetField(line, 8, v); TelTema[playerid] = strval(v) % 3;
}

stock EkKaydet(playerid)
{
    if(!P[playerid][pLogged]) return;
    new f[64], s[128];
    format(f, sizeof f, "ex_%s.ini", PN[playerid]);
    new File:h = fopen(f, io_write);
    if(!h) return;
    format(s, sizeof s, "%d %d %d %d %d %d %d %d %d", Esya[playerid][0], Esya[playerid][1], Esya[playerid][2], Esya[playerid][3],
        Aclik[playerid], Susuz[playerid], Ehliyet[playerid], Aranan[playerid], TelTema[playerid]);
    fwrite(h, s);
    fclose(h);
}

stock IsYenile(i)
{
    new s[128];
    if(IsPick[i] != -1) { DestroyPickup(IsPick[i]); Delete3DTextLabel(IsLab[i]); }
    IsPick[i] = CreatePickup(1239, 1, IsYer[i][0], IsYer[i][1], IsYer[i][2], 0);
    if(i == 0) format(s, sizeof s, "BALIKCILIK\n{FFFFFF}/isbasi - sonra ALT ile olta at\n/baliksat");
    else if(i == 4) format(s, sizeof s, "EHLIYET KURSU\n{FFFFFF}/ehliyet ($2000)");
    else format(s, sizeof s, "%s\n{FFFFFF}Ise baslamak: /isbasi", IsAd[i]);
    IsLab[i] = Create3DTextLabel(s, 0x33CCFFFF, IsYer[i][0], IsYer[i][1], IsYer[i][2] + 0.8, 30.0, 0, 0);
}

stock EkIkon(playerid)
{
    new const renk[5] = { 0x3399FFFF, 0x996633FF, 0x33CC33FF, 0xFF8800FF, 0xFF00FFFF };
    for(new i = 0; i < 5; i++) SetPlayerMapIcon(playerid, 89 + i, IsYer[i][0], IsYer[i][1], IsYer[i][2], 0, renk[i], MAPICON_GLOBAL);
}

stock EkKur()
{
    new File:h = fopen("isyeri.cfg", io_read);
    if(h)
    {
        new line[96], v[24], i = 0;
        while(i < 5 && fread(h, line))
        {
            GetField(line, 0, v); IsYer[i][0] = floatstr(v);
            GetField(line, 1, v); IsYer[i][1] = floatstr(v);
            GetField(line, 2, v); IsYer[i][2] = floatstr(v);
            i++;
        }
        fclose(h);
    }
    for(new i = 0; i < 5; i++) IsYenile(i);
}

stock bool:Polis(playerid)
{
    new d = P[playerid][pDept];
    return strfind(DeptName[d], "polis", true) != -1 || strfind(DeptName[d], "fbi", true) != -1;
}

stock Yakin(a, b, Float:r)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(b, x, y, z);
    return IsPlayerInRangeOfPoint(a, r, x, y, z) && GetPlayerVirtualWorld(a) == GetPlayerVirtualWorld(b) && GetPlayerInterior(a) == GetPlayerInterior(b);
}

stock Anim(playerid, const lib[], const name[], loop)
{
    ApplyAnimation(playerid, lib, "null", 4.1, 0, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, lib, name, 4.1, loop, 0, 0, 0, 0, 1);
}

// ---------------- MESLEKLER ----------------
stock IsBitir(playerid, const neden[])
{
    if(!Is[playerid]) return 0;
    Is[playerid] = 0; IsAsama[playerid] = 0;
    DisablePlayerRaceCheckpoint(playerid);
    GpsStop(playerid);
    RemovePlayerAttachedObject(playerid, 1);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    ClearAnimations(playerid);
    if(IsVeh[playerid]) { VehDestroy(IsVeh[playerid]); IsVeh[playerid] = 0; }
    if(IsActor[playerid] != -1) { DestroyActor(IsActor[playerid]); IsActor[playerid] = -1; }
    if(IsObj[playerid] != -1) { DestroyPlayerObject(playerid, IsObj[playerid]); IsObj[playerid] = -1; }
    new s[128];
    format(s, sizeof s, "[IS] Is bitti: %s", neden);
    SendClientMessage(playerid, C_GREY, s);
    return 1;
}

stock Hedef(playerid, Float:x, Float:y, Float:z, Float:r)
{
    SetPlayerRaceCheckpoint(playerid, 2, x, y, z, 0.0, 0.0, 0.0, r);
    GpsSet(playerid, x, y, z, 0);
}

stock Odeme(playerid, para, const ne[])
{
    new s[128];
    GivePlayerMoney(playerid, para);
    XpVer(playerid, 5);
    SavePlayer(playerid);
    format(s, sizeof s, "[IS] %s +$%d", ne, para);
    SendClientMessage(playerid, C_GREEN, s);
}

// maden: i = 0..2 kaya, 3 = isleme noktasi
stock MadenNokta(i, &Float:x, &Float:y, &Float:z)
{
    x = IsYer[1][0] + (i == 3 ? -8.0 : 6.0);
    y = IsYer[1][1] + (i == 3 ? 0.0 : float(i - 1) * 5.0);
    z = IsYer[1][2];
}

stock MadenSec(playerid)
{
    new Float:x, Float:y, Float:z;
    IsHedefNo[playerid] = random(3);
    IsAsama[playerid] = 1; IsSayac[playerid] = 0;
    MadenNokta(IsHedefNo[playerid], x, y, z);
    if(IsObj[playerid] != -1) DestroyPlayerObject(playerid, IsObj[playerid]);
    IsObj[playerid] = CreatePlayerObject(playerid, 905, x, y, z - 0.5, 0.0, 0.0, 0.0);
    Hedef(playerid, x, y, z, 1.5);
    SendClientMessage(playerid, C_BLUE, "[MADEN] Kayaya git ve ALT ile 5 kez kazma vur.");
}

stock CopSec(playerid)
{
    new const yol[5] = { 0, 1, 6, 9, 5 };
    new n = yol[IsSayac[playerid]];
    IsHedefNo[playerid] = n; IsAsama[playerid] = 1;
    if(IsObj[playerid] != -1) DestroyPlayerObject(playerid, IsObj[playerid]);
    IsObj[playerid] = CreatePlayerObject(playerid, 1264, KrPos[n][0] + 3.0, KrPos[n][1], KrPos[n][2] - 0.4, 0.0, 0.0, 0.0);
    Hedef(playerid, KrPos[n][0] + 3.0, KrPos[n][1], KrPos[n][2], 1.5);
    SendClientMessage(playerid, C_BLUE, "[COP] Cop torbasina git, aractan in ve ALT ile al.");
}

stock TaksiMusteri(playerid)
{
    new n = random(sizeof KrPos);
    IsHedefNo[playerid] = n; IsAsama[playerid] = 1; IsSayac[playerid] = 0;
    IsActor[playerid] = CreateActor(random(2) ? 12 : 23, KrPos[n][0] + 2.5, KrPos[n][1], KrPos[n][2] + 0.6, 90.0);
    ApplyActorAnimation(IsActor[playerid], "ON_LOOKERS", "wave_loop", 4.1, 1, 0, 0, 0, 0);
    Hedef(playerid, KrPos[n][0], KrPos[n][1], KrPos[n][2], 6.0);
    new s[128];
    format(s, sizeof s, "[TAKSI] Musteri bekliyor: %s. Yaninda dur.", KrAd[n]);
    SendClientMessage(playerid, C_GREEN, s);
}

stock IsBasi(playerid)
{
    if(Is[playerid] || KrDurum[playerid]) return SendClientMessage(playerid, C_RED, "Zaten bir istesin. /isbitir veya /kuryebitir");
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT || P[playerid][pJail] > 0) return SendClientMessage(playerid, C_RED, "Yaya olmalisin.");
    new i = -1;
    for(new k = 0; k < 4; k++) if(IsPlayerInRangeOfPoint(playerid, 6.0, IsYer[k][0], IsYer[k][1], IsYer[k][2])) i = k;
    if(i == -1) return SendClientMessage(playerid, C_RED, "Bir is noktasinda degilsin. Yerler: /meslekler");
    Is[playerid] = i + 1; IsAsama[playerid] = 1; IsSayac[playerid] = 0;
    if(Is[playerid] == IS_BALIK) return SendClientMessage(playerid, C_BLUE, "[BALIK] Iskelede ALT'a basip olta at. Satmak: /baliksat");
    if(Is[playerid] == IS_MADEN) { MadenSec(playerid); return 1; }
    new model = (Is[playerid] == IS_COP) ? 408 : 420;
    IsVeh[playerid] = NewVeh(model, IsYer[i][0] + 5.0, IsYer[i][1] + float(playerid % 5) * 5.0, IsYer[i][2] + 0.5, 0.0, 6, 6);
    PutPlayerInVehicle(playerid, IsVeh[playerid], 0);
    if(Is[playerid] == IS_COP) CopSec(playerid);
    else TaksiMusteri(playerid);
    return 1;
}

stock SinavBasla(playerid)
{
    if(Ehliyet[playerid]) return SendClientMessage(playerid, C_GREY, "Ehliyetin zaten var.");
    if(Is[playerid] || KrDurum[playerid]) return SendClientMessage(playerid, C_RED, "Once isini birak.");
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT || !IsPlayerInRangeOfPoint(playerid, 6.0, IsYer[4][0], IsYer[4][1], IsYer[4][2]))
        return SendClientMessage(playerid, C_RED, "Ehliyet kursunda olmalisin (/meslekler).");
    if(GetPlayerMoney(playerid) < 2000) return SendClientMessage(playerid, C_RED, "Sinav ucreti $2000.");
    GivePlayerMoney(playerid, -2000);
    Is[playerid] = IS_SINAV; IsSayac[playerid] = 0; IsAsama[playerid] = 1;
    IsVeh[playerid] = NewVeh(410, IsYer[4][0] + 5.0, IsYer[4][1], IsYer[4][2] + 0.5, 0.0, 1, 1);
    PutPlayerInVehicle(playerid, IsVeh[playerid], 0);
    Hedef(playerid, KrPos[5][0], KrPos[5][1], KrPos[5][2], 6.0);
    return SendClientMessage(playerid, C_BLUE, "[SINAV] 4 noktadan gec. 80 km/h ustu ve araca hasar = kaldin.");
}

stock EkCheckpoint(playerid)
{
    if(!Is[playerid] || GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != IsVeh[playerid]) return;
    if(Is[playerid] == IS_SINAV)
    {
        new const yol[4] = { 5, 3, 0, 6 };
        IsSayac[playerid]++;
        if(IsSayac[playerid] < 4) { new n = yol[IsSayac[playerid]]; Hedef(playerid, KrPos[n][0], KrPos[n][1], KrPos[n][2], 6.0); }
        else
        {
            Ehliyet[playerid] = 1; EkKaydet(playerid);
            IsBitir(playerid, "Tebrikler, EHLIYET aldin!");
        }
    }
    else if(Is[playerid] == IS_COP && IsAsama[playerid] == 4)
    {
        Odeme(playerid, 6000, "Cop turu tamam.");
        IsSayac[playerid] = 0; CopSec(playerid);
    }
}

public EkIsTimer(playerid, tur)
{
    if(!IsPlayerConnected(playerid) || Is[playerid] != tur) return 1;
    TogglePlayerControllable(playerid, 1);
    ClearAnimations(playerid);
    if(tur == IS_MADEN)
    {
        new Float:x, Float:y, Float:z;
        IsAsama[playerid] = 2;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
        SetPlayerAttachedObject(playerid, 1, 905, 6, 0.1, 0.1, -0.1, 0.0, 0.0, 0.0, 0.2, 0.2, 0.2);
        if(IsObj[playerid] != -1) { DestroyPlayerObject(playerid, IsObj[playerid]); IsObj[playerid] = -1; }
        MadenNokta(3, x, y, z);
        Hedef(playerid, x, y, z, 1.5);
        SendClientMessage(playerid, C_BLUE, "[MADEN] Cevheri isleme noktasina gotur ve ALT'a bas.");
    }
    return 1;
}

stock EkTus(playerid, newkeys, oldkeys)
{
    if(!(newkeys & KEY_WALK) || (oldkeys & KEY_WALK) || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT || !Is[playerid]) return;
    new Float:x, Float:y, Float:z;
    if(Is[playerid] == IS_BALIK)
    {
        if(!IsPlayerInRangeOfPoint(playerid, 25.0, IsYer[0][0], IsYer[0][1], IsYer[0][2])) return;
        if(IsAsama[playerid] == 1)
        {
            IsAsama[playerid] = 2; IsSayac[playerid] = 5 + random(8);
            SetPlayerAttachedObject(playerid, 1, 18632, 6, 0.08, 0.02, 0.0, 180.0, 0.0, 0.0);
            Anim(playerid, "SWORD", "sword_IDLE", 1);
            GameTextForPlayer(playerid, "~w~Olta atildi, bekle...", 3000, 4);
        }
        else if(IsAsama[playerid] == 3)
        {
            new n = 1 + random(3), s[64];
            Esya[playerid][3] += n; IsAsama[playerid] = 1;
            ClearAnimations(playerid);
            RemovePlayerAttachedObject(playerid, 1);
            format(s, sizeof s, "[BALIK] %d balik tuttun! Toplam: %d", n, Esya[playerid][3]);
            SendClientMessage(playerid, C_GREEN, s);
        }
    }
    else if(Is[playerid] == IS_MADEN)
    {
        if(IsAsama[playerid] == 1)
        {
            MadenNokta(IsHedefNo[playerid], x, y, z);
            if(!IsPlayerInRangeOfPoint(playerid, 2.5, x, y, z)) return;
            SetPlayerAttachedObject(playerid, 1, 337, 6);   // kurek
            Anim(playerid, "BASEBALL", "Bat_4", 0);
            PlayerPlaySound(playerid, 1131, 0.0, 0.0, 0.0);
            if(++IsSayac[playerid] >= 5)
            {
                IsAsama[playerid] = 9;
                TogglePlayerControllable(playerid, 0);
                SetTimerEx("EkIsTimer", 1200, false, "ii", playerid, IS_MADEN);
            }
        }
        else if(IsAsama[playerid] == 2)
        {
            MadenNokta(3, x, y, z);
            if(!IsPlayerInRangeOfPoint(playerid, 2.5, x, y, z)) return;
            RemovePlayerAttachedObject(playerid, 1);
            SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
            Anim(playerid, "CARRY", "putdwn", 0);
            Odeme(playerid, 1400 + random(900), "Cevher islendi.");
            MadenSec(playerid);
        }
    }
    else if(Is[playerid] == IS_COP)
    {
        new n = IsHedefNo[playerid];
        if(IsAsama[playerid] == 1 && IsPlayerInRangeOfPoint(playerid, 2.5, KrPos[n][0] + 3.0, KrPos[n][1], KrPos[n][2]))
        {
            IsAsama[playerid] = 2;
            DestroyPlayerObject(playerid, IsObj[playerid]); IsObj[playerid] = -1;
            SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
            SetPlayerAttachedObject(playerid, 1, 1264, 6, 0.2, 0.0, -0.1, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5);
            DisablePlayerRaceCheckpoint(playerid);
            SendClientMessage(playerid, C_BLUE, "[COP] Torbayi kamyonun arkasina gotur ve ALT ile at.");
        }
        else if(IsAsama[playerid] == 2)
        {
            new Float:a;
            GetVehiclePos(IsVeh[playerid], x, y, z);
            GetVehicleZAngle(IsVeh[playerid], a);
            x = FrontX(x, a, -5.0); y = FrontY(y, a, -5.0);
            if(!IsPlayerInRangeOfPoint(playerid, 3.0, x, y, z)) return;
            SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
            RemovePlayerAttachedObject(playerid, 1);
            Anim(playerid, "GRENADE", "WEAPON_throwu", 0);
            Odeme(playerid, 500, "Torba atildi.");
            if(++IsSayac[playerid] < 5) CopSec(playerid);
            else
            {
                IsAsama[playerid] = 4;
                Hedef(playerid, IsYer[2][0], IsYer[2][1], IsYer[2][2], 6.0);
                SendClientMessage(playerid, C_GREEN, "[COP] Kamyonu merkeze geri gotur.");
            }
        }
    }
}

// ---------------- TELEFON (dokunmatik) ----------------
stock Spr(playerid, Float:x, Float:y, Float:w, Float:h, const doku[], color, act = 0)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, doku);
    PlayerTextDrawFont(playerid, t, 4);
    PlayerTextDrawTextSize(playerid, t, w, h);
    PlayerTextDrawColor(playerid, t, color);
    if(act) PlayerTextDrawSetSelectable(playerid, t, 1);
    PlayerTextDrawShow(playerid, t);
    UIAdd(playerid, t, act);
}

// yuvarlak koseli dikdortgen
stock Yuvarlak(playerid, Float:x, Float:y, Float:w, Float:h, Float:r, color)
{
    new Float:ry = r * 1.2;
    Spr(playerid, x + r, y, w - r * 2.0, h, "LD_SPAC:white", color);
    Spr(playerid, x, y + ry, w, h - ry * 2.0, "LD_SPAC:white", color);
    Spr(playerid, x - 1.0, y - 1.0, r * 2.0 + 2.0, ry * 2.0 + 2.0, "ld_beat:chit", color);
    Spr(playerid, x + w - r * 2.0 - 1.0, y - 1.0, r * 2.0 + 2.0, ry * 2.0 + 2.0, "ld_beat:chit", color);
    Spr(playerid, x - 1.0, y + h - ry * 2.0 - 1.0, r * 2.0 + 2.0, ry * 2.0 + 2.0, "ld_beat:chit", color);
    Spr(playerid, x + w - r * 2.0 - 1.0, y + h - ry * 2.0 - 1.0, r * 2.0 + 2.0, ry * 2.0 + 2.0, "ld_beat:chit", color);
}

stock Yazi(playerid, Float:x, Float:y, const str[], color, Float:sz, font = 1)
{
    new PlayerText:t = PTText(playerid, x, y, str, color, sz, font, 2);
    PlayerTextDrawSetOutline(playerid, t, 0);
    UIAdd(playerid, t);
}

// buyuk dokunma alani olan buton
stock TelBtn(playerid, Float:x, Float:y, Float:w, Float:h, const str[], color, act)
{
    Spr(playerid, x, y, w, h, "LD_SPAC:white", color, act);
    Yazi(playerid, x + w / 2.0, y + h / 2.0 - 5.0, str, C_WHITE, 0.2);
}

stock TelCiz(playerid)
{
    new s[96], h, m;
    DestroyUI(playerid);
    gettime(h, m);
    Yuvarlak(playerid, 452.0, 128.0, 154.0, 300.0, 14.0, 0x8E8E93FF);             // metal cerceve
    Yuvarlak(playerid, 454.0, 130.0, 150.0, 296.0, 13.0, 0x050505FF);             // siyah kenar
    Yuvarlak(playerid, 459.0, 136.0, 140.0, 284.0, 10.0, TelRenk[TelTema[playerid]]);
    Yuvarlak(playerid, 507.0, 139.0, 44.0, 11.0, 4.5, 0x000000FF);                // dinamik ada
    format(s, sizeof s, "%02d:%02d", h, m);
    Yazi(playerid, 480.0, 139.0, s, C_WHITE, 0.2);
    Yazi(playerid, 578.0, 139.0, "5G 100", C_WHITE, 0.16);
    if(TelDurum[playerid])
    {
        new e = TelEs[playerid];
        Yazi(playerid, 529.0, 180.0, PN[e], C_WHITE, 0.28);
        if(TelDurum[playerid] == 1) s = "Araniyor...";
        else if(TelDurum[playerid] == 2) s = "Seni ariyor";
        else s = "Gorusme: sohbete yaz";
        Yazi(playerid, 529.0, 198.0, s, C_WHITE, 0.19);
        if(TelDurum[playerid] == 2) TelBtn(playerid, 470.0, 340.0, 52.0, 28.0, "AC", 0x34C759FF, 20);
        TelBtn(playerid, TelDurum[playerid] == 2 ? 536.0 : 503.0, 340.0, 52.0, 28.0, "KAPAT", 0xFF3B30FF, 21);
    }
    else
    {
        format(s, sizeof s, "%02d:%02d", h, m);
        Yazi(playerid, 529.0, 155.0, s, C_WHITE, 0.55);
        new const ad[9][] = { "Ara", "Mesaj", "Banka", "Harita", "Taksi", "Canta", "Anim", "112", "Tema" };
        new const renk[9] = { 0x34C759FF, 0x30B0C7FF, 0x1C1C1EFF, 0x007AFFFF, 0xFFCC00FF, 0xAF52DEFF, 0xFF9500FF, 0xFF3B30FF, 0x8E8E93FF };
        for(new i = 0; i < 9; i++)
        {
            new Float:x = 467.0 + float(i % 3) * 44.0, Float:y = 192.0 + float(i / 3) * 54.0;
            Yuvarlak(playerid, x, y, 36.0, 39.0, 7.0, renk[i]);
            Yazi(playerid, x + 18.0, y + 13.0, ad[i], C_WHITE, 0.16);
            Spr(playerid, x, y, 36.0, 39.0, "LD_SPAC:white", 0xFFFFFF00, i + 1);   // gorunmez dokunma alani
        }
        format(s, sizeof s, "Aclik %d  Su %d", Aclik[playerid], Susuz[playerid]);
        Yazi(playerid, 529.0, 362.0, s, C_WHITE, 0.17);
        TelBtn(playerid, 478.0, 380.0, 102.0, 20.0, "KAPAT", 0x00000088, 99);
    }
    Spr(playerid, 502.0, 410.0, 54.0, 3.0, "LD_SPAC:white", C_WHITE);              // ana ekran cizgisi
    SelectTextDraw(playerid, 0x66CCFFFF);
}

stock TelAc(playerid)
{
    if(Yarali[playerid] || Kelepce[playerid]) return SendClientMessage(playerid, C_RED, "Su an telefon kullanamazsin.");
    P[playerid][pMode] = 5;
    if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT) SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USECELLPHONE);
    TelCiz(playerid);
    return 1;
}

stock TelKapat(playerid)
{
    if(P[playerid][pMode] != 5) return;
    P[playerid][pMode] = 0;
    P[playerid][pPickDlg] = false;
    DestroyUI(playerid);
    CancelSelectTextDraw(playerid);
    if(TelDurum[playerid] != 3 && GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_USECELLPHONE) SetPlayerSpecialAction(playerid, SPECIAL_ACTION_STOPUSECELLPHONE);
}

stock AramaBitir(playerid)
{
    if(!TelDurum[playerid]) return;
    new e = TelEs[playerid];
    TelDurum[playerid] = 0; TelEs[playerid] = -1;
    SendClientMessage(playerid, C_GREY, "[TELEFON] Arama sona erdi.");
    if(GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_USECELLPHONE) SetPlayerSpecialAction(playerid, SPECIAL_ACTION_STOPUSECELLPHONE);
    if(P[playerid][pMode] == 5) TelCiz(playerid);
    if(e != -1 && TelEs[e] == playerid) AramaBitir(e);
}

stock Cevapla(playerid)
{
    if(TelDurum[playerid] != 2) return SendClientMessage(playerid, C_GREY, "Gelen arama yok.");
    new e = TelEs[playerid];
    TelDurum[playerid] = 3; TelDurum[e] = 3;
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USECELLPHONE);
    SetPlayerSpecialAction(e, SPECIAL_ACTION_USECELLPHONE);
    SendClientMessage(playerid, C_GREEN, "[TELEFON] Gorusme basladi. Sohbete yaz. Bitirmek: /kapat");
    SendClientMessage(e, C_GREEN, "[TELEFON] Arama acildi. Sohbete yaz. Bitirmek: /kapat");
    if(P[playerid][pMode] == 5) TelCiz(playerid);
    if(P[e][pMode] == 5) TelCiz(e);
    return 1;
}

stock TelDlg(playerid, id, style, const baslik[], const yazi[])
{
    P[playerid][pPickDlg] = true;
    ShowPlayerDialog(playerid, id, style, baslik, yazi, "Tamam", "Geri");
}

stock Cagri(playerid, bool:taksi)
{
    new s[128], n = 0;
    format(s, sizeof s, "[%s] %s (id %d) yardim istiyor. Haritada isaretlendi.", taksi ? ("TAKSI CAGRISI") : ("112"), PN[playerid], playerid);
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(i == playerid || !IsPlayerConnected(i) || !P[i][pLogged]) continue;
        if(taksi ? (Is[i] == IS_TAKSI) : (Polis(i) || strfind(DeptName[P[i][pDept]], "hastane", true) != -1))
        {
            SendClientMessage(i, C_BLUE, s);
            GpsSet(i, x, y, z, 1);
            n++;
        }
    }
    SendClientMessage(playerid, n ? C_GREEN : C_GREY, n ? ("Cagrin iletildi.") : ("Su an musait gorevli yok."));
}

stock TelTikla(playerid, act)
{
    new s[128];
    switch(act)
    {
        case 1: TelDlg(playerid, D_ARA, DIALOG_STYLE_INPUT, "Ara", "Aranacak oyuncu ID:");
        case 2: TelDlg(playerid, D_SMSID, DIALOG_STYLE_INPUT, "Mesaj", "Mesaj gonderilecek oyuncu ID:");
        case 3:
        {
            format(s, sizeof s, "Banka: $%d\nNakit: $%d\n\nHavale icin alici ID yaz:", P[playerid][pBank], GetPlayerMoney(playerid));
            TelDlg(playerid, D_HAVALEID, DIALOG_STYLE_INPUT, "Mobil Banka", s);
        }
        case 4: { TelKapat(playerid); HaritaMenu(playerid); }
        case 5: Cagri(playerid, true);
        case 6: { TelKapat(playerid); CantaAc(playerid); }
        case 7: { TelKapat(playerid); AnimMenu(playerid); }
        case 8: Cagri(playerid, false);
        case 9: { TelTema[playerid] = (TelTema[playerid] + 1) % 3; TelCiz(playerid); }
        case 20: Cevapla(playerid);
        case 21: AramaBitir(playerid);
        case 99: TelKapat(playerid);
    }
}

// ---------------- ANIM / CANTA / HARITA ----------------
stock AnimMenu(playerid)
{
    ShowPlayerDialog(playerid, D_ANIM, DIALOG_STYLE_LIST, "Animasyonlar",
        "Dans 1\nDans 2\nDans 3\nDans 4\nOtur\nUzan\nSigara ic\nEl salla\nTeslim ol\nDuvara yaslan\nDurdur", "Sec", "Kapat");
}

stock CantaAc(playerid)
{
    new s[256], l[48];
    for(new i = 0; i < ES_N; i++) { format(l, sizeof l, "%s  x%d\n", EsAd[i], Esya[playerid][i]); strcat(s, l); }
    ShowPlayerDialog(playerid, D_CANTA, DIALOG_STYLE_LIST, "Canta", s, "Sec", "Kapat");
}

stock HaritaMenu(playerid)
{
    ShowPlayerDialog(playerid, D_HARITA, DIALOG_STYLE_LIST, "Harita - yol tarifi",
        "Balikcilik\nMaden\nCopculuk\nTaksi\nEhliyet Kursu\nGaleri\nKurye", "Git", "Kapat");
}

stock EkDialog(playerid, dialogid, response, listitem, const inputtext[])
{
    new s[160], t = strval(inputtext);
    P[playerid][pPickDlg] = false;
    if(!response)
    {
        if(P[playerid][pMode] == 5) TelCiz(playerid);
        return 1;
    }
    switch(dialogid)
    {
        case D_ANIM:
        {
            if(Yarali[playerid] || Kelepce[playerid] || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 1;
            ClearAnimations(playerid);
            SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
            switch(listitem)
            {
                case 0..3: SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE1 + listitem);
                case 4: Anim(playerid, "BEACH", "ParkSit_M_loop", 1);
                case 5: Anim(playerid, "BEACH", "bather", 1);
                case 6: SetPlayerSpecialAction(playerid, SPECIAL_ACTION_SMOKE_CIGGY);
                case 7: Anim(playerid, "ON_LOOKERS", "wave_loop", 1);
                case 8: SetPlayerSpecialAction(playerid, SPECIAL_ACTION_HANDSUP);
                case 9: Anim(playerid, "SMOKING", "M_smklean_loop", 1);
            }
        }
        case D_CANTA:
        {
            if(listitem < 0 || listitem >= ES_N || Esya[playerid][listitem] < 1) return SendClientMessage(playerid, C_GREY, "Bu esyadan yok.");
            EsSec[playerid] = listitem;
            ShowPlayerDialog(playerid, D_ESYA, DIALOG_STYLE_LIST, EsAd[listitem], "Kullan\nBirine ver (1 adet)", "Sec", "Kapat");
        }
        case D_ESYA:
        {
            new e = EsSec[playerid];
            if(Esya[playerid][e] < 1) return 1;
            if(listitem == 1) return ShowPlayerDialog(playerid, D_VERID, DIALOG_STYLE_INPUT, "Esya ver", "Yanindaki oyuncunun ID'si:", "Ver", "Kapat");
            if(e == 3) return SendClientMessage(playerid, C_GREY, "Cig balik yenmez, balik noktasinda sat: /baliksat");
            if(Yarali[playerid] || Kelepce[playerid]) return 1;
            Esya[playerid][e]--;
            if(e == 0) { Aclik[playerid] = min(Aclik[playerid] + 40, 100); Anim(playerid, "FOOD", "EAT_Burger", 0); }
            if(e == 1) { Susuz[playerid] = min(Susuz[playerid] + 45, 100); Anim(playerid, "BAR", "dnk_stndM_loop", 0); }
            if(e == 2) { SetPlayerHealth(playerid, 100.0); Anim(playerid, "BOMBER", "BOM_Plant", 0); }
            EkKaydet(playerid);
        }
        case D_VERID:
        {
            new e = EsSec[playerid];
            if(t == playerid || !ValidTarget(t) || !Yakin(playerid, t, 3.0) || Esya[playerid][e] < 1) return SendClientMessage(playerid, C_RED, "Oyuncu yaninda degil.");
            Esya[playerid][e]--; Esya[t][e]++;
            format(s, sizeof s, "%s sana 1 %s verdi.", PN[playerid], EsAd[e]);
            SendClientMessage(t, C_GREEN, s);
            SendClientMessage(playerid, C_GREEN, "Esya verildi.");
            EkKaydet(playerid); EkKaydet(t);
        }
        case D_BAKKAL:
        {
            if(listitem < 0 || listitem > 2 || P[playerid][pInMek] == -1) return 1;
            if(GetPlayerMoney(playerid) < EsFiyat[listitem]) return SendClientMessage(playerid, C_RED, "Paran yetmiyor.");
            GivePlayerMoney(playerid, -EsFiyat[listitem]);
            Esya[playerid][listitem]++;
            SendClientMessage(playerid, C_GREEN, "Cantana eklendi. Kullanmak: /canta");
            EkKaydet(playerid);
        }
        case D_HARITA:
        {
            if(listitem >= 0 && listitem < 5) GpsSet(playerid, IsYer[listitem][0], IsYer[listitem][1], IsYer[listitem][2], 1);
            else if(listitem == 5) GpsSet(playerid, GAL_X, GAL_Y, GAL_Z, 1);
            else if(listitem == 6) GpsSet(playerid, KR_X, KR_Y, KR_Z, 1);
        }
        case D_ARA:
        {
            if(!inputtext[0] || t == playerid || !ValidTarget(t) || TelDurum[t] || TelDurum[playerid]) SendClientMessage(playerid, C_RED, "Aranamiyor (kapali veya mesgul).");
            else
            {
                TelDurum[playerid] = 1; TelDurum[t] = 2; TelEs[playerid] = t; TelEs[t] = playerid; TelSure[playerid] = 25;
                format(s, sizeof s, "[TELEFON] %s seni ariyor! /ac veya /kapat (ya da /telefon)", PN[playerid]);
                SendClientMessage(t, C_GREEN, s);
                PlayerPlaySound(t, 1138, 0.0, 0.0, 0.0);
                if(P[t][pMode] == 5) TelCiz(t);
            }
            if(P[playerid][pMode] == 5) TelCiz(playerid);
        }
        case D_SMSID:
        {
            if(!inputtext[0] || !ValidTarget(t)) { SendClientMessage(playerid, C_RED, "Oyuncu bulunamadi."); if(P[playerid][pMode] == 5) TelCiz(playerid); return 1; }
            TelHedef[playerid] = t;
            TelDlg(playerid, D_SMSYAZ, DIALOG_STYLE_INPUT, "Mesaj", "Mesajini yaz:");
        }
        case D_SMSYAZ:
        {
            t = TelHedef[playerid];
            if(inputtext[0] && ValidTarget(t) && !P[playerid][pMuted])
            {
                format(s, sizeof s, "[SMS] %s(%d): %.90s", PN[playerid], playerid, inputtext);
                SendClientMessage(t, 0xFFFF66FF, s);
                PlayerPlaySound(t, 1052, 0.0, 0.0, 0.0);
                SendClientMessage(playerid, C_GREEN, "Mesaj gonderildi.");
            }
            if(P[playerid][pMode] == 5) TelCiz(playerid);
        }
        case D_HAVALEID:
        {
            if(!inputtext[0] || t == playerid || !ValidTarget(t)) { SendClientMessage(playerid, C_RED, "Alici bulunamadi."); if(P[playerid][pMode] == 5) TelCiz(playerid); return 1; }
            TelHedef[playerid] = t;
            TelDlg(playerid, D_HAVALE, DIALOG_STYLE_INPUT, "Havale", "Gonderilecek miktar:");
        }
        case D_HAVALE:
        {
            new m = t;
            t = TelHedef[playerid];
            if(m > 0 && m <= P[playerid][pBank] && ValidTarget(t))
            {
                P[playerid][pBank] -= m; P[t][pBank] += m;
                SavePlayer(playerid); SavePlayer(t);
                format(s, sizeof s, "[BANKA] %s hesabina $%d gonderdi.", PN[playerid], m);
                SendClientMessage(t, C_GREEN, s);
                SendClientMessage(playerid, C_GREEN, "Havale gonderildi.");
            }
            else SendClientMessage(playerid, C_RED, "Gecersiz miktar.");
            if(P[playerid][pMode] == 5) TelCiz(playerid);
        }
    }
    return 1;
}

// ---------------- YARALI / SAYAC ----------------
stock Olum(playerid)
{
    IsBitir(playerid, "Yaralandin");
    AramaBitir(playerid);
    TelKapat(playerid);
    Kemer[playerid] = 0; Soygun[playerid] = 0;
    if(P[playerid][pJail] > 0 || Yarali[playerid]) { Yarali[playerid] = 0; return; }   // yaraliyken olen hastaneye gider
    GetPlayerPos(playerid, YarX[playerid], YarY[playerid], YarZ[playerid]);
    YarInt[playerid] = GetPlayerInterior(playerid);
    YarVW[playerid] = GetPlayerVirtualWorld(playerid);
    YarMek[playerid] = P[playerid][pInMek];
    Yarali[playerid] = 120;
}

stock EkDogus(playerid)
{
    if(!Yarali[playerid]) return;
    SetPlayerInterior(playerid, YarInt[playerid]);
    SetPlayerVirtualWorld(playerid, YarVW[playerid]);
    P[playerid][pInMek] = YarMek[playerid];
    SetPlayerPos(playerid, YarX[playerid], YarY[playerid], YarZ[playerid]);
    SetPlayerHealth(playerid, 25.0);
    Anim(playerid, "CRACK", "crckdeth2", 1);
    SendClientMessage(playerid, C_RED, "Yaralandin! Doktor bekle (/kaldir ile kaldirir). Vazgecmek: /hastane. 112 cagrisi: /yardim112");
}

stock Hastaneye(playerid)
{
    Yarali[playerid] = 0;
    ClearAnimations(playerid);
    P[playerid][pInMek] = -1; P[playerid][pInProp] = -1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, 1180.0, -1323.0, 13.6);
    SetPlayerHealth(playerid, 100.0);
    GivePlayerMoney(playerid, -min(GetPlayerMoney(playerid), 500));
    SendClientMessage(playerid, C_BLUE, "Hastanede tedavi edildin.");
}

stock EkTik(i)   // saniyede bir
{
    new s[96];
    if(Yarali[i] && GetPlayerState(i) == PLAYER_STATE_ONFOOT)
    {
        if(--Yarali[i] <= 0) { Hastaneye(i); return; }
        if(Yarali[i] % 3 == 0) Anim(i, "CRACK", "crckdeth2", 1);
        format(s, sizeof s, "~r~YARALI ~w~%d", Yarali[i]);
        GameTextForPlayer(i, s, 1100, 3);
    }
    if(TelDurum[i] == 1 && --TelSure[i] <= 0) AramaBitir(i);
    if(Kelepce[i] && GetPlayerState(i) == PLAYER_STATE_ONFOOT) SetPlayerSpecialAction(i, SPECIAL_ACTION_CUFFED);
    if(!IsPlayerInAnyVehicle(i)) Kemer[i] = 0;
    if(Is[i] && P[i][pJail] > 0) IsBitir(i, "Hapse girdin");
    if(Is[i] == IS_BALIK)
    {
        if(IsAsama[i] == 2 && --IsSayac[i] <= 0)
        {
            IsAsama[i] = 3; IsSayac[i] = 4;
            GameTextForPlayer(i, "~g~BALIK VURDU! ALT", 3500, 4);
            PlayerPlaySound(i, 1138, 0.0, 0.0, 0.0);
        }
        else if(IsAsama[i] == 3 && --IsSayac[i] <= 0)
        {
            IsAsama[i] = 1;
            ClearAnimations(i);
            RemovePlayerAttachedObject(i, 1);
            GameTextForPlayer(i, "~r~Balik kacti", 2000, 4);
        }
        if(!IsPlayerInRangeOfPoint(i, 60.0, IsYer[0][0], IsYer[0][1], IsYer[0][2])) IsBitir(i, "Iskeleden ayrildin");
    }
    if(IsVeh[i])
    {
        new Float:can, Float:x, Float:y, Float:z;
        GetVehicleHealth(IsVeh[i], can);
        if(Is[i] == IS_SINAV)
        {
            if(BzHiz(IsVeh[i]) > 80 || can < 950.0) IsBitir(i, "SINAVDAN KALDIN (hiz veya hasar)");
        }
        else if(can < 300.0) IsBitir(i, "Is araci hasar gordu");
        else if(Is[i] == IS_TAKSI && GetPlayerVehicleID(i) == IsVeh[i])
        {
            new n = IsHedefNo[i];
            GetVehiclePos(IsVeh[i], x, y, z);
            if(IsAsama[i] == 2)
            {
                IsSayac[i]++;
                format(s, sizeof s, "~y~TAKSIMETRE ~w~$%d", 200 + IsSayac[i] * 25);
                GameTextForPlayer(i, s, 1100, 3);
            }
            if(IsPlayerInRangeOfPoint(i, 8.0, KrPos[n][0], KrPos[n][1], KrPos[n][2]) && BzHiz(IsVeh[i]) < 5)
            {
                if(IsAsama[i] == 1)
                {
                    DestroyActor(IsActor[i]); IsActor[i] = -1;
                    IsAsama[i] = 2; IsSayac[i] = 0;
                    IsHedefNo[i] = (n + 1 + random(sizeof KrPos - 1)) % sizeof KrPos;
                    n = IsHedefNo[i];
                    Hedef(i, KrPos[n][0], KrPos[n][1], KrPos[n][2], 6.0);
                    format(s, sizeof s, "[TAKSI] Musteri bindi: \"Beni %s'e gotur.\"", KrAd[n]);
                    SendClientMessage(i, C_GREEN, s);
                }
                else if(IsAsama[i] == 2)
                {
                    IsAsama[i] = 3;
                    IsActor[i] = CreateActor(23, x + 2.5, y, z + 0.3, 90.0);
                    ApplyActorAnimation(IsActor[i], "ON_LOOKERS", "wave_loop", 4.1, 1, 0, 0, 0, 0);
                    DisablePlayerRaceCheckpoint(i);
                    GpsStop(i);
                    Odeme(i, 1500 + min(IsSayac[i], 180) * 25, "Musteri indi.");
                    IsSayac[i] = 5;
                }
            }
            if(IsAsama[i] == 3 && --IsSayac[i] <= 0)
            {
                DestroyActor(IsActor[i]); IsActor[i] = -1;
                TaksiMusteri(i);
            }
        }
    }
    if(Soygun[i])
    {
        if(P[i][pInMek] != SoygunMek[i] || P[i][pJail] > 0 || Kelepce[i] || Yarali[i]) { Soygun[i] = 0; ClearAnimations(i); SendClientMessage(i, C_RED, "Soygun iptal."); }
        else if(--Soygun[i] <= 0)
        {
            new para = 5000 + random(10000);
            GivePlayerMoney(i, para); SavePlayer(i);
            ClearAnimations(i);
            format(s, sizeof s, "[SOYGUN] Kasadan $%d aldin, kac!", para);
            SendClientMessage(i, C_GREEN, s);
        }
        else { format(s, sizeof s, "~r~SOYGUN ~w~%d", Soygun[i]); GameTextForPlayer(i, s, 1100, 3); }
    }
    if(++AcSayac[i] >= 30 && !Yarali[i])
    {
        AcSayac[i] = 0;
        if(Aclik[i] > 0) Aclik[i]--;
        if(Susuz[i] > 0) Susuz[i]--;
        if(Aclik[i] == 20 || Susuz[i] == 20) SendClientMessage(i, C_RED, "Acsin / susadin. Marketten /bakkal, sonra /canta.");
        if(!Aclik[i] || !Susuz[i])
        {
            new Float:hp;
            GetPlayerHealth(i, hp);
            if(hp > 10.0) SetPlayerHealth(i, hp - 5.0);
        }
    }
}

stock EkCik(playerid)
{
    IsBitir(playerid, "Oyundan ciktin");
    AramaBitir(playerid);
    EkKaydet(playerid);
}

// ---------------- KOMUTLAR ----------------
stock EkKomut(playerid, const cmd[], const prm[])
{
    new s[160], a[32], b[32];
    GetField(prm, 0, a);
    GetField(prm, 1, b);
    new t = a[0] ? strval(a) : -1;
    if(P[playerid][pJail] > 0 && P[playerid][pLevel] < 5) return 0;
    if(!strcmp(cmd, "/paragonder", true))
    {
        new m = strval(b);
        if(!a[0] || !b[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /paragonder [id] [miktar]");
        if(!ValidTarget(t) || t == playerid) return SendClientMessage(playerid, C_RED, "Gecersiz oyuncu.");
        if(!Yakin(playerid, t, 5.0)) return SendClientMessage(playerid, C_RED, "Oyuncuya yeterince yakin degilsin.");
        if(m <= 0) return SendClientMessage(playerid, C_RED, "Miktar 0'dan buyuk olmali.");
        if(m > GetPlayerMoney(playerid)) return SendClientMessage(playerid, C_RED, "Cuzdaninda bu kadar para yok.");
        GivePlayerMoney(playerid, -m);
        GivePlayerMoney(t, m);
        format(s, sizeof s, "%s kisisine $%d gonderdin.", PN[t], m);
        SendClientMessage(playerid, C_GREEN, s);
        format(s, sizeof s, "%s sana $%d gonderdi.", PN[playerid], m);
        SendClientMessage(t, C_GREEN, s);
        ParaLog(PN[playerid], PN[t], m);
        SavePlayer(playerid);
        SavePlayer(t);
        return 1;
    }
    if(!strcmp(cmd, "/gunluk", true))
    {
        new gun = (gettime() + 10800) / 86400, k, odul;     // Turkiye saati (UTC+3)
        if(Gunluk[playerid] == gun) return SendClientMessage(playerid, C_RED, "Bugunku odulunu zaten aldin. Yarin tekrar gel.");
        if(Gunluk[playerid] == gun - 1) GunSeri[playerid]++;
        else GunSeri[playerid] = 1;
        Gunluk[playerid] = gun;
        k = (GunSeri[playerid] > 7) ? 7 : GunSeri[playerid];
        odul = 1000 + (k - 1) * 500;
        GivePlayerMoney(playerid, odul);
        format(s, sizeof s, "[GUNLUK] +$%d kazandin! Ust uste %d. gun (en yuksek odul 7. gunde: $4000).", odul, GunSeri[playerid]);
        SendClientMessage(playerid, C_GREEN, s);
        SavePlayer(playerid);
        return 1;
    }
    if(!strcmp(cmd, "/takas", true))
    {
        new tc[32], td[32], nm[24], nm2[24];
        GetField(prm, 2, tc);
        GetField(prm, 3, td);
        if(!a[0] || !b[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /takas [id] [arac no] [fiyat] [onun arac no (istege bagli)]");
        if(!ValidTarget(t) || t == playerid) return SendClientMessage(playerid, C_RED, "Gecersiz oyuncu.");
        if(!Yakin(playerid, t, 6.0)) return SendClientMessage(playerid, C_RED, "Oyuncuya yeterince yakin degilsin.");
        new mi = OvNth(playerid, strval(b)), ki = -1, fy = tc[0] ? strval(tc) : 0;
        if(mi == -1) return SendClientMessage(playerid, C_RED, "Arac numarasi gecersiz. Numaralar icin: /araclarim");
        if(fy < 0) return SendClientMessage(playerid, C_RED, "Fiyat 0 veya daha buyuk olmali.");
        if(td[0])
        {
            ki = OvNth(t, strval(td));
            if(ki == -1) return SendClientMessage(playerid, C_RED, "Karsi tarafin arac numarasi gecersiz (onun /araclarim listesine gore).");
        }
        if(TkTeklif[t] != -1 && gettime() <= TkSure[t]) return SendClientMessage(playerid, C_RED, "Bu oyuncunun bekleyen bir takas teklifi var.");
        TkTeklif[t] = playerid; TkAraci[t] = mi; TkKarsi[t] = ki; TkFiyat[t] = fy; TkSure[t] = gettime() + 60;
        OvName(OvModel[mi], nm);
        if(ki != -1)
        {
            OvName(OvModel[ki], nm2);
            format(s, sizeof s, "[TAKAS] %s: kendi %s aracini senin %s aracinla degisiyor (+$%d senden).", PN[playerid], nm, nm2, fy);
        }
        else format(s, sizeof s, "[TAKAS] %s: %s aracini $%d karsiliginda sana satmak istiyor.", PN[playerid], nm, fy);
        SendClientMessage(t, C_BLUE, s);
        SendClientMessage(t, C_WHITE, "Kabul: /takaskabul | Reddet: /takasred (60 sn gecerli)");
        format(s, sizeof s, "Takas teklifi %s kisisine gonderildi. Onay bekleniyor.", PN[t]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/takasred", true))
    {
        new p = TkTeklif[playerid];
        if(p == -1) return SendClientMessage(playerid, C_GREY, "Bekleyen takas teklifin yok.");
        if(ValidTarget(p)) SendClientMessage(p, C_RED, "Takas teklifin reddedildi.");
        TakasTemizle(playerid);
        return SendClientMessage(playerid, C_GREY, "Takas teklifi reddedildi.");
    }
    if(!strcmp(cmd, "/takaskabul", true))
    {
        new p = TkTeklif[playerid];
        if(p == -1 || gettime() > TkSure[playerid] || !ValidTarget(p))
        {
            TakasTemizle(playerid);
            return SendClientMessage(playerid, C_GREY, "Bekleyen takas teklifin yok veya suresi doldu.");
        }
        new mi = TkAraci[playerid], ki = TkKarsi[playerid], fy = TkFiyat[playerid];
        if(!OvMine(p, mi) || (ki != -1 && !OvMine(playerid, ki)))
        {
            TakasTemizle(playerid);
            return SendClientMessage(playerid, C_RED, "Takas gecersiz oldu (arac artik sahibinde degil).");
        }
        if(!Yakin(playerid, p, 8.0)) return SendClientMessage(playerid, C_RED, "Teklif edenden cok uzaklastin.");
        if(GetPlayerMoney(playerid) < fy) return SendClientMessage(playerid, C_RED, "Cuzdaninda yeterli para yok.");
        if(ki == -1 && OvCount(playerid) >= OWN_LIMIT) return SendClientMessage(playerid, C_RED, "Arac limitin dolu. Once /aracsat ile bir arac sat.");
        if(OvOccupied(mi, -1) || (ki != -1 && OvOccupied(ki, -1))) return SendClientMessage(playerid, C_RED, "Araclarin icinde biri var, takas yapilamaz.");
        if(OvVeh[mi]) VehDestroy(OvVeh[mi]);
        if(ki != -1 && OvVeh[ki]) VehDestroy(OvVeh[ki]);
        strmid(OvOwner[mi], PN[playerid], 0, strlen(PN[playerid]), MAX_PLAYER_NAME);
        if(ki != -1) strmid(OvOwner[ki], PN[p], 0, strlen(PN[p]), MAX_PLAYER_NAME);
        GivePlayerMoney(playerid, -fy);
        GivePlayerMoney(p, fy);
        OvLogin(playerid);
        OvLogin(p);
        SaveVehs();
        SavePlayer(playerid);
        SavePlayer(p);
        ParaLog(PN[playerid], PN[p], fy);
        TakasTemizle(playerid);
        SendClientMessage(playerid, C_GREEN, "Takas tamamlandi. Yeni aracin icin /araclarim ve /aracgetir kullan.");
        SendClientMessage(p, C_GREEN, "Takas tamamlandi. Araclarin icin /araclarim ve /aracgetir kullan.");
        return 1;
    }
    if(!strcmp(cmd, "/hastane", true))
    {
        if(!Yarali[playerid]) return SendClientMessage(playerid, C_GREY, "Yarali degilsin.");
        Hastaneye(playerid); return 1;
    }
    if(!strcmp(cmd, "/yardim112", true)) { Cagri(playerid, false); return 1; }
    if(!strcmp(cmd, "/ac", true)) { Cevapla(playerid); return 1; }
    if(!strcmp(cmd, "/kapat", true)) { AramaBitir(playerid); return 1; }
    if(Yarali[playerid] || Kelepce[playerid])
    {
        if(!strcmp(cmd, "/rapor", true) || P[playerid][pLevel] >= 5) return 0;
        return SendClientMessage(playerid, C_RED, "Su an komut kullanamazsin (yarali veya kelepceli).");
    }
    if(!strcmp(cmd, "/telefon", true)) return TelAc(playerid);
    if(!strcmp(cmd, "/anim", true)) { AnimMenu(playerid); return 1; }
    if(!strcmp(cmd, "/canta", true)) { CantaAc(playerid); return 1; }
    if(!strcmp(cmd, "/meslekler", true)) { HaritaMenu(playerid); return 1; }
    if(!strcmp(cmd, "/isbasi", true)) return IsBasi(playerid);
    if(!strcmp(cmd, "/isbitir", true)) { if(!IsBitir(playerid, "Biraktin")) SendClientMessage(playerid, C_GREY, "Aktif isin yok."); return 1; }
    if(!strcmp(cmd, "/ehliyet", true)) return SinavBasla(playerid);
    if(!strcmp(cmd, "/baliksat", true))
    {
        if(!IsPlayerInRangeOfPoint(playerid, 25.0, IsYer[0][0], IsYer[0][1], IsYer[0][2]) || !Esya[playerid][3])
            return SendClientMessage(playerid, C_RED, "Balik noktasinda olmali ve baligin olmali.");
        Odeme(playerid, Esya[playerid][3] * 450, "Balik satildi.");
        Esya[playerid][3] = 0; EkKaydet(playerid); return 1;
    }
    if(!strcmp(cmd, "/kemer", true))
    {
        if(!IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        Kemer[playerid] = !Kemer[playerid];
        return SendClientMessage(playerid, C_GREEN, Kemer[playerid] ? ("Emniyet kemeri TAKILDI.") : ("Emniyet kemeri cikarildi."));
    }
    if(!strcmp(cmd, "/bakkal", true))
    {
        new m = P[playerid][pInMek];
        if(m == -1 || MkType[m] != MK_MARKET) return SendClientMessage(playerid, C_RED, "Bir marketin icinde olmalisin.");
        ShowPlayerDialog(playerid, D_BAKKAL, DIALOG_STYLE_LIST, "Bakkal", "Burger - $150\nSu - $80\nIlk Yardim Kiti - $900", "Al", "Kapat");
        return 1;
    }
    if(!strcmp(cmd, "/soygun", true))
    {
        new m = P[playerid][pInMek];
        if(m == -1 || MkType[m] != MK_MARKET) return SendClientMessage(playerid, C_RED, "Bir marketin icinde olmalisin.");
        new wep = GetPlayerWeapon(playerid);
        if(wep < 22 || wep > 34) return SendClientMessage(playerid, C_RED, "Elinde atesli silah olmali.");
        if(Polis(playerid)) return SendClientMessage(playerid, C_RED, "Polis soygun yapamaz.");
        if(Soygun[playerid] || (SoygunSon[playerid] && gettime() - SoygunSon[playerid] < 600)) return SendClientMessage(playerid, C_RED, "10 dakikada bir soygun yapabilirsin.");
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i) && Soygun[i] && SoygunMek[i] == m) return SendClientMessage(playerid, C_RED, "Bu market zaten soyuluyor.");
        Soygun[playerid] = 30; SoygunMek[playerid] = m; SoygunSon[playerid] = gettime(); Aranan[playerid] = 1;
        EkKaydet(playerid);
        Anim(playerid, "SHOP", "SHP_Rob_React", 0);
        format(s, sizeof s, "[ALARM] %s (id %d) market soyuyor!", PN[playerid], playerid);
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i) && Polis(i)) { SendClientMessage(i, C_RED, s); GpsSet(i, MkX[m], MkY[m], MkZ[m], 1); }
        return SendClientMessage(playerid, C_RED, "Soygun basladi! 30 saniye marketten cikma.");
    }
    if(!strcmp(cmd, "/arananlar", true))
    {
        if(!Polis(playerid)) return SendClientMessage(playerid, C_RED, "Polis degilsin.");
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i) && Aranan[i]) { format(s, sizeof s, "Aranan: %s (id %d)", PN[i], i); SendClientMessage(playerid, C_RED, s); }
        return SendClientMessage(playerid, C_GREY, "Liste sonu.");
    }
    if(!strcmp(cmd, "/isyeri", true))
    {
        if(!Need(playerid, 13)) return 1;
        new n = strval(a) - 1;
        if(n < 0 || n > 4 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return SendClientMessage(playerid, C_GREY, "Acik havada /isyeri [1 balik, 2 maden, 3 cop, 4 taksi, 5 ehliyet]");
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) IsBitir(i, "Is yeri tasindi");
        GetPlayerPos(playerid, IsYer[n][0], IsYer[n][1], IsYer[n][2]);
        new File:h = fopen("isyeri.cfg", io_write);
        if(h)
        {
            for(new i = 0; i < 5; i++) { format(s, sizeof s, "%f %f %f\r\n", IsYer[i][0], IsYer[i][1], IsYer[i][2]); fwrite(h, s); }
            fclose(h);
        }
        IsYenile(n);
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i) && P[i][pLogged]) EkIkon(i);
        return SendClientMessage(playerid, C_GREEN, "Is yeri tasindi.");
    }
    // hedefli komutlar: /kaldir /kelepce /kelepcecoz /ustara /ceza /aranan /tutukla
    new k = 0;
    if(!strcmp(cmd, "/kaldir", true)) k = 1;
    else if(!strcmp(cmd, "/kelepce", true)) k = 2;
    else if(!strcmp(cmd, "/kelepcecoz", true)) k = 3;
    else if(!strcmp(cmd, "/ustara", true)) k = 4;
    else if(!strcmp(cmd, "/ceza", true)) k = 5;
    else if(!strcmp(cmd, "/aranan", true)) k = 6;
    else if(!strcmp(cmd, "/tutukla", true)) k = 7;
    if(!k) return 0;
    if(k == 1)
    {
        if(strfind(DeptName[P[playerid][pDept]], "hastane", true) == -1) return SendClientMessage(playerid, C_RED, "Doktor degilsin.");
    }
    else if(!Polis(playerid)) return SendClientMessage(playerid, C_RED, "Polis degilsin.");
    if(t == playerid || !ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: komut [oyuncu id]  (/ceza [id] [miktar], /tutukla [id] [dakika])");
    if(k != 6 && !Yakin(playerid, t, 4.0)) return SendClientMessage(playerid, C_RED, "Oyuncu yaninda degil.");
    switch(k)
    {
        case 1:
        {
            if(!Yarali[t]) return SendClientMessage(playerid, C_GREY, "Oyuncu yarali degil.");
            Yarali[t] = 0;
            ClearAnimations(t);
            Anim(t, "PED", "getup_front", 0);
            Anim(playerid, "MEDIC", "CPR", 0);
            SetPlayerHealth(t, 80.0);
            Odeme(playerid, 1000, "Yarali kaldirildi.");
        }
        case 2:
        {
            RemovePlayerFromVehicle(t);
            AramaBitir(t); TelKapat(t); IsBitir(t, "Kelepcelendin");
            Kelepce[t] = 1;
            SetPlayerSpecialAction(t, SPECIAL_ACTION_CUFFED);
            SendClientMessage(t, C_RED, "Kelepcelendin.");
        }
        case 3: { Kelepce[t] = 0; SetPlayerSpecialAction(t, SPECIAL_ACTION_NONE); SendClientMessage(t, C_GREEN, "Kelepcen cozuldu."); }
        case 4:
        {
            new w, am;
            for(new i = 0; i < 13; i++)
            {
                GetPlayerWeaponData(t, i, w, am);
                if(w) { new wn[32]; GetWeaponName(w, wn, sizeof wn); format(s, sizeof s, "Silah: %s (%d)", wn, am); SendClientMessage(playerid, C_BLUE, s); }
            }
            format(s, sizeof s, "Nakit $%d | Ehliyet: %s | Aranma: %s", GetPlayerMoney(t), Ehliyet[t] ? ("var") : ("YOK"), Aranan[t] ? ("EVET") : ("hayir"));
            SendClientMessage(playerid, C_BLUE, s);
        }
        case 5:
        {
            new m = strval(b);
            if(m < 1 || m > 50000) return SendClientMessage(playerid, C_GREY, "/ceza [id] [1-50000]");
            m = min(m, GetPlayerMoney(t));
            GivePlayerMoney(t, -m); SavePlayer(t);
            format(s, sizeof s, "%s sana $%d ceza kesti.", PN[playerid], m);
            SendClientMessage(t, C_RED, s);
        }
        case 6: { Aranan[t] = 1; EkKaydet(t); SendClientMessage(t, C_RED, "Aranan listesine eklendin."); }
        case 7:
        {
            new m = strval(b);
            if(!Aranan[t] || !Kelepce[t] || m < 1 || m > 30) return SendClientMessage(playerid, C_RED, "Oyuncu aranan ve kelepceli olmali. /tutukla [id] [1-30]");
            Kelepce[t] = 0; Aranan[t] = 0; Yarali[t] = 0; Soygun[t] = 0;
            SetPlayerSpecialAction(t, SPECIAL_ACTION_NONE);
            P[t][pJail] = m * 60;
            PutInJail(t);
            EkKaydet(t);
            SendClientMessage(t, C_RED, "Tutuklandin.");
        }
    }
    SendClientMessage(playerid, C_GREEN, "Islem yapildi.");
    return 1;
}


// =====================================================
//  GIRIS
// =====================================================
stock EnterGame(playerid)
{
    P[playerid][pLogged] = true;
    if(!strcmp(PN[playerid], OWNER_NAME, true)) P[playerid][pLevel] = 15;
    if(!DeptUsed[P[playerid][pDept]]) P[playerid][pDept] = 0;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, P[playerid][pCash]);
    SetSpawnInfo(playerid, 0, P[playerid][pSkin], 1481.0, -1750.0, 15.4, 0.0, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    ShowAllIcons(playerid);
    OvLogin(playerid);
    EkYukle(playerid);
    EkIkon(playerid);
    new s[128];
    format(s, sizeof s, "{FF0000}[DUKTUR RP] {FFFFFF}Hos geldin %s! Komutlar: /yardim (v23)", PN[playerid]);
    SendClientMessage(playerid, C_WHITE, s);
    if(P[playerid][pLevel] >= 5)
    {
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s (Level %d) yetkisi verildi. Panel: /panel", LvlTitle[P[playerid][pLevel]], P[playerid][pLevel]);
        SendClientMessage(playerid, C_WHITE, s);
    }
}

// =====================================================
//  EK SISTEMLER 2
//  kod, kiralik arac, fatura, radar, borsa, kacak madde, mekan sahipligi,
//  admin araclari (banlist / gecmis / kopya hesap), kimlik
// =====================================================
forward KiraTick();
forward RadarTick();
forward HisseTick();
forward FaturaTick();
forward KacakTick();
forward KickGec(playerid);

new Float:KcTop[3] = {2494.0, -1670.0, 13.4};     // ham madde toplama (Grove Street yani)
new Float:KcSat[3] = {2065.0, -1703.0, 13.55};    // kara borsa satis (Idlewood)
new const KirModel[3] = {462, 405, 402};
new const KirFiyat[3] = {150, 400, 900};
new const KirSeviye[3] = {1, 2, 4};
new const KirAd[3][12] = {"Faggio", "Sentinel", "Buffalo"};
new const HsAd[4][20] = {"Duktur Petrol", "LS Banka", "Grotti Motors", "Vinewood Medya"};

// ---------- dosya yardimcilari ----------
stock SatirSil(const dosya[], idx, const deger[])
{
    new File:a = fopen(dosya, io_read), File:b = fopen("tmp_sil.txt", io_write), ln[160], v[32], n = 0;
    if(!a || !b)
    {
        if(a) fclose(a);
        if(b) fclose(b);
        return 0;
    }
    while(fread(a, ln))
    {
        if(ln[0] <= ' ') continue;
        GetPiece(ln, idx, v);
        if(v[0] && !strcmp(v, deger, true)) { n++; continue; }
        fwrite(b, ln);
    }
    fclose(a);
    fclose(b);
    a = fopen("tmp_sil.txt", io_read);
    b = fopen(dosya, io_write);
    if(a && b) while(fread(a, ln)) fwrite(b, ln);
    if(a) fclose(a);
    if(b) fclose(b);
    return n;
}

// dosyada filtreye uyan son 8 satiri verir (filtre bos ise hepsi)
stock SonSatirlar(const dosya[], const filtre[], out[][96])
{
    new File:h = fopen(dosya, io_read), ln[160], n = 0;
    if(!h) return 0;
    while(fread(h, ln))
    {
        if(ln[0] <= ' ') continue;
        if(filtre[0] && strfind(ln, filtre, true) == -1) continue;
        strmid(out[n % 8], ln, 0, 95, 96);
        new k = strlen(out[n % 8]);
        while(k > 0 && out[n % 8][k - 1] <= ' ') out[n % 8][--k] = 0;
        n++;
    }
    fclose(h);
    return n;
}

// ---------- promosyon kodu ----------
stock KodMiktar(const kod[])
{
    new File:h = fopen("kodlar.cfg", io_read), ln[64], k[24], v[16];
    if(!h) return -1;
    while(fread(h, ln))
    {
        GetPiece(ln, 0, k);
        GetPiece(ln, 1, v);
        if(k[0] && !strcmp(k, kod, true)) { fclose(h); return strval(v); }
    }
    fclose(h);
    return -1;
}

stock KodKullandi(const kod[], const isim[])
{
    new File:h = fopen("kodkullan.txt", io_read), ln[64], k[24], n[24];
    if(!h) return 0;
    while(fread(h, ln))
    {
        GetPiece(ln, 0, k);
        GetPiece(ln, 1, n);
        if(!strcmp(k, kod, true) && !strcmp(n, isim, true)) { fclose(h); return 1; }
    }
    fclose(h);
    return 0;
}

// ---------- kiralik arac ----------
stock KirKur()
{
    if(KirPick != -1) DestroyPickup(KirPick);
    Delete3DTextLabel(KirLab);
    KirPick = CreatePickup(1239, 1, KirX, KirY, KirZ, 0);
    KirLab = Create3DTextLabel("{33CC33}ARAC KIRALAMA\n{FFFFFF}/kirala", C_WHITE, KirX, KirY, KirZ + 0.8, 20.0, 0, 0);
}

stock KirKaydet()
{
    new File:h = fopen("kiralik.cfg", io_write), s[64];
    if(!h) return;
    format(s, sizeof s, "%.2f %.2f %.2f", KirX, KirY, KirZ);
    fwrite(h, s);
    fclose(h);
}

stock KirYukle()
{
    new File:h = fopen("kiralik.cfg", io_read), ln[64], v[16];
    if(h)
    {
        fread(h, ln);
        fclose(h);
        GetField(ln, 0, v); if(v[0]) KirX = floatstr(v);
        GetField(ln, 1, v); if(v[0]) KirY = floatstr(v);
        GetField(ln, 2, v); if(v[0]) KirZ = floatstr(v);
    }
    KirKur();
}

stock KiraBitir(playerid, const neden[])
{
    new v = KirVeh[playerid];
    if(!v) return 0;
    KirVeh[playerid] = 0;
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i) && IsPlayerInVehicle(i, v)) RemovePlayerFromVehicle(i);
    VehDestroy(v);
    if(neden[0] && IsPlayerConnected(playerid)) SendClientMessage(playerid, C_GREY, neden);
    return 1;
}

public KiraTick()
{
    new now = gettime();
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!IsPlayerConnected(p) || !KirVeh[p]) continue;
        if(!GetVehicleModel(KirVeh[p])) { KirVeh[p] = 0; continue; }
        if(now >= KirBit[p]) { KiraBitir(p, "[KIRALIK] Kira suren doldu, arac teslim alindi."); continue; }
        if(!KirUyar[p] && KirBit[p] - now <= 60)
        {
            KirUyar[p] = 1;
            SendClientMessage(p, C_RED, "[KIRALIK] Kira suresinin bitmesine 1 dakika kaldi!");
        }
    }
    return 1;
}

// ---------- fatura ----------
stock FaturaKaydet()
{
    new File:h = fopen("fatura.dat", io_write), s[32];
    if(!h) return;
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(PrBorc[i] <= 0) continue;
        format(s, sizeof s, "%d|%d\r\n", i, PrBorc[i]);
        fwrite(h, s);
    }
    fclose(h);
}

stock FaturaYukle()
{
    new File:h = fopen("fatura.dat", io_read), ln[32], v[16];
    if(!h) return;
    while(fread(h, ln))
    {
        GetPiece(ln, 0, v);
        new id = strval(v);
        if(!v[0] || id < 0 || id >= MAX_PROPS) continue;
        GetPiece(ln, 1, v);
        PrBorc[id] = strval(v);
    }
    fclose(h);
}

public FaturaTick()
{
    new s[128];
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(!PrUsed[i] || !PrOwner[i][0]) { PrBorc[i] = 0; continue; }
        new ucret = PtFatura[PrType[i]];
        PrBorc[i] += ucret;
        if(PrBorc[i] > ucret * 10) PrBorc[i] = ucret * 10;
        for(new p = 0; p < MAX_PLAYERS; p++)
        {
            if(!IsPlayerConnected(p) || !P[p][pLogged] || strcmp(PrOwner[i], PN[p], true)) continue;
            if(PrBorc[i] >= ucret * 3) format(s, sizeof s, "[FATURA] Mulk #%d borcu $%d. EV KILITLENDI! Ode: /faturaode %d", i, PrBorc[i], i);
            else format(s, sizeof s, "[FATURA] Mulk #%d icin yeni fatura geldi. Borc: $%d (/fatura)", i, PrBorc[i]);
            SendClientMessage(p, C_RED, s);
        }
    }
    FaturaKaydet();
    return 1;
}

// ---------- radar ----------
public RadarTick()
{
    new now = gettime(), s[128];
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!RadarAcik[p] || !IsPlayerConnected(p) || !P[p][pLogged] || GetPlayerState(p) != PLAYER_STATE_DRIVER) continue;
        new Float:x, Float:y, Float:z;
        GetPlayerPos(p, x, y, z);
        for(new q = 0; q < MAX_PLAYERS; q++)
        {
            if(q == p || !IsPlayerConnected(q) || !P[q][pLogged] || GetPlayerState(q) != PLAYER_STATE_DRIVER) continue;
            if(now - RadarSon[q] < 60 || Polis(q)) continue;
            if(GetPlayerVirtualWorld(q) != GetPlayerVirtualWorld(p) || !IsPlayerInRangeOfPoint(q, 35.0, x, y, z)) continue;
            new kmh = BzHiz(GetPlayerVehicleID(q)), lim = SpeedLimit(q);
            if(kmh <= lim + 10) continue;
            new ceza = (kmh - lim) * 10;
            if(ceza > GetPlayerMoney(q)) ceza = GetPlayerMoney(q);
            if(ceza <= 0) continue;
            RadarSon[q] = now;
            GivePlayerMoney(q, -ceza);
            GivePlayerMoney(p, ceza / 5);
            format(s, sizeof s, "[RADAR] %d km/h ile limit asildi (limit %d). Trafik cezasi: $%d", kmh, lim, ceza);
            SendClientMessage(q, C_RED, s);
            format(s, sizeof s, "[RADAR] %s: %d km/h (limit %d) - ceza $%d (payin $%d)", PN[q], kmh, lim, ceza, ceza / 5);
            SendClientMessage(p, C_GREEN, s);
        }
    }
    return 1;
}

// ---------- borsa ----------
stock HsKaydet()
{
    new File:h = fopen("borsa.cfg", io_write), s[64];
    if(!h) return;
    format(s, sizeof s, "%d %d %d %d", HsFiyat[0], HsFiyat[1], HsFiyat[2], HsFiyat[3]);
    fwrite(h, s);
    fclose(h);
}

stock HsYukle()
{
    new File:h = fopen("borsa.cfg", io_read), ln[64], v[16];
    if(!h) return;
    fread(h, ln);
    fclose(h);
    for(new i = 0; i < 4; i++)
    {
        GetField(ln, i, v);
        if(strval(v) >= 10) { HsFiyat[i] = strval(v); HsEski[i] = HsFiyat[i]; }
    }
}

public HisseTick()
{
    for(new i = 0; i < 4; i++)
    {
        HsEski[i] = HsFiyat[i];
        HsFiyat[i] += HsFiyat[i] * (random(17) - 8) / 100;
        if(HsFiyat[i] < 10) HsFiyat[i] = 10;
        if(HsFiyat[i] > 3000) HsFiyat[i] = 3000;
    }
    HsKaydet();
    return 1;
}

stock BrsKaydet(playerid)
{
    new f[48], s[64];
    format(f, sizeof f, "Users/%s.brs", PN[playerid]);
    new File:h = fopen(f, io_write);
    if(!h) return;
    format(s, sizeof s, "%d %d %d %d", Hisse[playerid][0], Hisse[playerid][1], Hisse[playerid][2], Hisse[playerid][3]);
    fwrite(h, s);
    fclose(h);
}

stock BrsYukle(playerid)
{
    new f[48], ln[64], v[16];
    format(f, sizeof f, "Users/%s.brs", PN[playerid]);
    new File:h = fopen(f, io_read);
    if(!h) return;
    fread(h, ln);
    fclose(h);
    for(new i = 0; i < 4; i++) { GetField(ln, i, v); Hisse[playerid][i] = strval(v); }
}

// ---------- kacak madde ----------
stock KacakKur()
{
    Create3DTextLabel("{FF0000}HAM MADDE\n{FFFFFF}/topla", C_WHITE, KcTop[0], KcTop[1], KcTop[2] + 0.8, 15.0, 0, 0);
    Create3DTextLabel("{FF0000}KARA BORSA\n{FFFFFF}/kacaksat", C_WHITE, KcSat[0], KcSat[1], KcSat[2] + 0.8, 15.0, 0, 0);
}

stock PolisIhbar(const mesaj[])
{
    for(new q = 0; q < MAX_PLAYERS; q++)
        if(ValidTarget(q) && Polis(q)) SendClientMessage(q, C_BLUE, mesaj);
}

public KacakTick()
{
    new s[64];
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!KacakIs[p]) continue;
        if(!IsPlayerConnected(p)) { KacakIs[p] = 0; continue; }
        KacakIs[p]--;
        if(KacakIs[p] > 0)
        {
            format(s, sizeof s, "~y~Toplaniyor... ~w~%d", KacakIs[p]);
            GameTextForPlayer(p, s, 1100, 3);
            continue;
        }
        TogglePlayerControllable(p, 1);
        ClearAnimations(p);
        Kacak[p] += 5;
        if(Kacak[p] > 20) Kacak[p] = 20;
        if(Aranan[p] < 1) Aranan[p] = 1;
        format(s, sizeof s, "[KACAK] Toplandi. Uzerindeki: %d birim (en fazla 20).", Kacak[p]);
        SendClientMessage(p, C_RED, s);
        if(random(100) < 30) PolisIhbar("[ASAYIS] Ihbar: Grove Street civarinda supheli bir faaliyet var.");
    }
    return 1;
}

// ---------- mekan sahipligi ----------
stock MkFiyatOf(type)
{
    if(type == MK_MARKET) return 250000;
    if(type == MK_CLUB) return 400000;
    return 0;
}

stock MkIc(playerid)
{
    new m = GetPlayerVirtualWorld(playerid) - MK_VW;
    if(m < 0 || m >= MAX_MEKAN || !MkUsed[m]) return -1;
    return m;
}

stock MkSahipKaydet()
{
    new File:h = fopen("mekansahip.cfg", io_write), s[96];
    if(!h) return;
    for(new m = 0; m < MAX_MEKAN; m++)
    {
        if(!MkSahip[m][0]) continue;
        format(s, sizeof s, "%d|%s|%d\r\n", m, MkSahip[m], MkKasa[m]);
        fwrite(h, s);
    }
    fclose(h);
}

stock MkSahipYukle()
{
    new File:h = fopen("mekansahip.cfg", io_read), ln[96], v[32];
    if(!h) return;
    while(fread(h, ln))
    {
        GetPiece(ln, 0, v);
        new m = strval(v);
        if(!v[0] || m < 0 || m >= MAX_MEKAN) continue;
        GetPiece(ln, 1, v);
        strmid(MkSahip[m], v, 0, strlen(v), MAX_PLAYER_NAME);
        GetPiece(ln, 2, v);
        MkKasa[m] = strval(v);
    }
    fclose(h);
}

stock MkBenim(playerid, m)
{
    return (MkSahip[m][0] && !strcmp(MkSahip[m], PN[playerid], true));
}

// ---------- ban listesi / kopya hesap ----------
stock BanVarMi(playerid)
{
    new File:h = fopen("banlist.txt", io_read), ln[128], n[32], ip[20], mip[20];
    if(!h) return 0;
    GetPlayerIp(playerid, mip, sizeof mip);
    while(fread(h, ln))
    {
        GetPiece(ln, 0, n);
        GetPiece(ln, 1, ip);
        if((n[0] && !strcmp(n, PN[playerid], true)) || (ip[0] && !strcmp(ip, mip))) { fclose(h); return 1; }
    }
    fclose(h);
    return 0;
}

public KickGec(playerid)
{
    if(IsPlayerConnected(playerid)) Kick(playerid);
    return 1;
}

stock KopyaBildir(playerid)
{
    new ip[20], ip2[20], s[96];
    GetPlayerIp(playerid, ip, sizeof ip);
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(i == playerid || !IsPlayerConnected(i)) continue;
        GetPlayerIp(i, ip2, sizeof ip2);
        if(strcmp(ip, ip2)) continue;
        format(s, sizeof s, "[KOPYA?] %s ve %s ayni IP'den bagli.", PN[playerid], PN[i]);
        for(new a = 0; a < MAX_PLAYERS; a++) if(ValidTarget(a) && P[a][pLevel] >= 5) SendClientMessage(a, C_RED, s);
    }
}

stock Ek2Yukle()
{
    KirYukle();
    FaturaYukle();
    HsYukle();
    MkSahipYukle();
    KacakKur();
    SetTimer("KiraTick", 5000, true);
    SetTimer("RadarTick", 1000, true);
    SetTimer("HisseTick", 600000, true);
    SetTimer("FaturaTick", 3600000, true);
    SetTimer("KacakTick", 1000, true);
}

// =====================================================
//  EK KOMUTLAR 2
// =====================================================
stock Ek2Komut(playerid, const cmd[], const prm[])
{
    new s[200], a[32], b[32], c[32];
    GetField(prm, 0, a);
    GetField(prm, 1, b);
    GetField(prm, 2, c);
    new t = a[0] ? strval(a) : -1;
    if(P[playerid][pJail] > 0 && P[playerid][pLevel] < 5) return 0;

    // ---------- promosyon kodu ----------
    if(!strcmp(cmd, "/kodolustur", true))
    {
        if(!Need(playerid, 13)) return 1;
        new m = strval(b);
        if(strlen(a) < 3 || m <= 0 || m > 1000000 || strfind(a, "|") != -1) return SendClientMessage(playerid, C_GREY, "Kullanim: /kodolustur [kod (en az 3 harf)] [miktar 1-1000000]");
        if(KodMiktar(a) != -1) return SendClientMessage(playerid, C_RED, "Bu kod zaten var.");
        new File:h = fopen("kodlar.cfg", io_append);
        if(!h) return SendClientMessage(playerid, C_RED, "Dosya yazilamadi.");
        format(s, sizeof s, "%s|%d\r\n", a, m);
        fwrite(h, s);
        fclose(h);
        AddLog(playerid, "kod olusturdu", a);
        format(s, sizeof s, "Kod olusturuldu: %s ($%d). Oyuncular /kod %s yazar.", a, m, a);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/kodsil", true))
    {
        if(!Need(playerid, 13)) return 1;
        if(!a[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /kodsil [kod]");
        if(!SatirSil("kodlar.cfg", 0, a)) return SendClientMessage(playerid, C_RED, "Boyle bir kod yok.");
        SatirSil("kodkullan.txt", 0, a);
        return SendClientMessage(playerid, C_GREEN, "Kod silindi.");
    }
    if(!strcmp(cmd, "/kod", true))
    {
        if(!a[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /kod [kod]");
        new m = KodMiktar(a);
        if(m == -1) return SendClientMessage(playerid, C_RED, "Gecersiz kod.");
        if(KodKullandi(a, PN[playerid])) return SendClientMessage(playerid, C_RED, "Bu kodu zaten kullandin.");
        new File:h = fopen("kodkullan.txt", io_append);
        if(h)
        {
            format(s, sizeof s, "%s|%s\r\n", a, PN[playerid]);
            fwrite(h, s);
            fclose(h);
        }
        GivePlayerMoney(playerid, m);
        SavePlayer(playerid);
        format(s, sizeof s, "[KOD] Kod kabul edildi: +$%d", m);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- seviye ----------
    if(!strcmp(cmd, "/seviye", true))
    {
        new lv = XpLevel(Xp[playerid]);
        format(s, sizeof s, "[SEVIYE] Seviye: %d | XP: %d | Sonraki seviye: %d XP (is, kurye, balik ve maas XP verir)", lv, Xp[playerid], 50 * lv * lv);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- kiralik arac ----------
    if(!strcmp(cmd, "/kirala", true))
    {
        if(!IsPlayerInRangeOfPoint(playerid, 12.0, KirX, KirY, KirZ)) return SendClientMessage(playerid, C_RED, "Kiralama noktasinda olmalisin (haritadaki araba ikonu).");
        new n = strval(a), lv = XpLevel(Xp[playerid]);
        if(n < 1 || n > 3)
        {
            SendClientMessage(playerid, C_RED, "=== ARAC KIRALAMA (10 dakika) ===");
            for(new i = 0; i < 3; i++)
            {
                format(s, sizeof s, "/kirala %d - %s - $%d - Seviye %d gerekir", i + 1, KirAd[i], KirFiyat[i], KirSeviye[i]);
                SendClientMessage(playerid, C_WHITE, s);
            }
            return 1;
        }
        n--;
        if(KirVeh[playerid]) return SendClientMessage(playerid, C_RED, "Zaten kiralik aracin var. Erken teslim: /kirabitir");
        if(lv < KirSeviye[n])
        {
            format(s, sizeof s, "Bu arac icin Seviye %d gerekir (senin seviyen: %d).", KirSeviye[n], lv);
            return SendClientMessage(playerid, C_RED, s);
        }
        if(GetPlayerMoney(playerid) < KirFiyat[n]) return SendClientMessage(playerid, C_RED, "Yeterli paran yok.");
        if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return SendClientMessage(playerid, C_RED, "Yaya olmalisin.");
        new Float:px, Float:py, Float:pz, Float:ang;
        GetPlayerPos(playerid, px, py, pz);
        GetPlayerFacingAngle(playerid, ang);
        new v = NewVeh(KirModel[n], FrontX(px, ang, 4.0), FrontY(py, ang, 4.0), pz + 0.6, ang, 6, 6);
        if(v <= 0 || v > MAX_VEHICLES) return SendClientMessage(playerid, C_RED, "Arac olusturulamadi.");
        GivePlayerMoney(playerid, -KirFiyat[n]);
        KirVeh[playerid] = v; KirBit[playerid] = gettime() + 600; KirUyar[playerid] = 0;
        PutPlayerInVehicle(playerid, v, 0);
        format(s, sizeof s, "[KIRALIK] %s kiralandi: -$%d. Sure: 10 dakika.", KirAd[n], KirFiyat[n]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/kirabitir", true))
    {
        if(!KiraBitir(playerid, "[KIRALIK] Araci teslim ettin.")) return SendClientMessage(playerid, C_GREY, "Kiralik aracin yok.");
        return 1;
    }
    if(!strcmp(cmd, "/kiralikyeri", true))
    {
        if(!Need(playerid, 13)) return 1;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        KirX = px; KirY = py; KirZ = pz;
        KirKaydet();
        KirKur();
        for(new i = 0; i < MAX_PLAYERS; i++) if(ValidTarget(i)) ShowAllIcons(i);
        return SendClientMessage(playerid, C_GREEN, "Kiralama noktasi bulundugun yere tasindi.");
    }

    // ---------- fatura ----------
    if(!strcmp(cmd, "/fatura", true))
    {
        new n = 0;
        SendClientMessage(playerid, C_RED, "=== FATURALARIM ===");
        for(new i = 0; i < MAX_PROPS; i++)
        {
            if(!PrUsed[i] || strcmp(PrOwner[i], PN[playerid], true)) continue;
            n++;
            format(s, sizeof s, "Mulk #%d (%s) - Borc: $%d - Saatlik fatura: $%d %s", i, PtName[PrType[i]], PrBorc[i], PtFatura[PrType[i]], (PrBorc[i] >= PtFatura[PrType[i]] * 3) ? ("[KILITLI]") : (""));
            SendClientMessage(playerid, C_WHITE, s);
        }
        if(!n) return SendClientMessage(playerid, C_GREY, "Mulkun yok.");
        return SendClientMessage(playerid, C_GREY, "Odemek icin: /faturaode [mulk no]. 3 faturayi odemezsen ev kilitlenir.");
    }
    if(!strcmp(cmd, "/faturaode", true))
    {
        if(!a[0] || t < 0 || t >= MAX_PROPS || !PrUsed[t] || strcmp(PrOwner[t], PN[playerid], true)) return SendClientMessage(playerid, C_GREY, "Kullanim: /faturaode [mulk no] (numaralar /fatura listesinde)");
        if(PrBorc[t] <= 0) return SendClientMessage(playerid, C_GREY, "Bu mulkun borcu yok.");
        if(GetPlayerMoney(playerid) < PrBorc[t]) return SendClientMessage(playerid, C_RED, "Cuzdaninda yeterli para yok.");
        GivePlayerMoney(playerid, -PrBorc[t]);
        format(s, sizeof s, "[FATURA] Mulk #%d borcu odendi: $%d", t, PrBorc[t]);
        PrBorc[t] = 0;
        FaturaKaydet();
        SavePlayer(playerid);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- radar ----------
    if(!strcmp(cmd, "/radar", true))
    {
        if(!Polis(playerid) && P[playerid][pLevel] < 5) return SendClientMessage(playerid, C_RED, "Sadece polis kullanabilir.");
        RadarAcik[playerid] = !RadarAcik[playerid];
        return SendClientMessage(playerid, C_GREEN, RadarAcik[playerid] ? ("[RADAR] ACIK - polis aracindayken yakindaki hizli suruculere otomatik ceza kesilir.") : ("[RADAR] KAPALI."));
    }

    // ---------- borsa ----------
    if(!strcmp(cmd, "/borsa", true))
    {
        SendClientMessage(playerid, C_RED, "=== BORSA (fiyatlar 10 dakikada bir degisir) ===");
        for(new i = 0; i < 4; i++)
        {
            new pct = (HsFiyat[i] - HsEski[i]) * 100 / HsEski[i];
            format(s, sizeof s, "%d) %s - $%d  (%s%d%%)", i + 1, HsAd[i], HsFiyat[i], (pct >= 0) ? ("+") : (""), pct);
            SendClientMessage(playerid, C_WHITE, s);
        }
        return SendClientMessage(playerid, C_GREY, "/hisseal [no] [adet] | /hissesat [no] [adet] | /portfoy");
    }
    if(!strcmp(cmd, "/hisseal", true) || !strcmp(cmd, "/hissesat", true))
    {
        new al = !strcmp(cmd, "/hisseal", true), n = strval(a) - 1, adet = strval(b);
        if(n < 0 || n > 3 || adet < 1 || adet > 10000) return SendClientMessage(playerid, C_GREY, "Kullanim: /hisseal veya /hissesat [no 1-4] [adet 1-10000]");
        new toplam = HsFiyat[n] * adet;
        if(al)
        {
            if(GetPlayerMoney(playerid) < toplam) return SendClientMessage(playerid, C_RED, "Yeterli paran yok.");
            if(Hisse[playerid][n] + adet > 100000) return SendClientMessage(playerid, C_RED, "Bir hisseden en fazla 100000 adet tutabilirsin.");
            GivePlayerMoney(playerid, -toplam);
            Hisse[playerid][n] += adet;
            format(s, sizeof s, "[BORSA] %d adet %s alindi: -$%d", adet, HsAd[n], toplam);
        }
        else
        {
            if(Hisse[playerid][n] < adet) return SendClientMessage(playerid, C_RED, "Bu kadar hissen yok.");
            GivePlayerMoney(playerid, toplam);
            Hisse[playerid][n] -= adet;
            format(s, sizeof s, "[BORSA] %d adet %s satildi: +$%d", adet, HsAd[n], toplam);
        }
        BrsKaydet(playerid);
        SavePlayer(playerid);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/portfoy", true))
    {
        new top = 0;
        SendClientMessage(playerid, C_RED, "=== PORTFOYUM ===");
        for(new i = 0; i < 4; i++)
        {
            top += Hisse[playerid][i] * HsFiyat[i];
            format(s, sizeof s, "%s: %d adet x $%d = $%d", HsAd[i], Hisse[playerid][i], HsFiyat[i], Hisse[playerid][i] * HsFiyat[i]);
            SendClientMessage(playerid, C_WHITE, s);
        }
        format(s, sizeof s, "Toplam deger: $%d", top);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- kacak madde ----------
    if(!strcmp(cmd, "/topla", true))
    {
        if(!IsPlayerInRangeOfPoint(playerid, 6.0, KcTop[0], KcTop[1], KcTop[2])) return SendClientMessage(playerid, C_RED, "Ham madde toplama noktasinda degilsin.");
        if(Polis(playerid)) return SendClientMessage(playerid, C_RED, "Polis bunu yapamaz.");
        if(KacakIs[playerid]) return SendClientMessage(playerid, C_RED, "Zaten topluyorsun.");
        if(Kacak[playerid] >= 20) return SendClientMessage(playerid, C_RED, "Uzerinde en fazla 20 birim tasiyabilirsin.");
        if(IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, C_RED, "Aractan in.");
        KacakIs[playerid] = 10;
        TogglePlayerControllable(playerid, 0);
        ApplyAnimation(playerid, "BOMBER", "BOM_Plant_Loop", 4.1, 1, 0, 0, 0, 0, 1);
        return SendClientMessage(playerid, C_RED, "[KACAK] Toplamaya basladin (10 sn). Polis ihbar alabilir!");
    }
    if(!strcmp(cmd, "/kacaksat", true))
    {
        if(!IsPlayerInRangeOfPoint(playerid, 6.0, KcSat[0], KcSat[1], KcSat[2])) return SendClientMessage(playerid, C_RED, "Kara borsa noktasinda degilsin.");
        if(Kacak[playerid] <= 0) return SendClientMessage(playerid, C_RED, "Uzerinde satacak bir sey yok.");
        new kazanc = Kacak[playerid] * 350;
        GivePlayerMoney(playerid, kazanc);
        XpVer(playerid, Kacak[playerid]);
        format(s, sizeof s, "[KACAK] %d birim satildi: +$%d", Kacak[playerid], kazanc);
        Kacak[playerid] = 0;
        if(Aranan[playerid] < 1) Aranan[playerid] = 1;
        SavePlayer(playerid);
        if(random(100) < 20) PolisIhbar("[ASAYIS] Ihbar: Idlewood'da kara borsa islemi goruldu.");
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/kacakara", true))
    {
        if(!Polis(playerid)) return SendClientMessage(playerid, C_RED, "Sadece polis kullanabilir.");
        if(!ValidTarget(t) || t == playerid || !Yakin(playerid, t, 5.0)) return SendClientMessage(playerid, C_GREY, "Kullanim: /kacakara [id] (yaninda olmali)");
        if(Kacak[t] <= 0) return SendClientMessage(playerid, C_GREY, "Uzerinde yasa disi bir sey bulunamadi.");
        new odul = Kacak[t] * 200;
        GivePlayerMoney(playerid, odul);
        format(s, sizeof s, "[ASAYIS] %s uzerinde %d birim yasa disi madde bulundu ve el konuldu. Odul: $%d", PN[t], Kacak[t], odul);
        SendClientMessage(playerid, C_GREEN, s);
        SendClientMessage(t, C_RED, "[ASAYIS] Uzerindeki yasa disi madde polis tarafindan musadere edildi.");
        Kacak[t] = 0;
        return 1;
    }

    // ---------- mekan sahipligi ----------
    if(!strcmp(cmd, "/mekanal", true))
    {
        new m = MkIc(playerid);
        if(m == -1) return SendClientMessage(playerid, C_RED, "Satin almak istedigin mekanin ICINDE olmalisin.");
        new fy = MkFiyatOf(MkType[m]);
        if(!fy) return SendClientMessage(playerid, C_RED, "Bu mekan satilik degil (sadece market ve kulupler).");
        if(MkSahip[m][0]) return SendClientMessage(playerid, C_RED, "Bu mekanin zaten sahibi var.");
        new n = 0;
        for(new i = 0; i < MAX_MEKAN; i++) if(MkBenim(playerid, i)) n++;
        if(n >= 3) return SendClientMessage(playerid, C_RED, "En fazla 3 mekan sahibi olabilirsin.");
        if(GetPlayerMoney(playerid) < fy)
        {
            format(s, sizeof s, "Fiyat $%d. Yeterli paran yok.", fy);
            return SendClientMessage(playerid, C_RED, s);
        }
        GivePlayerMoney(playerid, -fy);
        strmid(MkSahip[m], PN[playerid], 0, strlen(PN[playerid]), MAX_PLAYER_NAME);
        MkKasa[m] = 0;
        MkSahipKaydet();
        SavePlayer(playerid);
        format(s, sizeof s, "[MEKAN] %s satin alindi: -$%d. Satislarin %%30'u kasana yazilir: /mekankasa", MkName[m], fy);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mekansat", true))
    {
        new m = MkIc(playerid);
        if(m == -1 || !MkBenim(playerid, m)) return SendClientMessage(playerid, C_RED, "Kendi mekanin icinde olmalisin.");
        new geri = MkFiyatOf(MkType[m]) / 2 + MkKasa[m];
        GivePlayerMoney(playerid, geri);
        MkSahip[m][0] = 0; MkKasa[m] = 0;
        MkSahipKaydet();
        SavePlayer(playerid);
        format(s, sizeof s, "[MEKAN] Mekan satildi. Kasa dahil +$%d", geri);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mekankasa", true))
    {
        new top = 0, n = 0;
        for(new i = 0; i < MAX_MEKAN; i++)
        {
            if(!MkBenim(playerid, i)) continue;
            n++;
            top += MkKasa[i];
            format(s, sizeof s, "%.24s - Kasa: $%d", MkName[i], MkKasa[i]);
            SendClientMessage(playerid, C_WHITE, s);
            MkKasa[i] = 0;
        }
        if(!n) return SendClientMessage(playerid, C_GREY, "Mekanin yok. Satin almak icin mekanin icinde /mekanal");
        GivePlayerMoney(playerid, top);
        MkSahipKaydet();
        SavePlayer(playerid);
        format(s, sizeof s, "[MEKAN] Kasalar toplandi: +$%d", top);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- kimlik ----------
    if(!strcmp(cmd, "/kimlik", true))
    {
        new nm[24], dp[24];
        format(nm, sizeof nm, "%s", PN[playerid]);
        UnderToSpace(nm);
        format(dp, sizeof dp, "%s", DeptName[P[playerid][pDept]]);
        UnderToSpace(dp);
        format(s, sizeof s, "[KIMLIK] %s | Yas: %d | %s | Meslek: %s", nm, P[playerid][pAge], (P[playerid][pGender] == 0) ? ("Erkek") : ("Kadin"), dp);
        if(a[0] && ValidTarget(t) && t != playerid)
        {
            if(!Yakin(playerid, t, 5.0)) return SendClientMessage(playerid, C_RED, "Oyuncu yaninda degil.");
            SendClientMessage(t, C_BLUE, s);
            return SendClientMessage(playerid, C_GREEN, "Kimligini gosterdin.");
        }
        SendClientMessage(playerid, C_BLUE, s);
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(i != playerid && ValidTarget(i) && Yakin(playerid, i, 5.0)) SendClientMessage(i, C_BLUE, s);
        return 1;
    }

    // ---------- admin araclari ----------
    if(!strcmp(cmd, "/banlist", true))
    {
        if(!Need(playerid, 11)) return 1;
        new L[8][96], n = SonSatirlar("banlist.txt", "", L), bas = (n > 8) ? (n % 8) : 0, say = (n > 8) ? 8 : n;
        if(!n) return SendClientMessage(playerid, C_GREY, "Ban listesi bos.");
        SendClientMessage(playerid, C_RED, "=== SON BANLAR (isim|ip|admin|tarih) ===");
        for(new i = 0; i < say; i++) SendClientMessage(playerid, C_WHITE, L[(bas + i) % 8]);
        return 1;
    }
    if(!strcmp(cmd, "/unban", true))
    {
        if(!Need(playerid, 12)) return 1;
        if(!a[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /unban [oyuncu adi]");
        new File:h = fopen("banlist.txt", io_read), ln[128], n[32], ip[20], bulunan[20];
        if(h)
        {
            while(fread(h, ln))
            {
                GetPiece(ln, 0, n);
                GetPiece(ln, 1, ip);
                if(!strcmp(n, a, true)) format(bulunan, sizeof bulunan, "%s", ip);
            }
            fclose(h);
        }
        if(!SatirSil("banlist.txt", 0, a)) return SendClientMessage(playerid, C_RED, "Listede boyle bir oyuncu yok.");
        if(bulunan[0])
        {
            format(s, sizeof s, "unbanip %s", bulunan);
            SendRconCommand(s);
            SendRconCommand("reloadbans");
        }
        AddLog(playerid, "unban", a);
        format(s, sizeof s, "%s yasagi kaldirildi.", a);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/gecmis", true))
    {
        if(!Need(playerid, 8)) return 1;
        if(!a[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /gecmis [id veya tam isim]");
        new nm[24], L[8][96], f[40];
        if(ValidTarget(t)) format(nm, sizeof nm, "%s", PN[t]);
        else format(nm, sizeof nm, "%s", a);
        format(f, sizeof f, "- %s", nm);
        new n = SonSatirlar("adminlog.txt", f, L), bas = (n > 8) ? (n % 8) : 0, say = (n > 8) ? 8 : n;
        if(!n) return SendClientMessage(playerid, C_GREY, "Bu oyuncu icin kayit bulunamadi.");
        format(s, sizeof s, "=== %s GECMISI (son %d islem) ===", nm, say);
        SendClientMessage(playerid, C_RED, s);
        for(new i = 0; i < say; i++) SendClientMessage(playerid, C_WHITE, L[(bas + i) % 8]);
        return 1;
    }
    if(!strcmp(cmd, "/kopya", true))
    {
        if(!Need(playerid, 8)) return 1;
        new ip[20], ip2[20], n = 0;
        SendClientMessage(playerid, C_RED, "=== AYNI IP'DEN BAGLI HESAPLAR ===");
        for(new i = 0; i < MAX_PLAYERS; i++)
        {
            if(!IsPlayerConnected(i)) continue;
            GetPlayerIp(i, ip, sizeof ip);
            for(new j = i + 1; j < MAX_PLAYERS; j++)
            {
                if(!IsPlayerConnected(j)) continue;
                GetPlayerIp(j, ip2, sizeof ip2);
                if(strcmp(ip, ip2)) continue;
                format(s, sizeof s, "%s (%d) <-> %s (%d)", PN[i], i, PN[j], j);
                SendClientMessage(playerid, C_WHITE, s);
                n++;
            }
        }
        if(!n) SendClientMessage(playerid, C_GREY, "Kopya hesap suphesi yok.");
        return 1;
    }
    return 0;
}

// =====================================================
//  CALLBACKLER
// =====================================================
main() {}

public OnGameModeInit()
{
    SetGameModeText("Duktur RP");
    AddPlayerClass(0, 1481.0, -1750.0, 15.4, 0.0, 0, 0, 0, 0, 0, 0);
    UsePlayerPedAnims();
    ServerStart = GetTickCount();
    for(new i = 0; i < MAX_PROPS; i++) { PrLabel[i] = Text3D:INVALID_3DTEXT_ID; PrPickup[i] = -1; PrExit[i] = -1; }
    for(new i = 0; i < MAX_MEKAN; i++)
    {
        MkPickOut[i] = -1; MkPickIn[i] = -1; MkPickAlim[i] = -1; MkPickRec[i] = -1; MkPickCloth[i] = -1;
        MkLabOut[i] = Text3D:INVALID_3DTEXT_ID; MkLabIn[i] = Text3D:INVALID_3DTEXT_ID; MkLabAlim[i] = Text3D:INVALID_3DTEXT_ID;
        MkLabRec[i] = Text3D:INVALID_3DTEXT_ID; MkLabCloth[i] = Text3D:INVALID_3DTEXT_ID;
    }
    for(new i = 0; i < MAX_ATM; i++) { AtmPick[i] = -1; AtmLab[i] = Text3D:INVALID_3DTEXT_ID; }
    LoadDepts();
    LoadProps();
    LoadNpcYer();
    LoadMekans();
    EkMekanlar();
    LoadAtms();
    LoadMods();
    LoadStats();
    LoadHz();
    LoadVehs();
    Ek2Yukle();
    SetTimer("GpsTick", 300, true);
    KrKur();
    BzKur();
    EkKur();
    SetTimer("NpcTick", 500, true);
    SetTimer("SpeedTick", 250, true);
    for(new i = 0; i < sizeof VehC1; i++) { VehC1[i] = 1; VehC2[i] = 1; }
    for(new i = 0; i < ESP_MAX; i++) for(new j = 0; j < ESP_MAX; j++) EspLab[i][j] = PlayerText3D:INVALID_3DTEXT_ID;
    SetTimer("SecTick", 1000, true);
    SetTimer("FastTick", 500, true);
    GalKur();
    SetTimer("PayDay", 600000, true);
    SetTimer("FaizTick", 3600000, true);   // saatlik banka faizi
    SetTimer("GalSpin", 100, true);
    return 1;
}

public OnGameModeExit()
{
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
    SaveProps();
    SaveDepts();
    SaveMekans();
    SaveAtms();
    SaveMods();
    SaveStats();
    SaveVehs();
    return 1;
}

public FaizTick()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged] || P[i][pBank] <= 0) continue;
        new faiz = P[i][pBank] / 50, s[80];      // %2
        if(faiz < 1) faiz = 1;
        if(faiz > 5000) faiz = 5000;
        P[i][pBank] += faiz;
        format(s, sizeof s, "[BANKA] Saatlik faiz: +$%d (Banka: $%d)", faiz, P[i][pBank]);
        SendClientMessage(i, C_GREEN, s);
        SavePlayer(i);
    }
    return 1;
}

public PayDay()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged]) continue;
        new d = P[i][pDept], pay = DeptPay[d] + P[i][pRank] * 250, s[80];
        GivePlayerMoney(i, pay);
        format(s, sizeof s, "[MAAS] %s maasi: $%d", DeptName[d], pay);
        SendClientMessage(i, C_GREEN, s);
        XpVer(i, 10);
    }
    return 1;
}

public OnPlayerConnect(playerid)
{
    ResetP(playerid);
    Gunluk[playerid] = 0; GunSeri[playerid] = 0; TakasTemizle(playerid);
    KrDurum[playerid] = 0; KrVeh[playerid] = 0;
    EkBaglan(playerid);
    BzDolum[playerid] = 0; KazaSon[playerid] = 0; KazaSifirla(playerid);
    EspClear(playerid);
    SpdOn[playerid] = false;
    SrvNpc[playerid] = -1; NpcSon[playerid] = -1;
    GpsOn[playerid] = false; GpsCp[playerid] = false; GpsTdVar[playerid] = false;
    GetPlayerName(playerid, PN[playerid], MAX_PLAYER_NAME);
    Xp[playerid] = 0; KirVeh[playerid] = 0; RadarAcik[playerid] = 0; RadarSon[playerid] = 0; Kacak[playerid] = 0; KacakIs[playerid] = 0;
    for(new k = 0; k < 4; k++) Hisse[playerid][k] = 0;
    BrsYukle(playerid);
    if(BanVarMi(playerid))
    {
        SendClientMessage(playerid, C_RED, "Bu sunucudan yasaklisin.");
        SetTimerEx("KickGec", 300, false, "i", playerid);
        return 1;
    }
    KopyaBildir(playerid);
    DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
    SetPlayerColor(playerid, C_WHITE);

    new f[64], s[128];
    PlayerFile(playerid, f);
    if(fexist(f))
    {
        LoadPlayer(playerid);
        format(s, sizeof s, "{FF0000}DUKTUR RP\n{FFFFFF}Hos geldin {FF0000}%s\n{FFFFFF}Sifreni gir:", PN[playerid]);
        ShowPlayerDialog(playerid, D_LOGIN, DIALOG_STYLE_PASSWORD, "Giris Yap", s, "Giris", "Cikis");
    }
    else
    {
        ShowPlayerDialog(playerid, D_REGISTER, DIALOG_STYLE_PASSWORD, "Kayit Ol",
            "{FF0000}DUKTUR RP\n{FFFFFF}Kayitli degilsin. Bir sifre belirle:", "Devam", "Cikis");
    }
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    for(new k = 0; k < MAX_PLAYERS; k++) if(TkTeklif[k] == playerid) TakasTemizle(k);
    TakasTemizle(playerid);
    KiraBitir(playerid, "");
    BrsKaydet(playerid);
    KacakIs[playerid] = 0; Kacak[playerid] = 0; RadarAcik[playerid] = 0;
    KrBitir(playerid, "Oyundan ciktin");
    EkCik(playerid);
    KazaSifirla(playerid);
    if(P[playerid][pMode] == 3) ModClose(playerid);
    SavePlayer(playerid);
    if(P[playerid][pLogged]) OvLogout(playerid);
    GpsStop(playerid);
    SrvBitir(playerid);
    P[playerid][pGhost] = false;
    EspClear(playerid);
    if(P[playerid][pMode] == 1)
    {
        if(P[playerid][pGalVeh]) DestroyVehicle(P[playerid][pGalVeh]);
    }
    if(P[playerid][pTestVeh]) DestroyVehicle(P[playerid][pTestVeh]);
    DestroyUI(playerid);
    if(DutyLabel[playerid] != Text3D:INVALID_3DTEXT_ID) Delete3DTextLabel(DutyLabel[playerid]);
    P[playerid][pLogged] = false;
    P[playerid][pMode] = 0;
    return 1;
}

public OnPlayerRequestClass(playerid, classid) { return 1; }

public OnPlayerRequestSpawn(playerid)
{
    if(!P[playerid][pLogged]) return 0;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if(!P[playerid][pLogged]) return 1;
    SetPlayerSkin(playerid, P[playerid][pDuty] ? 17 : P[playerid][pSkin]);
    P[playerid][pInMek] = -1;
    P[playerid][pInProp] = -1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    P[playerid][pJet] = false;
    if(P[playerid][pRestore])
    {
        P[playerid][pRestore] = false;
        SetPlayerInterior(playerid, P[playerid][pSInt]);
        SetPlayerVirtualWorld(playerid, P[playerid][pSVW]);
        SetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
        P[playerid][pSInt] = 0; P[playerid][pSVW] = 0;
    }
    SrvBitir(playerid);
    NpcSon[playerid] = -1;
    NpcPreload(playerid);
    SetPlayerMapIcon(playerid, MI_GALERI_SLOT, GAL_X, GAL_Y, GAL_Z, MI_GALERI, 0, MAPICON_GLOBAL);   // galeri haritada
    if(P[playerid][pJail] > 0) PutInJail(playerid);
    else EkDogus(playerid);
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    KrBitir(playerid, "Oldun");
    Olum(playerid);
    BzDolum[playerid] = 0;
    KazaBitir(playerid);
    if(P[playerid][pMode] == 3) ModClose(playerid);
    SendDeathMessage(killerid, playerid, reason);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if(P[playerid][pMuted])
    {
        SendClientMessage(playerid, C_RED, "Susturuldun, yazamazsin.");
        return 0;
    }
    if(TelDurum[playerid] == 3)
    {
        new s[144];
        format(s, sizeof s, "[TELEFON] %s: %.100s", PN[playerid], text);
        SendClientMessage(playerid, 0xFFFF66FF, s);
        SendClientMessage(TelEs[playerid], 0xFFFF66FF, s);
        return 0;
    }
    return 1;
}

public OnPlayerUpdate(playerid)
{
    if(!P[playerid][pLogged]) return 1;
    if(P[playerid][pGod]) SetPlayerHealth(playerid, 100.0);
    if(P[playerid][pFly])
    {
        new k, ud, lr, Float:vx, Float:vy, Float:vz;
        GetPlayerKeys(playerid, k, ud, lr);
        GetPlayerCameraFrontVector(playerid, vx, vy, vz);
        new Float:sp = (k & KEY_SPRINT) ? 1.6 : 0.6;
        if(ud < 0) SetPlayerVelocity(playerid, vx * sp, vy * sp, vz * sp);
        else if(ud > 0) SetPlayerVelocity(playerid, -vx * sp, -vy * sp, -vz * sp);
        else SetPlayerVelocity(playerid, 0.0, 0.0, 0.0);
    }
    return 1;
}

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    if(clickedid == Text:INVALID_TEXT_DRAW)
    {
        if(P[playerid][pPickDlg]) return 1;
        if(P[playerid][pMode] == 1) CloseGallery(playerid);
        else if(P[playerid][pMode] == 2) ClosePanel(playerid);
        else if(P[playerid][pMode] == 3) ModClose(playerid);
        else if(P[playerid][pMode] == 5) TelKapat(playerid);
    }
    return 1;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(P[playerid][pMode] == 1)
    {
        if(playertextid == UI[playerid][12]) GalMove(playerid, -1);
        else if(playertextid == UI[playerid][13]) GalMove(playerid, 1);
        else if(playertextid == UI[playerid][14]) GalBuy(playerid);
        else if(playertextid == UI[playerid][15]) GalTest(playerid);
        else if(playertextid == UI[playerid][16]) CloseGallery(playerid);
    }
    else if(P[playerid][pMode] == 5)
    {
        for(new i = 0; i < UIn[playerid]; i++)
            if(playertextid == UI[playerid][i] && UIAct[playerid][i]) { TelTikla(playerid, UIAct[playerid][i]); return 1; }
    }
    else if(P[playerid][pMode] == 2 || P[playerid][pMode] == 3)
    {
        for(new i = 0; i < UIn[playerid]; i++)
        {
            if(playertextid == UI[playerid][i])
            {
                if(P[playerid][pMode] == 2) PanelAction(playerid, UIAct[playerid][i]);
                else ModAction(playerid, UIAct[playerid][i]);
                return 1;
            }
        }
    }
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid >= D_ANIM && dialogid <= D_TELBILGI) return EkDialog(playerid, dialogid, response, listitem, inputtext);
    switch(dialogid)
    {
        case D_REGISTER:
        {
            if(!response) return Kick(playerid);
            if(strlen(inputtext) < 4)
            {
                ShowPlayerDialog(playerid, D_REGISTER, DIALOG_STYLE_PASSWORD, "Kayit Ol",
                    "{FF0000}Sifre en az 4 karakter olmali!\n{FFFFFF}Tekrar dene:", "Devam", "Cikis");
                return 1;
            }
            P[playerid][pHash] = HashPass(inputtext);
            ShowPlayerDialog(playerid, D_AGE, DIALOG_STYLE_INPUT, "Karakter - Yas",
                "{FFFFFF}Karakterinin yasini yaz (18-80):", "Devam", "");
        }
        case D_AGE:
        {
            new a = strval(inputtext);
            if(a < 18 || a > 80)
            {
                ShowPlayerDialog(playerid, D_AGE, DIALOG_STYLE_INPUT, "Karakter - Yas",
                    "{FF0000}Yas 18-80 arasi olmali!", "Devam", "");
                return 1;
            }
            P[playerid][pAge] = a;
            ShowPlayerDialog(playerid, D_GENDER, DIALOG_STYLE_LIST, "Karakter - Cinsiyet", "Erkek\nKadin", "Sec", "");
        }
        case D_GENDER:
        {
            P[playerid][pGender] = listitem;
            P[playerid][pSkin] = listitem == 0 ? 29 : 12;
            P[playerid][pCiv] = P[playerid][pSkin];
            P[playerid][pCash] = 5000;
            P[playerid][pBank] = 10000;
            EnterGame(playerid);
            SavePlayer(playerid);
        }
        case D_LOGIN:
        {
            if(!response) return Kick(playerid);
            if(HashPass(inputtext) != P[playerid][pHash])
            {
                P[playerid][pTries]++;
                if(P[playerid][pTries] >= 3) return Kick(playerid);
                ShowPlayerDialog(playerid, D_LOGIN, DIALOG_STYLE_PASSWORD, "Giris Yap",
                    "{FF0000}Yanlis sifre!\n{FFFFFF}Tekrar dene:", "Giris", "Cikis");
                return 1;
            }
            EnterGame(playerid);
        }
        case D_DEPT:
        {
            if(!response) return 1;
            new d = DlgMap[playerid][listitem];
            if(!DeptUsed[d]) return 1;
            P[playerid][pDept] = d;
            P[playerid][pRank] = 0;
            P[playerid][pSkin] = DeptSkin[d];
            SetPlayerSkin(playerid, DeptSkin[d]);
            new s[80];
            format(s, sizeof s, "Meslegin: %s | Maas: $%d", DeptName[d], DeptPay[d]);
            SendClientMessage(playerid, C_BLUE, s);
        }
        case D_DUYURU, D_PARA, D_BANKA:
        {
            P[playerid][pPickDlg] = false;
            if(response) PanelInput(playerid, dialogid, inputtext);
            if(P[playerid][pMode] == 2) { BuildPanel(playerid); SelectTextDraw(playerid, PNL_HOVER); }
        }
        case D_ATM:
        {
            if(!response) return 1;
            if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "ATM'den uzaklastin.");
            switch(listitem)
            {
                case 0:
                {
                    new s[96];
                    format(s, sizeof s, "{FFFFFF}Cuzdan: {33CC33}$%d\n{FFFFFF}Banka: {33CC33}$%d", GetPlayerMoney(playerid), P[playerid][pBank]);
                    ShowPlayerDialog(playerid, D_ATM_INFO, DIALOG_STYLE_MSGBOX, "Bakiye", s, "Tamam", "");
                }
                case 1: ShowPlayerDialog(playerid, D_ATM_CEK, DIALOG_STYLE_INPUT, "Para Cek", "{FFFFFF}Cekmek istedigin miktari yaz:", "Cek", "Geri");
                case 2: ShowPlayerDialog(playerid, D_ATM_YATIR, DIALOG_STYLE_INPUT, "Para Yatir", "{FFFFFF}Yatirmak istedigin miktari yaz:", "Yatir", "Geri");
                case 3: { AtmCek(playerid, P[playerid][pBank]); ShowAtm(playerid); }
                case 4: { AtmYatir(playerid, GetPlayerMoney(playerid)); ShowAtm(playerid); }
            }
        }
        case D_ATM_INFO: ShowAtm(playerid);
        case D_ATM_CEK:
        {
            if(response) AtmCek(playerid, ParseMoney(inputtext, P[playerid][pBank]));
            if(NearAtm(playerid) != -1) ShowAtm(playerid);
        }
        case D_ATM_YATIR:
        {
            if(response) AtmYatir(playerid, ParseMoney(inputtext, GetPlayerMoney(playerid)));
            if(NearAtm(playerid) != -1) ShowAtm(playerid);
        }
        case D_ALIM:
        {
            if(!response) return 1;
            new m = P[playerid][pShop];
            if(m < 0 || m >= MAX_MEKAN || !MkUsed[m] || P[playerid][pInMek] != m) return 1;
            if(listitem < 0 || listitem >= MAX_DEPTS) return 1;
            new idx = DlgMap[playerid][listitem];
            if(idx < 0 || idx >= sizeof ShopItems || ShopItems[idx][itShop] != MkShop[m]) return 1;
            BuyItem(playerid, idx);
            ShowShop(playerid, m);
        }
        case D_CAS:
        {
            if(!response) return 1;
            new m = P[playerid][pInMek];
            if(m == -1 || !MkUsed[m] || MkType[m] != MK_CASINO) return 1;
            P[playerid][pTmp] = listitem;
            new s[128];
            format(s, sizeof s, "{FFFFFF}Cuzdan: {33CC33}$%d\n{FFFFFF}Bahis miktarini yaz (10 - 50000):", GetPlayerMoney(playerid));
            ShowPlayerDialog(playerid, D_CAS_BET, DIALOG_STYLE_INPUT, "Bahis", s, "Oyna", "Geri");
        }
        case D_CAS_BET:
        {
            new m = P[playerid][pInMek];
            if(m == -1 || !MkUsed[m] || MkType[m] != MK_CASINO) return 1;
            if(!response) return ShowCasino(playerid);
            new bet = strval(inputtext);
            if(bet < 10 || bet > 50000) { SendClientMessage(playerid, C_RED, "Bahis 10 ile 50000 arasinda olmali."); return ShowCasino(playerid); }
            if(bet > GetPlayerMoney(playerid)) { SendClientMessage(playerid, C_RED, "Yeterli nakit paran yok."); return ShowCasino(playerid); }
            CasinoPlay(playerid, P[playerid][pTmp], bet);
        }
        case D_BAR, D_DANS, D_BERBER:
        {
            if(response) SrvBasla(playerid, P[playerid][pTmp], listitem);
        }
        case D_MULK_AL:
        {
            if(!response) return 1;
            new id = P[playerid][pTmp];
            if(NearProp(playerid) != id) return SendClientMessage(playerid, C_RED, "Mulkten uzaklastin.");
            BuyProp(playerid, id);
        }
    }
    return 1;
}

public OnPlayerPickUpPickup(playerid, pickupid)
{
    if(!P[playerid][pLogged] || P[playerid][pMode] != 0) return 1;
    new now = GetTickCount();
    if(now - P[playerid][pLastTick] < PICK_WAIT) return 1;

    for(new m = 0; m < MAX_MEKAN; m++)
    {
        if(!MkUsed[m]) continue;
        if(pickupid == MkPickOut[m])
        {
            P[playerid][pLastTick] = now;
            MekanEnter(playerid, m);
            return 1;
        }
        if(pickupid == MkPickIn[m])
        {
            P[playerid][pLastTick] = now;
            if(P[playerid][pInMek] == m) MekanExit(playerid);
            return 1;
        }
        if(pickupid == MkPickAlim[m])
        {
            P[playerid][pLastTick] = now;
            OpenMekanMenu(playerid, m);
            return 1;
        }
        if(pickupid == MkPickRec[m])
        {
            P[playerid][pLastTick] = now;
            RecruitJoin(playerid, MkDept[m]);
            return 1;
        }
        if(pickupid == MkPickCloth[m])
        {
            P[playerid][pLastTick] = now;
            ClothesToggle(playerid, m);
            return 1;
        }
    }
    for(new a = 0; a < MAX_ATM; a++)
    {
        if(AtmUsed[a] && pickupid == AtmPick[a])
        {
            P[playerid][pLastTick] = now;
            if(!P[playerid][pAtmIn]) ShowAtm(playerid);
            return 1;
        }
    }
    if(pickupid == KrPickup)
    {
        P[playerid][pLastTick] = now;
        if(!KrDurum[playerid]) KrBasla(playerid);
        return 1;
    }
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(!PrUsed[i]) continue;
        if(pickupid == PrPickup[i])
        {
            P[playerid][pLastTick] = now;
            if(!PrOwner[i][0])
            {
                new s[160];
                format(s, sizeof s, "{FFFFFF}%s #%d\n\nFiyat: {33CC33}$%d{FFFFFF}\nSatin almak istiyor musun?", PtName[PrType[i]], i, PrPrice[i]);
                P[playerid][pTmp] = i;
                ShowPlayerDialog(playerid, D_MULK_AL, DIALOG_STYLE_MSGBOX, "Satilik Mulk", s, "Satin Al", "Iptal");
            }
            else EnterProp(playerid, i);
            return 1;
        }
        if(pickupid == PrExit[i])
        {
            P[playerid][pLastTick] = now;
            if(P[playerid][pInProp] == i) ExitProp(playerid);
            return 1;
        }
    }
    return 1;
}

// =====================================================
//  KOMUTLAR
// =====================================================
public OnPlayerCommandText(playerid, cmdtext[])
{
    if(!P[playerid][pLogged]) { SendClientMessage(playerid, C_GREY, "Once giris yapmalisin."); return 1; }
    if(KazaDurum[playerid] && P[playerid][pLevel] < 5) { SendClientMessage(playerid, C_GREY, "Kaza gecirdin, biraz bekle."); return 1; }
    if(P[playerid][pMode] != 0) { SendClientMessage(playerid, C_GREY, "Once acik menuyu kapat."); return 1; }

    new cmd[32], prm[128], s[200], a[32], b[32], c[32];
    new Float:x, Float:y, Float:z;
    SplitCmd(cmdtext, cmd, prm);
    GetField(prm, 0, a);
    GetField(prm, 1, b);
    GetField(prm, 2, c);

    if(EkKomut(playerid, cmd, prm)) return 1;
    if(Ek2Komut(playerid, cmd, prm)) return 1;
    // ---------- Rapor / Modifiye / yeni admin komutlari ----------
    if(!strcmp(cmd, "/rapor", true))
    {
        if(!prm[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /rapor [mesaj]");
        return AddRapor(playerid, prm);
    }
    if(P[playerid][pJail] > 0 && P[playerid][pLevel] < 5) return SendClientMessage(playerid, C_RED, "Hapiste komut kullanamazsin (sadece /rapor).");
    if(!strcmp(cmd, "/modifiye", true))
    {
        new m = NearMod(playerid, 6.0);
        if(m == -1) return SendClientMessage(playerid, C_RED, "Bir modifiye atolyesinde olmalisin (haritadaki ingiliz anahtari).");
        if(!ModOpen(playerid, m)) return SendClientMessage(playerid, C_RED, "Aracin surucu koltugunda olmalisin.");
        return 1;
    }
    if(!strcmp(cmd, "/modiekle", true))
    {
        if(!Need(playerid, 13)) return 1;
        if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return SendClientMessage(playerid, C_RED, "Acik havada olmalisin.");
        new id = -1;
        for(new i = 0; i < MAX_MOD; i++) if(!ModUsed[i]) { id = i; break; }
        if(id == -1) return SendClientMessage(playerid, C_RED, "Modifiye limiti dolu.");
        GetPlayerPos(playerid, ModX[id], ModY[id], ModZ[id]);
        ModUsed[id] = true;
        RefreshMod(id);
        SaveMods();
        P[playerid][pModLast] = 1;
        AddLog(playerid, "modiekle", "atolye");
        format(s, sizeof s, "Modifiye atolyesi #%d eklendi (haritada gorunur). Aracla icine gir.", id);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/modisil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = a[0] ? strval(a) : NearMod(playerid, 8.0);
        if(id < 0 || id >= MAX_MOD || !ModUsed[id]) return SendClientMessage(playerid, C_GREY, "Kullanim: /modisil [id]  (yanindaysan id gerekmez)");
        ModUsed[id] = false;
        RefreshMod(id);
        SaveMods();
        return SendClientMessage(playerid, C_GREEN, "Modifiye atolyesi silindi.");
    }
    if(!strcmp(cmd, "/modiler", true))
    {
        if(!Need(playerid, 13)) return 1;
        for(new i = 0; i < MAX_MOD; i++)
        {
            if(!ModUsed[i]) continue;
            format(s, sizeof s, "Atolye #%d  (%.1f, %.1f, %.1f)", i, ModX[i], ModY[i], ModZ[i]);
            SendClientMessage(playerid, C_BLUE, s);
        }
        return 1;
    }
    if(!strcmp(cmd, "/jetpack", true))
    {
        if(!Need(playerid, 11)) return 1;
        return ToggleJet(playerid);
    }
    if(!strcmp(cmd, "/esp", true))
    {
        if(!Need(playerid, 11)) return 1;
        return ToggleEsp(playerid);
    }
    if(!strcmp(cmd, "/gorunmez", true) || !strcmp(cmd, "/vanish", true))
    {
        if(!Need(playerid, 11)) return 1;
        return ToggleGhost(playerid);
    }
    if(!strcmp(cmd, "/jail", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a), m = strval(b);
        if(!ValidTarget(t) || m < 1 || m > 120) return SendClientMessage(playerid, C_GREY, "Kullanim: /jail [id] [dakika 1-120]");
        if(t != playerid && P[t][pLevel] > P[playerid][pLevel]) return SendClientMessage(playerid, C_RED, "Senden yuksek level admine islem yapamazsin.");
        return JailPlayer(playerid, t, m);
    }
    if(!strcmp(cmd, "/unjail", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t) || !P[t][pJail]) return SendClientMessage(playerid, C_GREY, "Kullanim: /unjail [id]");
        return UnJail(t);
    }

    // ---------- NPC ve hiz limiti (Level 13) ----------
    if(!strcmp(cmd, "/npctasi", true))
    {
        if(!Need(playerid, 13)) return 1;
        new m = P[playerid][pInMek];
        if(m < 0 || m >= MAX_MEKAN) return SendClientMessage(playerid, C_RED, "NPC'nin oldugu mekanin ICINDE ol.");
        new k = strval(a) - 1;
        if(k < 0 || k >= NPC_PER || !NpcUsed[m * NPC_PER + k])
        {
            for(new i = 0; i < NPC_PER; i++)
            {
                new n = m * NPC_PER + i;
                if(!NpcUsed[n]) continue;
                format(s, sizeof s, "%d) %s - %.0f m", i + 1, NpcAd[NpcType[n]], GetPlayerDistanceFromPoint(playerid, NpcX[n], NpcY[n], NpcZ[n]));
                SendClientMessage(playerid, C_WHITE, s);
            }
            return SendClientMessage(playerid, C_GREY, "/npctasi [no] : o NPC durdugun yere ve baktigin yone tasinir.");
        }
        new n = m * NPC_PER + k, Float:ang;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        NyVar[n] = true; NyPre[n] = MkPre[m];
        NyX[n] = x; NyY[n] = y; NyZ[n] = z; NyA[n] = ang;
        SaveNpcYer();
        NpcMekan(m);
        SetPlayerPos(playerid, FrontX(x, ang, -1.2), FrontY(y, ang, -1.2), z);
        return SendClientMessage(playerid, C_GREEN, "NPC tasindi ve kaydedildi.");
    }
    if(!strcmp(cmd, "/hizlimit", true))
    {
        if(!Need(playerid, 13)) return 1;
        new lim = strval(a), Float:r = float(strval(b));
        if(lim < 10 || lim > 300 || r < 10.0 || r > 1000.0) return SendClientMessage(playerid, C_GREY, "Kullanim: /hizlimit [km/h 10-300] [alan metre 10-1000]");
        if(GetPlayerInterior(playerid) != 0) return SendClientMessage(playerid, C_RED, "Acik havada olmalisin.");
        for(new i = 0; i < MAX_HZ; i++)
        {
            if(HzUsed[i]) continue;
            GetPlayerPos(playerid, x, y, z);
            HzUsed[i] = true; HzLim[i] = lim; HzX[i] = x; HzY[i] = y; HzR[i] = r;
            SaveHz();
            format(s, sizeof s, "Hiz bolgesi #%d: %d km/h, %.0f metre.", i, lim, r);
            return SendClientMessage(playerid, C_GREEN, s);
        }
        return SendClientMessage(playerid, C_RED, "Hiz bolgesi limiti dolu.");
    }
    if(!strcmp(cmd, "/hizsil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new cnt = 0;
        GetPlayerPos(playerid, x, y, z);
        for(new i = 0; i < MAX_HZ; i++)
            if(HzUsed[i] && IsPlayerInRangeOfPoint(playerid, HzR[i], HzX[i], HzY[i], z)) { HzUsed[i] = false; cnt++; }
        SaveHz();
        format(s, sizeof s, "%d hiz bolgesi silindi.", cnt);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- Genel ----------
    if(!strcmp(cmd, "/benzin", true)) return BzKomut(playerid);
    if(!strcmp(cmd, "/benzincagir", true)) return BzCagir(playerid);
    if(!strcmp(cmd, "/kurye", true)) return KrBasla(playerid);
    if(!strcmp(cmd, "/kuryebitir", true))
    {
        if(!KrBitir(playerid, "Isi biraktin")) SendClientMessage(playerid, C_GREY, "Kurye olarak calismiyorsun.");
        return 1;
    }
    if(!strcmp(cmd, "/konumum", true))
    {
        if(!Need(playerid, 12)) return 1;
        new Float:ka;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ka);
        format(s, sizeof s, "Konum: %.1f, %.1f, %.1f (aci %.1f)", x, y, z, ka);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/yardim", true))
    {
        SendClientMessage(playerid, C_RED, "=== DUKTUR RP KOMUTLAR ===");
        SendClientMessage(playerid, C_WHITE, "Kurye isi: /kurye /kuryebitir (haritadaki kamyon ikonu)");
        SendClientMessage(playerid, C_WHITE, "/telefon /anim /canta /bakkal /kemer /meslekler /isbasi /isbitir /ehliyet /baliksat");
        SendClientMessage(playerid, C_WHITE, "Polis: /kelepce /kelepcecoz /ustara /ceza /aranan /arananlar /tutukla | Doktor: /kaldir | /soygun");
        SendClientMessage(playerid, C_WHITE, "Benzin: /benzin (benzinlikte) /benzincagir (yolda kalinca)");
        SendClientMessage(playerid, C_WHITE, "/meslek /depler /istifa /galeri /para /belgeler /mekanlar /alim /kumar");
        SendClientMessage(playerid, C_WHITE, "Ev/Mulk: /satinal /mulksat /gir /cik /mulklerim /mulkkilit");
        SendClientMessage(playerid, C_WHITE, "Banka (sadece ATM yaninda): /banka /yatir [miktar|hepsi] /cek [miktar|hepsi]");
        SendClientMessage(playerid, C_WHITE, "/rapor [mesaj] - adminlere yaz | /modifiye - atolyede arac modifiye");
        SendClientMessage(playerid, C_WHITE, "Arac: /araclarim /aracgetir /aracbul /aracpark /arackilit /aracsat [no]");
        SendClientMessage(playerid, C_WHITE, "Yeni: /seviye /kod [kod] /kimlik [id] /kirala /kirabitir /fatura /faturaode /borsa /hisseal /hissesat /portfoy /mekanal /mekansat /mekankasa");
        SendClientMessage(playerid, C_WHITE, "Polis: /radar /kacakara [id] | Illegal: /topla /kacaksat | Admin: /kodolustur /kodsil /banlist /unban /gecmis /kopya /kiralikyeri");
        SendClientMessage(playerid, C_WHITE, "Ekonomi: /paragonder [id] [miktar] | /gunluk | /takas [id] [arac no] [fiyat] [onun arac no] | /takaskabul /takasred");
        SendClientMessage(playerid, C_WHITE, "GPS: haritada bir yeri isaretle, mesafe ve kirmizi yol cikar. Kapatmak: /gpskapat");
        SendClientMessage(playerid, C_WHITE, "Barmen, dansoz, berber: yanina yaklas (tekrar menu: /konus)");
        SendClientMessage(playerid, C_GREY, "Binalara, markete ve kumar odasina yuruyerek (oka) girilir. Haritada hepsi gorunur.");
        SendClientMessage(playerid, C_GREY, "Departmana katilmak: bina girisinin yanindaki ALIM noktasi (alim aciksa). Lider/admin: /alimac /alimkapat");
        if(P[playerid][pLevel] >= 5) SendClientMessage(playerid, C_BLUE, "Admin: /panel /ahelp /duty");
        return 1;
    }
    if(!strcmp(cmd, "/para", true))
    {
        format(s, sizeof s, "Cuzdan: $%d | Banka: $%d | Meslek: %s (rutbe %d) | Level: %d", GetPlayerMoney(playerid), P[playerid][pBank], DeptName[P[playerid][pDept]], P[playerid][pRank], P[playerid][pLevel]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/belgeler", true))
    {
        new cnt = 0;
        for(new i = 0; i < 6; i++)
            if(P[playerid][pDocs] & (1 << i))
            {
                format(s, sizeof s, "Belge: %s", DocName[i]);
                SendClientMessage(playerid, C_BLUE, s);
                cnt++;
            }
        if(!cnt) SendClientMessage(playerid, C_GREY, "Hic belgen yok. Belediyeden alabilirsin.");
        return 1;
    }
    if(!strcmp(cmd, "/banka", true))
    {
        if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "Banka islemleri sadece ATM yaninda yapilir. Haritadaki ATM isaretine git.");
        return ShowAtm(playerid);
    }
    if(!strcmp(cmd, "/yatir", true))
    {
        if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "Bu islem sadece ATM yaninda yapilabilir.");
        return AtmYatir(playerid, ParseMoney(a, GetPlayerMoney(playerid)));
    }
    if(!strcmp(cmd, "/cek", true))
    {
        if(NearAtm(playerid) == -1) return SendClientMessage(playerid, C_RED, "Bu islem sadece ATM yaninda yapilabilir.");
        return AtmCek(playerid, ParseMoney(a, P[playerid][pBank]));
    }
    if(!strcmp(cmd, "/mekanlar", true))
    {
        for(new i = 0; i < MAX_MEKAN; i++)
        {
            if(!MkUsed[i]) continue;
            new tn[8];
            if(MkType[i] == MK_DEPT) format(tn, sizeof tn, "Kurum");
            else if(MkType[i] == MK_MARKET) format(tn, sizeof tn, "Market");
            else if(MkType[i] == MK_CLUB) format(tn, sizeof tn, "Club");
            else if(MkType[i] == MK_BERBER) format(tn, sizeof tn, "Berber");
            else if(MkType[i] == MK_SILAH) format(tn, sizeof tn, "Silah");
            else format(tn, sizeof tn, "Kumar");
            format(s, sizeof s, "[%d] %s (%s)", i, MkName[i], tn);
            SendClientMessage(playerid, C_BLUE, s);
        }
        return 1;
    }
    if(!strcmp(cmd, "/alim", true) || !strcmp(cmd, "/kumar", true))
    {
        new m = P[playerid][pInMek];
        if(m == -1 || !MkUsed[m]) return SendClientMessage(playerid, C_RED, "Once bir binanin/marketin/kumar odasinin icine gir.");
        return OpenMekanMenu(playerid, m);
    }
    if(!strcmp(cmd, "/meslek", true))
    {
        new d = P[playerid][pDept];
        format(s, sizeof s, "Meslegin: %s (rutbe %d) | Maas: $%d", DeptName[d], P[playerid][pRank], DeptPay[d] + P[playerid][pRank] * 250);
        SendClientMessage(playerid, C_BLUE, s);
        return SendClientMessage(playerid, C_GREY, "Katilmak icin binanin yanindaki ALIM noktasina git (alim aciksa). Liste: /depler | Ayrilmak: /istifa");
    }
    if(!strcmp(cmd, "/istifa", true))
    {
        new d = P[playerid][pDept];
        if(d == 0) return SendClientMessage(playerid, C_GREY, "Zaten sivilsin.");
        if(DeptLeader[d][0] && !strcmp(DeptLeader[d], PN[playerid], true)) { DeptLeader[d][0] = 0; SaveDepts(); }
        if(P[playerid][pSkin] == DeptSkin[d] && !P[playerid][pDuty]) { P[playerid][pSkin] = P[playerid][pCiv]; SetPlayerSkin(playerid, P[playerid][pCiv]); }
        P[playerid][pDept] = 0;
        P[playerid][pRank] = 0;
        SavePlayer(playerid);
        return SendClientMessage(playerid, C_GREEN, "Departmandan istifa ettin, artik sivilsin.");
    }
    if(!strcmp(cmd, "/alimac", true)) return AlimCmd(playerid, a, true);
    if(!strcmp(cmd, "/alimkapat", true)) return AlimCmd(playerid, a, false);
    if(!strcmp(cmd, "/depler", true))
    {
        for(new i = 0; i < MAX_DEPTS; i++)
        {
            if(!DeptUsed[i]) continue;
            format(s, sizeof s, "[%d] %s | Maas $%d | Lider: %s | Alim: %s", i, DeptName[i], DeptPay[i], DeptLeader[i][0] ? DeptLeader[i] : "yok", DeptAlim[i] ? "ACIK" : "KAPALI");
            SendClientMessage(playerid, C_BLUE, s);
        }
        return 1;
    }
    if(!strcmp(cmd, "/galeri", true)) return OpenGallery(playerid);
    if(!strcmp(cmd, "/galeriyeri", true))
    {
        if(!Need(playerid, 13)) return 1;
        if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return SendClientMessage(playerid, C_RED, "Acik havada olmalisin.");
        GetPlayerPos(playerid, GAL_X, GAL_Y, GAL_Z);
        new File:h = fopen("galeri.cfg", io_write);
        if(h)
        {
            format(s, sizeof s, "%f %f %f", GAL_X, GAL_Y, GAL_Z);
            fwrite(h, s);
            fclose(h);
        }
        GalYenile();
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i) && P[i][pLogged]) SetPlayerMapIcon(i, MI_GALERI_SLOT, GAL_X, GAL_Y, GAL_Z, MI_GALERI, 0, MAPICON_GLOBAL);
        return SendClientMessage(playerid, C_GREEN, "Galeri buraya tasindi ve kaydedildi.");
    }

    // ---------- Sahipli araclar ve GPS ----------
    if(!strcmp(cmd, "/konus", true))
    {
        new n = NpcBul(playerid);
        if(n == -1 || SrvNpc[playerid] != -1) return SendClientMessage(playerid, C_RED, "Yakininda konusacak kimse yok.");
        NpcSon[playerid] = n;
        return NpcMenu(playerid, n);
    }
    if(!strcmp(cmd, "/gpskapat", true))
    {
        GpsStop(playerid);
        return SendClientMessage(playerid, C_GREEN, "GPS kapatildi.");
    }
    if(!strcmp(cmd, "/araclarim", true))
    {
        new no = 0, nm[24], Float:ox, Float:oy, Float:oz;
        SendClientMessage(playerid, C_RED, "=== ARACLARIM ===");
        for(new i = 0; i < MAX_OWN; i++)
        {
            if(!OvMine(playerid, i)) continue;
            ox = OvX[i]; oy = OvY[i]; oz = OvZ[i];
            if(OvVeh[i]) GetVehiclePos(OvVeh[i], ox, oy, oz);
            OvName(OvModel[i], nm);
            format(s, sizeof s, "%d) %s - %.0f m uzakta - %s", ++no, nm, GetPlayerDistanceFromPoint(playerid, ox, oy, oz), OvLock[i] ? ("Kilitli") : ("Acik"));
            SendClientMessage(playerid, C_WHITE, s);
        }
        if(!no) return SendClientMessage(playerid, C_GREY, "Kayitli aracin yok. Arac almak icin /galeri");
        return SendClientMessage(playerid, C_GREY, "/aracgetir /aracbul /arackilit /aracsat [no] | /aracpark");
    }
    if(!strcmp(cmd, "/aracgetir", true))
    {
        if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
            return SendClientMessage(playerid, C_RED, "Yaya ve acik havada olmalisin.");
        new i = OvPick(playerid, a);
        if(i == -1) return 1;
        if(OvOccupied(i, playerid)) return SendClientMessage(playerid, C_RED, "Aracin icinde biri var.");
        new Float:ang;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        new Float:nx = FrontX(x, ang, 4.0), Float:ny = FrontY(y, ang, 4.0);
        if(OvVeh[i])
        {
            SetVehicleVirtualWorld(OvVeh[i], 0);
            LinkVehicleToInterior(OvVeh[i], 0);
            SetVehiclePos(OvVeh[i], nx, ny, z + 0.5);
            SetVehicleZAngle(OvVeh[i], ang + 90.0);
        }
        else if(!OvSpawn(i, nx, ny, z + 0.5, ang + 90.0)) return SendClientMessage(playerid, C_RED, "Arac olusturulamadi.");
        return SendClientMessage(playerid, C_GREEN, "Aracin yanina getirildi.");
    }
    if(!strcmp(cmd, "/aracbul", true))
    {
        new i = OvPick(playerid, a);
        if(i == -1) return 1;
        x = OvX[i]; y = OvY[i]; z = OvZ[i];
        if(OvVeh[i]) GetVehiclePos(OvVeh[i], x, y, z);
        GpsSet(playerid, x, y, z, 1);
        return SendClientMessage(playerid, C_GREEN, "Aracin haritada kirmizi noktayla isaretlendi.");
    }
    if(!strcmp(cmd, "/aracpark", true))
    {
        new v = GetPlayerVehicleID(playerid);
        if(!v || GetPlayerState(playerid) != PLAYER_STATE_DRIVER || !VehOwn[v] || !OvMine(playerid, VehOwn[v] - 1))
            return SendClientMessage(playerid, C_RED, "Kendi aracinin surucu koltugunda olmalisin.");
        if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return SendClientMessage(playerid, C_RED, "Acik havada olmalisin.");
        new i = VehOwn[v] - 1;
        GetVehiclePos(v, OvX[i], OvY[i], OvZ[i]);
        GetVehicleZAngle(v, OvA[i]);
        SaveVehs();
        return SendClientMessage(playerid, C_GREEN, "Park yeri kaydedildi. Oyuna girince aracin burada olur.");
    }
    if(!strcmp(cmd, "/arackilit", true))
    {
        new i = -1;
        if(a[0]) { i = OvPick(playerid, a); if(i == -1) return 1; }
        else
        {
            // numara yazilmazsa en yakindaki kendi araci (10 m)
            new Float:best = 10.0, Float:ox, Float:oy, Float:oz;
            for(new k = 0; k < MAX_OWN; k++)
            {
                if(!OvMine(playerid, k) || !OvVeh[k]) continue;
                GetVehiclePos(OvVeh[k], ox, oy, oz);
                new Float:d = GetPlayerDistanceFromPoint(playerid, ox, oy, oz);
                if(d < best) { best = d; i = k; }
            }
            if(i == -1) return SendClientMessage(playerid, C_RED, "Yakininda aracin yok. /arackilit [no]");
        }
        OvLock[i] = !OvLock[i];
        OvLockApply(i);
        SaveVehs();
        return SendClientMessage(playerid, C_GREEN, OvLock[i] ? ("Arac kilitlendi.") : ("Arac kilidi acildi."));
    }
    if(!strcmp(cmd, "/aracsat", true))
    {
        if(!a[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /aracsat [no]");
        new i = OvPick(playerid, a);
        if(i == -1) return 1;
        new nm[24], pay = OvPrice(OvModel[i]) / 2;
        OvName(OvModel[i], nm);
        if(!b[0] || strcmp(b, "onay", true))
        {
            format(s, sizeof s, "%s $%d karsiliginda satilacak. Onaylamak icin: /aracsat %d onay", nm, pay, strval(a));
            return SendClientMessage(playerid, C_GREY, s);
        }
        if(OvOccupied(i, -1)) return SendClientMessage(playerid, C_RED, "Satmadan once aractan inilmeli.");
        if(OvVeh[i]) VehDestroy(OvVeh[i]);
        OvUsed[i] = false;
        GivePlayerMoney(playerid, pay);
        SaveVehs();
        SavePlayer(playerid);
        format(s, sizeof s, "%s satildi. +$%d", nm, pay);
        return SendClientMessage(playerid, C_GREEN, s);
    }

    // ---------- Ev / Mulk ----------
    if(!strcmp(cmd, "/satinal", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        return BuyProp(playerid, id);
    }
    if(!strcmp(cmd, "/mulksat", true))
    {
        new id = NearProp(playerid);
        if(id == -1) id = P[playerid][pInProp];
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        return SellProp(playerid, id);
    }
    if(!strcmp(cmd, "/gir", true))
    {
        if(GetPlayerInterior(playerid) == 0 && GetPlayerVirtualWorld(playerid) == 0)
        {
            for(new m = 0; m < MAX_MEKAN; m++)
                if(MkUsed[m] && IsPlayerInRangeOfPoint(playerid, 3.5, MkX[m], MkY[m], MkZ[m])) return MekanEnter(playerid, m);
            new id = NearProp(playerid);
            if(id != -1) return EnterProp(playerid, id);
        }
        return SendClientMessage(playerid, C_RED, "Yakininda girilecek bir yer yok.");
    }
    if(!strcmp(cmd, "/cik", true))
    {
        if(P[playerid][pInMek] != -1) return MekanExit(playerid);
        if(P[playerid][pInProp] != -1) return ExitProp(playerid);
        return SendClientMessage(playerid, C_RED, "Bir yerin icinde degilsin.");
    }
    if(!strcmp(cmd, "/mulkkilit", true))
    {
        new id = P[playerid][pInProp];
        if(id == -1) id = NearProp(playerid);
        if(id == -1 || strcmp(PrOwner[id], PN[playerid], true)) return SendClientMessage(playerid, C_RED, "Kendi mulkunun yaninda veya icinde olmalisin.");
        PrLock[id] = !PrLock[id];
        SaveProps();
        return SendClientMessage(playerid, C_GREEN, PrLock[id] ? "Mulk KILITLENDI (sadece sen girebilirsin)." : "Mulk kilidi ACILDI (herkes girebilir).");
    }
    if(!strcmp(cmd, "/mulklerim", true))
    {
        new cnt = 0;
        for(new i = 0; i < MAX_PROPS; i++)
            if(PrUsed[i] && !strcmp(PrOwner[i], PN[playerid], true))
            {
                format(s, sizeof s, "Mulk #%d (%s) - Deger: $%d - %s", i, PtName[PrType[i]], PrPrice[i], PrLock[i] ? "Kilitli" : "Acik");
                SendClientMessage(playerid, C_BLUE, s);
                cnt++;
            }
        if(!cnt) SendClientMessage(playerid, C_GREY, "Hic mulkun yok.");
        return 1;
    }

    // ---------- Admin: Mulk ----------
    if(!strcmp(cmd, "/mulkekle", true))
    {
        if(!Need(playerid, 13)) return 1;
        new price = strval(a), tip = b[0] ? strval(b) : 0;
        if(price < 1 || tip < 0 || tip >= MULK_TIPS) return SendClientMessage(playerid, C_GREY, "Kullanim: /mulkekle [fiyat] [tip 0-4]  (0 Kucuk Ev, 1 Orta Ev, 2 Daire, 3 Villa, 4 Kosk)");
        new id = -1;
        for(new i = 0; i < MAX_PROPS; i++) if(!PrUsed[i]) { id = i; break; }
        if(id == -1) return SendClientMessage(playerid, C_RED, "Mulk limiti dolu.");
        GetPlayerPos(playerid, x, y, z);
        PrX[id] = x; PrY[id] = y; PrZ[id] = z;
        PrPrice[id] = price;
        PrType[id] = tip;
        PrLock[id] = 0;
        PrOwner[id][0] = 0;
        PrUsed[id] = true;
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulk #%d eklendi. Tip: %s | Fiyat: $%d (haritada gorunur)", id, PtName[tip], price);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mulksil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a);
        if(id < 0 || id >= MAX_PROPS || !PrUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz mulk ID.");
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p) && P[p][pInProp] == id) ExitProp(p);
        PrUsed[id] = false;
        PrOwner[id][0] = 0;
        RefreshProp(id);
        SaveProps();
        return SendClientMessage(playerid, C_GREEN, "Mulk silindi.");
    }
    if(!strcmp(cmd, "/mulkfiyat", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a), price = strval(b);
        if(id < 0 || id >= MAX_PROPS || !PrUsed[id] || price < 1) return SendClientMessage(playerid, C_GREY, "Kullanim: /mulkfiyat [id] [fiyat]");
        PrPrice[id] = price;
        RefreshProp(id);
        SaveProps();
        return SendClientMessage(playerid, C_GREEN, "Fiyat guncellendi.");
    }
    if(!strcmp(cmd, "/mulktip", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a), tip = strval(b);
        if(id < 0 || id >= MAX_PROPS || !PrUsed[id] || tip < 0 || tip >= MULK_TIPS) return SendClientMessage(playerid, C_GREY, "Kullanim: /mulktip [id] [0-4]");
        PrType[id] = tip;
        RefreshProp(id);
        SaveProps();
        return SendClientMessage(playerid, C_GREEN, "Mulk tipi guncellendi.");
    }

    // ---------- Admin: Mekan / Market / Kumar / ATM (Level 13) ----------
    if(!strcmp(cmd, "/marketekle", true) || !strcmp(cmd, "/kumarekle", true))
    {
        if(!Need(playerid, 13)) return 1;
        new isMarket = !strcmp(cmd, "/marketekle", true);
        if(!a[0]) return SendClientMessage(playerid, C_GREY, isMarket ? "Kullanim: /marketekle [isim_altcizgili]" : "Kullanim: /kumarekle [isim_altcizgili]");
        new Float:ang, nm[32];
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        format(nm, sizeof nm, "%s", a);
        UnderToSpace(nm);
        new id;
        if(isMarket) id = AddMekan(MK_MARKET, 0, IP_MARKET, SH_MARKET, nm, x, y, z, ang);
        else id = AddMekan(MK_CASINO, 0, IP_DRAGONS, SH_NONE, nm, x, y, z, ang);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Mekan limiti dolu.");
        SaveMekans();
        format(s, sizeof s, "Mekan #%d eklendi: %s (haritada gorunur, oka yurunce girilir).", id, nm);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mekansil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a);
        if(id < 0 || id >= MAX_MEKAN || !MkUsed[id]) return SendClientMessage(playerid, C_GREY, "Kullanim: /mekansil [id]  (liste: /mekanlar)");
        MekanRemove(id);
        return SendClientMessage(playerid, C_GREEN, "Mekan silindi.");
    }
    if(!strcmp(cmd, "/mekankonum", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a);
        if(id < 0 || id >= MAX_MEKAN || !MkUsed[id]) return SendClientMessage(playerid, C_GREY, "Kullanim: /mekankonum [id]  (giris noktasini bulundugun yere tasir)");
        new Float:ang;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        MkX[id] = x; MkY[id] = y; MkZ[id] = z; MkA[id] = ang;
        RefreshMekan(id);
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Mekan girisi buraya tasindi.");
    }
    if(!strcmp(cmd, "/alimkonum", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = P[playerid][pInMek];
        if(id == -1 || !MkUsed[id]) return SendClientMessage(playerid, C_RED, "Alim/kumar noktasini ayarlamak icin o mekanin ICINDE ol.");
        GetPlayerPos(playerid, x, y, z);
        MkAX[id] = x; MkAY[id] = y; MkAZ[id] = z;
        RefreshMekan(id);
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Alim/kumar noktasi buraya tasindi.");
    }
    if(!strcmp(cmd, "/kiyafetkonum", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = P[playerid][pInMek];
        if(id == -1 || !MkUsed[id] || MkType[id] != MK_DEPT) return SendClientMessage(playerid, C_RED, "Kiyafet noktasini ayarlamak icin bir departman binasinin ICINDE ol.");
        GetPlayerPos(playerid, x, y, z);
        MkCX[id] = x; MkCY[id] = y; MkCZ[id] = z;
        RefreshMekan(id);
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Kiyafet noktasi buraya tasindi.");
    }
    if(!strcmp(cmd, "/mekanint", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a), pre = strval(b);
        if(id < 0 || id >= MAX_MEKAN || !MkUsed[id] || pre < 0 || pre >= IP_COUNT)
            return SendClientMessage(playerid, C_GREY, "/mekanint [id] [0-11] 0Bld 1Polis 2FBI 3Ordu 4Hast 5Medya 6Market 7Dragons 8Caligula 9Alhambra 10PigPen 11Berber");
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p) && P[p][pInMek] == id) MekanExit(p);
        MkPre[id] = pre;
        MkAX[id] = IPAX[pre]; MkAY[id] = IPAY[pre]; MkAZ[id] = IPAZ[pre];
        RefreshMekan(id);
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Ic mekan degistirildi.");
    }
    if(!strcmp(cmd, "/mekanicon", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a), ic = strval(b);
        if(id < 0 || id >= MAX_MEKAN || !MkUsed[id] || ic < 1 || ic > 63) return SendClientMessage(playerid, C_GREY, "Kullanim: /mekanicon [id] [harita ikon no 1-63]");
        MkIcon[id] = ic;
        RefreshMekan(id);
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Harita ikonu guncellendi.");
    }
    if(!strcmp(cmd, "/mekangit", true))
    {
        if(!Need(playerid, 9)) return 1;
        new id = strval(a);
        if(id < 0 || id >= MAX_MEKAN || !MkUsed[id]) return SendClientMessage(playerid, C_GREY, "Kullanim: /mekangit [id]");
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        P[playerid][pInMek] = -1;
        P[playerid][pInProp] = -1;
        return SetPlayerPos(playerid, MkX[id], MkY[id] + 2.0, MkZ[id]);
    }
    if(!strcmp(cmd, "/atmekle", true))
    {
        if(!Need(playerid, 13)) return 1;
        GetPlayerPos(playerid, x, y, z);
        new id = AddAtm(x, y, z);
        if(id == -1) return SendClientMessage(playerid, C_RED, "ATM limiti dolu.");
        SaveAtms();
        format(s, sizeof s, "ATM #%d eklendi (haritada gorunur).", id);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/atmsil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = a[0] ? strval(a) : NearAtm(playerid);
        if(id < 0 || id >= MAX_ATM || !AtmUsed[id]) return SendClientMessage(playerid, C_GREY, "Kullanim: /atmsil [id]  (ATM'nin yanindaysan id gerekmez, liste: /atmler)");
        AtmUsed[id] = false;
        RefreshAtm(id);
        SaveAtms();
        return SendClientMessage(playerid, C_GREEN, "ATM silindi.");
    }
    if(!strcmp(cmd, "/atmler", true))
    {
        if(!Need(playerid, 13)) return 1;
        for(new i = 0; i < MAX_ATM; i++)
        {
            if(!AtmUsed[i]) continue;
            format(s, sizeof s, "ATM #%d  (%.1f, %.1f, %.1f)", i, AtmX[i], AtmY[i], AtmZ[i]);
            SendClientMessage(playerid, C_BLUE, s);
        }
        return 1;
    }

    // ---------- Admin: Departman (Level 12) ----------
    if(!strcmp(cmd, "/depkur", true))
    {
        if(!Need(playerid, 12)) return 1;
        new pay = strval(a), skin = strval(b);
        if(pay < 1 || !c[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /depkur [maas] [skin] [isim_altcizgili]  (bina bulundugun yere kurulur)");
        new id = -1;
        for(new i = 1; i < MAX_DEPTS; i++) if(!DeptUsed[i]) { id = i; break; }
        if(id == -1) return SendClientMessage(playerid, C_RED, "Departman limiti dolu.");
        SetDept(id, c, pay, skin);
        SaveDepts();
        new Float:ang, nm[32];
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        format(nm, sizeof nm, "%s", c);
        UnderToSpace(nm);
        new mk = AddMekan(MK_DEPT, id, IP_BELEDIYE, SH_BELEDIYE, nm, x, y, z, ang);
        if(mk != -1) SaveMekans();
        format(s, sizeof s, "Departman kuruldu: [%d] %s | Maas $%d | Bina: %s", id, c, pay, mk != -1 ? "bulundugun yere eklendi (haritada)" : "eklenemedi (mekan limiti)");
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/depkonum", true))
    {
        if(!Need(playerid, 12)) return 1;
        new d = strval(a);
        if(d < 1 || d >= MAX_DEPTS || !DeptUsed[d]) return SendClientMessage(playerid, C_GREY, "Kullanim: /depkonum [departman id]  (binayi bulundugun yere tasir, liste: /depler)");
        new Float:ang;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        new mk = -1;
        for(new i = 0; i < MAX_MEKAN; i++) if(MkUsed[i] && MkType[i] == MK_DEPT && MkDept[i] == d) { mk = i; break; }
        if(mk == -1)
        {
            new nm[32];
            format(nm, sizeof nm, "%s", DeptName[d]);
            UnderToSpace(nm);
            mk = AddMekan(MK_DEPT, d, IP_BELEDIYE, SH_BELEDIYE, nm, x, y, z, ang);
            if(mk == -1) return SendClientMessage(playerid, C_RED, "Mekan limiti dolu.");
        }
        else
        {
            MkX[mk] = x; MkY[mk] = y; MkZ[mk] = z; MkA[mk] = ang;
            RefreshMekan(mk);
        }
        SaveMekans();
        return SendClientMessage(playerid, C_GREEN, "Departman binasi buraya tasindi/eklendi.");
    }
    if(!strcmp(cmd, "/depsil", true))
    {
        if(!Need(playerid, 12)) return 1;
        new id = strval(a);
        if(id < 1 || id >= MAX_DEPTS || !DeptUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz departman ID (0 silinemez).");
        DeptUsed[id] = false;
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i) && P[i][pDept] == id) { P[i][pDept] = 0; P[i][pRank] = 0; }
        for(new m = 0; m < MAX_MEKAN; m++)
            if(MkUsed[m] && MkType[m] == MK_DEPT && MkDept[m] == id) MekanRemove(m);
        SaveDepts();
        return SendClientMessage(playerid, C_GREEN, "Departman ve binasi silindi.");
    }
    if(!strcmp(cmd, "/deptasima", true))
    {
        if(!Need(playerid, 12)) return 1;
        new t = strval(a), d = strval(b);
        if(!ValidTarget(t) || d < 0 || d >= MAX_DEPTS || !DeptUsed[d]) return SendClientMessage(playerid, C_GREY, "Kullanim: /deptasima [oyuncu id] [departman id]");
        P[t][pDept] = d;
        P[t][pRank] = 0;
        P[t][pSkin] = DeptSkin[d];
        SetPlayerSkin(t, DeptSkin[d]);
        return SendClientMessage(playerid, C_GREEN, "Oyuncu departmana tasindi.");
    }
    if(!strcmp(cmd, "/deprank", true) || !strcmp(cmd, "/setrank", true))
    {
        if(!Need(playerid, 12)) return 1;
        new t = strval(a), r = strval(b);
        if(!ValidTarget(t) || r < 0 || r > 9) return SendClientMessage(playerid, C_GREY, "Kullanim: /deprank [oyuncu id] [0-9]");
        P[t][pRank] = r;
        return SendClientMessage(playerid, C_GREEN, "Rutbe ayarlandi (her rutbe +$250 maas).");
    }
    if(!strcmp(cmd, "/depleader", true))
    {
        if(!Need(playerid, 12)) return 1;
        new t = strval(a);
        if(!ValidTarget(t) || P[t][pDept] == 0) return SendClientMessage(playerid, C_GREY, "Kullanim: /depleader [oyuncu id] (oyuncu bir departmanda olmali)");
        new d = P[t][pDept];
        strmid(DeptLeader[d], PN[t], 0, strlen(PN[t]), MAX_PLAYER_NAME);
        P[t][pRank] = 9;
        SaveDepts();
        return SendClientMessage(playerid, C_GREEN, "Departman lideri ayarlandi.");
    }
    if(!strcmp(cmd, "/setjob", true))
    {
        if(!Need(playerid, 12)) return 1;
        new t = strval(a), d = strval(b);
        if(!ValidTarget(t) || d < 0 || d >= MAX_DEPTS || !DeptUsed[d]) return SendClientMessage(playerid, C_GREY, "Kullanim: /setjob [id] [departman id] (liste: /depler)");
        P[t][pDept] = d;
        P[t][pSkin] = DeptSkin[d];
        SetPlayerSkin(t, DeptSkin[d]);
        return SendClientMessage(playerid, C_GREEN, "Meslek ayarlandi.");
    }

    // ---------- Duty / Panel ----------
    if(!strcmp(cmd, "/panel", true))
    {
        if(!Need(playerid, 5)) return 1;
        return OpenPanel(playerid);
    }
    if(!strcmp(cmd, "/duty", true))
    {
        if(!Need(playerid, 5)) return 1;
        if(!P[playerid][pDuty])
        {
            P[playerid][pDuty] = true;
            P[playerid][pOldSkin] = GetPlayerSkin(playerid);
            SetPlayerSkin(playerid, 17);
            SetPlayerColor(playerid, C_RED);
            DutyLabel[playerid] = Create3DTextLabel("ADMIN", C_RED, 0.0, 0.0, 0.0, 30.0, 0, 1);
            Attach3DTextLabelToPlayer(DutyLabel[playerid], playerid, 0.0, 0.0, 0.4);
            format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s artik gorevde (duty).", PN[playerid]);
            SendClientMessageToAll(C_WHITE, s);
        }
        else
        {
            P[playerid][pDuty] = false;
            SetPlayerSkin(playerid, P[playerid][pOldSkin]);
            SetPlayerColor(playerid, C_WHITE);
            Delete3DTextLabel(DutyLabel[playerid]);
            DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
            format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s gorevden ayrildi.", PN[playerid]);
            SendClientMessageToAll(C_WHITE, s);
        }
        return 1;
    }
    if(!strcmp(cmd, "/ahelp", true))
    {
        if(!Need(playerid, 5)) return 1;
        SendClientMessage(playerid, C_RED, "=== ADMIN KOMUTLARI ===");
        SendClientMessage(playerid, C_WHITE, "L5: /duty /panel | L6: /check | L8: /spectate /specoff");
        SendClientMessage(playerid, C_WHITE, "L9: /goto /bring /heal /armor | L10: /kick /mute /unmute /warn /freeze /unfreeze");
        SendClientMessage(playerid, C_WHITE, "L11: /ban /slay /revive /god /gorunmez /jetpack /esp /fly /car /dv /fix /flip /engine /vehlock /vehunlock");
        SendClientMessage(playerid, C_WHITE, "L10: /jail [id] [dk] /unjail [id] | L13: /modiekle /modisil /modiler | Oyuncu: /rapor /modifiye");
        SendClientMessage(playerid, C_WHITE, "L13: /npctasi [no] /hizlimit [kmh] [metre] /hizsil");
        SendClientMessage(playerid, C_WHITE, "L12: /depkur /depkonum /depsil /deptasima /deprank /depleader /setjob /alimac /alimkapat");
        SendClientMessage(playerid, C_WHITE, "L13: /mulkekle /mulksil /mulkfiyat /mulktip /weather /time /announce /givecash /setbank /giveweapon");
        SendClientMessage(playerid, C_WHITE, "L13 Mekan: /marketekle /kumarekle /mekansil /mekankonum /alimkonum /kiyafetkonum /mekanint /mekanicon /atmekle /atmsil /atmler | L9: /mekangit");
        SendClientMessage(playerid, C_WHITE, "L15: /setlevel /saveall /restart /shutdown");
        return 1;
    }

    // ---------- Admin: oyuncu ----------
    if(!strcmp(cmd, "/check", true))
    {
        if(!Need(playerid, 6)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /check [id]");
        format(s, sizeof s, "%s | Level %d (%s) | %s | Cuzdan $%d | Banka $%d | Ping %d | Uyari %d", PN[t], P[t][pLevel], LvlTitle[P[t][pLevel]], DeptName[P[t][pDept]], GetPlayerMoney(t), P[t][pBank], GetPlayerPing(t), P[t][pWarns]);
        return SendClientMessage(playerid, C_BLUE, s);
    }
    if(!strcmp(cmd, "/spectate", true))
    {
        if(!Need(playerid, 8)) return 1;
        new t = strval(a);
        if(!ValidTarget(t) || t == playerid) return SendClientMessage(playerid, C_GREY, "Kullanim: /spectate [id]");
        return SpecStart(playerid, t);
    }
    if(!strcmp(cmd, "/specoff", true))
    {
        if(!Need(playerid, 8)) return 1;
        if(!SpecStop(playerid)) return SendClientMessage(playerid, C_RED, "Izlemiyorsun.");
        return 1;
    }
    if(!strcmp(cmd, "/goto", true))
    {
        if(!Need(playerid, 9)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /goto [id]");
        GetPlayerPos(t, x, y, z);
        SetPlayerInterior(playerid, GetPlayerInterior(t));
        SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(t));
        return SetPlayerPos(playerid, x + 1.0, y, z);
    }
    if(!strcmp(cmd, "/bring", true))
    {
        if(!Need(playerid, 9)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /bring [id]");
        GetPlayerPos(playerid, x, y, z);
        SetPlayerInterior(t, GetPlayerInterior(playerid));
        SetPlayerVirtualWorld(t, GetPlayerVirtualWorld(playerid));
        return SetPlayerPos(t, x + 1.0, y, z);
    }
    if(!strcmp(cmd, "/heal", true))
    {
        if(!Need(playerid, 9)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /heal [id]");
        return SetPlayerHealth(t, 100.0);
    }
    if(!strcmp(cmd, "/armor", true))
    {
        if(!Need(playerid, 9)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /armor [id]");
        return SetPlayerArmour(t, 100.0);
    }
    if(!strcmp(cmd, "/kick", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /kick [id]");
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s sunucudan atildi.", PN[t]);
        SendClientMessageToAll(C_WHITE, s);
        AddLog(playerid, "kick", PN[t]);
        return Kick(t);
    }
    if(!strcmp(cmd, "/mute", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /mute [id]");
        P[t][pMuted] = true;
        StMute++; SaveStats(); AddLog(playerid, "mute", PN[t]);
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s susturuldu.", PN[t]);
        return SendClientMessageToAll(C_WHITE, s);
    }
    if(!strcmp(cmd, "/unmute", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /unmute [id]");
        P[t][pMuted] = false;
        return SendClientMessage(playerid, C_GREEN, "Susturma kaldirildi.");
    }
    if(!strcmp(cmd, "/warn", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /warn [id]");
        P[t][pWarns]++;
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s uyarildi (%d/3).", PN[t], P[t][pWarns]);
        SendClientMessageToAll(C_WHITE, s);
        if(P[t][pWarns] >= 3) { P[t][pWarns] = 0; Kick(t); }
        return 1;
    }
    if(!strcmp(cmd, "/freeze", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /freeze [id]");
        return TogglePlayerControllable(t, 0);
    }
    if(!strcmp(cmd, "/unfreeze", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /unfreeze [id]");
        return TogglePlayerControllable(t, 1);
    }
    if(!strcmp(cmd, "/ban", true))
    {
        if(!Need(playerid, 11)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /ban [id]");
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s yasaklandi.", PN[t]);
        SendClientMessageToAll(C_WHITE, s);
        StBan++; SaveStats(); AddLog(playerid, "ban", PN[t]);
        BanKaydet(t, PN[playerid]);
        return Ban(t);
    }
    if(!strcmp(cmd, "/slay", true))
    {
        if(!Need(playerid, 11)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /slay [id]");
        return SetPlayerHealth(t, 0.0);
    }
    if(!strcmp(cmd, "/revive", true))
    {
        if(!Need(playerid, 11)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /revive [id]");
        SetPlayerHealth(t, 100.0);
        return ClearAnimations(t);
    }
    if(!strcmp(cmd, "/god", true))
    {
        if(!Need(playerid, 11)) return 1;
        P[playerid][pGod] = !P[playerid][pGod];
        return SendClientMessage(playerid, C_GREEN, P[playerid][pGod] ? "God mode ACIK." : "God mode KAPALI.");
    }
    if(!strcmp(cmd, "/fly", true) || !strcmp(cmd, "/noclip", true))
    {
        if(!Need(playerid, 11)) return 1;
        P[playerid][pFly] = !P[playerid][pFly];
        if(P[playerid][pFly])
        {
            ApplyAnimation(playerid, "PARACHUTE", "PARA_float", 4.1, 1, 0, 0, 0, 0, 1);
            SendClientMessage(playerid, C_GREEN, "Ucus ACIK: kamera yonune joystick ile ilerle. Kosma tusu = hizli.");
        }
        else
        {
            ClearAnimations(playerid);
            SendClientMessage(playerid, C_GREEN, "Ucus KAPALI.");
        }
        return 1;
    }

    // ---------- Admin: arac ----------
    if(!strcmp(cmd, "/car", true))
    {
        if(!Need(playerid, 11)) return 1;
        new m = strval(a);
        if(m < 400 || m > 611) return SendClientMessage(playerid, C_GREY, "Kullanim: /car [400-611]");
        new Float:ang;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        new v = NewVeh(m, x + 3.0, y, z, ang, 0, 0);
        return PutPlayerInVehicle(playerid, v, 0);
    }
    if(!strcmp(cmd, "/dv", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        return VehDestroy(v);
    }
    if(!strcmp(cmd, "/fix", true) || !strcmp(cmd, "/repair", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        RepairVehicle(v);
        return SetVehicleHealth(v, 1000.0);
    }
    if(!strcmp(cmd, "/flip", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        new Float:ang;
        GetVehicleZAngle(v, ang);
        return SetVehicleZAngle(v, ang);
    }
    if(!strcmp(cmd, "/engine", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        new eng, lig, alm, dor, bon, boo, obj;
        GetVehicleParamsEx(v, eng, lig, alm, dor, bon, boo, obj);
        eng = (eng == 1) ? 0 : 1;
        return SetVehicleParamsEx(v, eng, lig, alm, dor, bon, boo, obj);
    }
    if(!strcmp(cmd, "/vehlock", true) || !strcmp(cmd, "/vehunlock", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        new eng, lig, alm, dor, bon, boo, obj;
        GetVehicleParamsEx(v, eng, lig, alm, dor, bon, boo, obj);
        dor = !strcmp(cmd, "/vehlock", true) ? 1 : 0;
        return SetVehicleParamsEx(v, eng, lig, alm, dor, bon, boo, obj);
    }

    // ---------- Admin: sunucu / ekonomi ----------
    if(!strcmp(cmd, "/weather", true))
    {
        if(!Need(playerid, 13)) return 1;
        CurWeather = strval(a);
        return SetWeather(CurWeather);
    }
    if(!strcmp(cmd, "/time", true))
    {
        if(!Need(playerid, 13)) return 1;
        CurHour = strval(a) % 24;
        return SetWorldTime(CurHour);
    }
    if(!strcmp(cmd, "/announce", true))
    {
        if(!Need(playerid, 13)) return 1;
        format(s, sizeof s, "~r~DUKTUR RP~n~~w~%s", prm);
        return GameTextForAll(s, 5000, 3);
    }
    if(!strcmp(cmd, "/givecash", true))
    {
        if(!Need(playerid, 13)) return 1;
        new t = strval(a), m = strval(b);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /givecash [id] [miktar]");
        return GivePlayerMoney(t, m);
    }
    if(!strcmp(cmd, "/setbank", true))
    {
        if(!Need(playerid, 13)) return 1;
        new t = strval(a), m = strval(b);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /setbank [id] [miktar]");
        P[t][pBank] = m;
        return SendClientMessage(playerid, C_GREEN, "Banka bakiyesi ayarlandi.");
    }
    if(!strcmp(cmd, "/giveweapon", true))
    {
        if(!Need(playerid, 13)) return 1;
        new t = strval(a), w = strval(b), am = strval(c);
        if(!ValidTarget(t) || w < 1 || w > 46) return SendClientMessage(playerid, C_GREY, "Kullanim: /giveweapon [id] [silah 1-46] [mermi]");
        return GivePlayerWeapon(t, w, am > 0 ? am : 100);
    }
    if(!strcmp(cmd, "/setlevel", true))
    {
        if(!Need(playerid, 15)) return 1;
        new t = strval(a), l = strval(b);
        if(!ValidTarget(t) || l < 0 || l > 15) return SendClientMessage(playerid, C_GREY, "Kullanim: /setlevel [id] [0-15]");
        P[t][pLevel] = l;
        SavePlayer(t);
        return SendClientMessage(playerid, C_GREEN, "Level ayarlandi.");
    }
    if(!strcmp(cmd, "/saveall", true))
    {
        if(!Need(playerid, 15)) return 1;
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
        SaveProps();
        SaveDepts();
        SaveMekans();
        SaveAtms();
        SaveMods();
        SaveStats();
        return SendClientMessage(playerid, C_GREEN, "Her sey kaydedildi.");
    }
    if(!strcmp(cmd, "/restart", true))
    {
        if(!Need(playerid, 15)) return 1;
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
        SaveProps();
        SaveDepts();
        SaveMods();
        SaveStats();
        return SendRconCommand("gmx");
    }
    if(!strcmp(cmd, "/shutdown", true))
    {
        if(!Need(playerid, 15)) return 1;
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
        SaveProps();
        SaveDepts();
        SaveMods();
        SaveStats();
        return SendRconCommand("exit");
    }

    SendClientMessage(playerid, C_GREY, "Bilinmeyen komut. /yardim");
    return 1;
}
