// DUKTUR RP v2 - SA-MP 0.3.7 (sadece a_samp gerekir)
// ASCII yazildi (Turkce karakter SA-MP'de bozuk gorunur).
// Hesaplar scriptfiles icine u_Ad.ini olarak kaydedilir.

#include <a_samp>
// Gorunmezlik icin: Pawn.RakNet.inc derleyicinin include klasorunde olmali,
// sunucuda da plugins/pawnraknet.so yuklu olmali.
#include <Pawn.RakNet>

#define OWNER_NAME   "Lebron_Clark"   // Bu nick otomatik Level 15 olur
#pragma tabsize 0

#define MAX_PROPS    40          // mulk.dat (harita ikon slotu 0-39)
#define MAX_DEPTS    12
#define MAX_MEKAN    36          // kurum binasi + market + kumar odasi (ikon slotu 40-75)
#define MAX_ATM      20          // ATM (ikon slotu 76-95)
#define GAL_CARS     12
#define UI_MAX       96
#define MULK_TIPS    5
#define PROP_LIMIT   2           // kisi basina en fazla mulk
#define IP_COUNT     9
#define MK_VW        100         // mekan sanal dunyasi = 100 + mekan id
#define ALIM_ADMIN_LVL 12        // alimi acip kapatabilen admin leveli (liderler de yapabilir)
#define PICK_WAIT    2000        // ok/pickup tekrar tetikleme bekleme suresi (ms)

#define MK_DEPT      1
#define MK_MARKET    2
#define MK_CASINO    3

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

#define GAL_X    1481.0
#define GAL_Y    -1750.0
#define GAL_Z    15.7

enum { D_NONE, D_REGISTER, D_LOGIN, D_AGE, D_GENDER, D_DEPT, D_ATM = 3101, D_ATM_INFO, D_ATM_CEK, D_ATM_YATIR, D_ALIM, D_CAS, D_CAS_BET, D_MULK_AL, D_DUYURU, D_PARA, D_BANKA }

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
forward SecTick();
forward NpcWalk();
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
        format(s, sizeof s, "%d %d %d %d %d %d %d %d %d %d %d", P[playerid][pHash], P[playerid][pLevel],
            GetPlayerMoney(playerid), P[playerid][pSkin], P[playerid][pAge], P[playerid][pGender],
            P[playerid][pDept], P[playerid][pRank], P[playerid][pBank], P[playerid][pDocs], P[playerid][pCiv]);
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
    return 1;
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
    if(!PrUsed[id]) return;
    SetPlayerMapIcon(playerid, id, PrX[id], PrY[id], PrZ[id], PrOwner[id][0] ? MI_PROP_SOLD : MI_PROP_FREE, 0, MAPICON_GLOBAL);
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
enum { IP_BELEDIYE, IP_POLIS, IP_FBI, IP_ORDU, IP_HASTANE, IP_MEDYA, IP_MARKET, IP_DRAGONS, IP_CALIGULA }
enum { SH_BELEDIYE, SH_POLIS, SH_FBI, SH_ORDU, SH_HASTANE, SH_MEDYA, SH_MARKET, SH_NONE }
enum { IK_HEAL, IK_ARMOR, IK_WEAPON, IK_DOC }

// Ic mekan sablonlari: interior id, giris noktasi (x,y,z,aci), alim/kumar noktasi (x,y,z)
new IPInt[IP_COUNT]      = {3,      6,      10,     1,      3,      3,      17,       10,      1};
new Float:IPX[IP_COUNT]  = {389.80, 246.78, 246.40, 285.80, 288.70, 288.70, -25.88,   2016.10, 2233.60};
new Float:IPY[IP_COUNT]  = {173.80, 63.90,  110.80, -40.00, 169.30, 169.30, -185.87,  1017.10, 1714.10};
new Float:IPZ[IP_COUNT]  = {1008.40, 1003.64, 1003.20, 1001.50, 1007.20, 1007.20, 1003.55, 996.88, 1012.40};
new Float:IPA[IP_COUNT]  = {90.0,   0.0,    0.0,    0.0,    0.0,    0.0,    0.0,      270.0,   180.0};
new Float:IPAX[IP_COUNT] = {386.80, 246.78, 246.40, 285.80, 288.70, 288.70, -25.88,   2019.10, 2233.60};
new Float:IPAY[IP_COUNT] = {173.80, 66.90,  113.80, -37.00, 172.30, 172.30, -182.87,  1017.10, 1711.10};
new Float:IPAZ[IP_COUNT] = {1008.40, 1003.64, 1003.20, 1001.50, 1007.20, 1007.20, 1003.55, 996.88, 1012.40};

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
    {SH_MARKET,   "Fotograf Makinesi",   600,   IK_WEAPON, 43, 36,  0}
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
    SetPlayerMapIcon(playerid, MI_ATM_BASE + a, AtmX[a], AtmY[a], AtmZ[a], MI_ATM, 0, MAPICON_GLOBAL);
}

stock ShowAllIcons(playerid)
{
    ShowPropIcons(playerid);
    for(new m = 0; m < MAX_MEKAN; m++) SetMekanIcon(playerid, m);
    for(new a = 0; a < MAX_ATM; a++) SetAtmIcon(playerid, a);
    SetPlayerMapIcon(playerid, MI_GALERI_SLOT, GAL_X, GAL_Y, GAL_Z, MI_GALERI, 0, MAPICON_GLOBAL);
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
    MkPickOut[m] = CreatePickup(1318, 1, MkX[m], MkY[m], MkZ[m], 0);
    if(MkType[m] == MK_MARKET) format(s, sizeof s, "%s\n{FFFFFF}Market - girmek icin oka yuru", MkName[m]);
    else if(MkType[m] == MK_CASINO) format(s, sizeof s, "%s\n{FFFFFF}Kumar odasi - girmek icin oka yuru", MkName[m]);
    else format(s, sizeof s, "%s\n{FFFFFF}Girmek icin oka yuru", MkName[m]);
    MkLabOut[m] = Create3DTextLabel(s, col, MkX[m], MkY[m], MkZ[m] + 0.8, 20.0, 0, 0);
    MkPickIn[m] = CreatePickup(1318, 1, IPX[pre], IPY[pre], IPZ[pre], vw);
    MkLabIn[m] = Create3DTextLabel("CIKIS\n{FFFFFF}Cikmak icin oka yuru veya /cik", col, IPX[pre], IPY[pre], IPZ[pre] + 0.8, 12.0, vw, 0);
    MkPickAlim[m] = CreatePickup(1239, 1, MkAX[m], MkAY[m], MkAZ[m], vw);
    if(MkType[m] == MK_CASINO) MkLabAlim[m] = Create3DTextLabel("KUMAR\n{FFFFFF}Yaklas veya /kumar", col, MkAX[m], MkAY[m], MkAZ[m] + 0.8, 12.0, vw, 0);
    else MkLabAlim[m] = Create3DTextLabel("SATIN AL\n{FFFFFF}Yaklas veya /alim", col, MkAX[m], MkAY[m], MkAZ[m] + 0.8, 12.0, vw, 0);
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
    return ShowShop(playerid, m);
}

stock BuyItem(playerid, i)
{
    new m = P[playerid][pShop];
    if(m < 0 || m >= MAX_MEKAN || !MkUsed[m]) return 1;
    if(ShopItems[i][itRestrict] && P[playerid][pDept] != MkDept[m])
        return SendClientMessage(playerid, C_RED, "Bu urun sadece bu kurumun personeline satilir.");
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
    new v = CreateVehicle(GCModel[i], GAL_X, GAL_Y, GAL_Z, 0.0, random(126), random(126), -1);
    SetVehicleVirtualWorld(v, 100 + playerid);
    P[playerid][pGalVeh] = v;
    P[playerid][pGalAng] = 0.0;
}

stock OpenGallery(playerid)
{
    if(P[playerid][pMode] != 0) return SendClientMessage(playerid, C_RED, "Once acik menuyu kapat.");
    if(P[playerid][pInProp] != -1 || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return SendClientMessage(playerid, C_RED, "Yaya ve acik havada olmalisin.");
    GetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    P[playerid][pMode] = 1;
    P[playerid][pGalIdx] = 0;
    SetPlayerVirtualWorld(playerid, 100 + playerid);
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
    if(v > 0 && v <= MAX_VEHICLES) { VehC1[v] = c1; VehC2[v] = c2; VehPJ[v] = 0; VehOwn[v] = 0; }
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
    OvApply(i, v);
    OvLockApply(i);
    return v;
}

// Tum arac silme islemleri buradan gecer (kayit silinmez, /aracgetir ile geri gelir)
stock VehDestroy(v)
{
    if(v > 0 && v <= MAX_VEHICLES && VehOwn[v])
    {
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
    OvUsed[i] = true;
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
//  GPS - haritada isaretlenen yere kalan mesafe
// =====================================================
new bool:GpsOn[MAX_PLAYERS], bool:GpsCp[MAX_PLAYERS], Float:GpsX[MAX_PLAYERS], Float:GpsY[MAX_PLAYERS];
new bool:GpsTdVar[MAX_PLAYERS], PlayerText:GpsTD[MAX_PLAYERS];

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
    if(d >= 1000.0) format(s, sizeof s, "~y~HEDEF~n~~w~%.1f km", d / 1000.0);
    else format(s, sizeof s, "~y~HEDEF~n~~w~%d m", floatround(d));
    if(!GpsTdVar[playerid])
    {
        GpsTD[playerid] = PTText(playerid, 88.0, 306.0, s, C_WHITE, 0.3, 2, 2);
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
    GpsUpdate(playerid);
}

public GpsTick()
{
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) GpsUpdate(i);
    return 1;
}

public OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
    if(P[playerid][pLogged]) GpsSet(playerid, fX, fY, fZ, 0);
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
        case 11: { StBan++; SaveStats(); AddLog(playerid, "ban", PN[t]); Ban(t); }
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

// Haritada en yakin 3 atolye gosterilir (ikon slotu 97-99)
stock ModIcons(playerid)
{
    new bool:used[MAX_MOD];
    for(new k = 0; k < 3; k++)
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
//  NPC (actor) SISTEMI  - npc.cfg
// =====================================================
#define MAX_NPC     80
#define NPC_TYPES   6
#define NPC_WALK    5
#define NPC_DANS    0
#define NPC_GUV     3
#define NPC_SIVIL   4
#define NPC_TICK    100     // hareket zamanlayicisi (ms)
#define NPC_HIZ     1.55    // WALK_civi hizi (m/sn). Hedefe varinca atliyorsa bu degeri ayarla
#define NPC_ALAN    5       // sivil/guvenlik icin varsayilan yurume mesafesi (metre)
#define NPC_DUSME   50      // araba carpinca toplam yerde kalma suresi (x100 ms)
#define NPC_KALKMA  18      // bunun son kismi ayaga kalkma (x100 ms)
#define NPC_CARPMA  12.0    // dusurmek icin en az arac hizi (km/h)
#define MAX_HZ      30

new const NpcKod[NPC_TYPES][10] = {"dans", "kumar", "barmen", "guvenlik", "sivil", "yuru"};
new const NpcSkin[NPC_TYPES][6] = {
    {63, 64, 85, 152, 178, 256},
    {46, 98, 113, 120, 147, 187},
    {171, 172, 194, 171, 172, 194},
    {163, 164, 163, 164, 163, 164},
    {7, 12, 21, 40, 55, 60},
    {9, 14, 23, 41, 59, 93}
};

new bool:NpcUsed[MAX_NPC], NpcId[MAX_NPC], NpcType[MAX_NPC], NpcSk[MAX_NPC], NpcVw[MAX_NPC], NpcAn[MAX_NPC];
new Float:NpcA[MAX_NPC], Float:NpcX[MAX_NPC], Float:NpcY[MAX_NPC], Float:NpcZ[MAX_NPC];
new Float:NpcX2[MAX_NPC], Float:NpcY2[MAX_NPC], Float:NpcZ2[MAX_NPC];
new Float:NpcR[MAX_NPC];                                            // yurume mesafesi (0 = sabit durur)
new Float:NpcCX[MAX_NPC], Float:NpcCY[MAX_NPC], Float:NpcCZ[MAX_NPC]; // su anki konum
new Float:NpcTX[MAX_NPC], Float:NpcTY[MAX_NPC], Float:NpcTZ[MAX_NPC]; // gidilen hedef
new bool:NpcYuru[MAX_NPC], NpcBekle[MAX_NPC], NpcDir[MAX_NPC], NpcDus[MAX_NPC], bool:NpcOnden[MAX_NPC];
new YolTip[MAX_PLAYERS];
// Sadece dansci kullanir
new const NpcDans[10][12] = {"STR_Loop_A", "strip_A", "strip_B", "STR_Loop_B", "strip_C", "strip_D", "STR_Loop_C", "strip_E", "strip_F", "strip_G"};
new bool:YolVar[MAX_PLAYERS], Float:YolX[MAX_PLAYERS], Float:YolY[MAX_PLAYERS], Float:YolZ[MAX_PLAYERS], YolVw[MAX_PLAYERS];

// A-B yolu tanimli mi?
stock bool:NpcYolMu(n)
{
    return (floatabs(NpcX2[n] - NpcX[n]) + floatabs(NpcY2[n] - NpcY[n]) >= 1.0);
}

stock NpcAnim(n)
{
    new a = NpcId[n];
    if(NpcDus[n] > 0)
    {
        if(NpcDus[n] > NPC_KALKMA)
        {
            if(NpcOnden[n]) ApplyActorAnimation(a, "PED", "KO_shot_front", 4.1, 0, 1, 1, 1, 0);
            else ApplyActorAnimation(a, "PED", "KO_skid_back", 4.1, 0, 1, 1, 1, 0);
        }
        else
        {
            if(NpcOnden[n]) ApplyActorAnimation(a, "PED", "getup", 4.1, 0, 1, 1, 1, 0);
            else ApplyActorAnimation(a, "PED", "getup_front", 4.1, 0, 1, 1, 1, 0);
        }
        return;
    }
    if(NpcYuru[n])
    {
        // yurume animasyonu NPC'yi kendisi ilerletir
        ApplyActorAnimation(a, "PED", "WALK_civi", 4.1, 1, 1, 1, 0, 0);
        return;
    }
    switch(NpcType[n])
    {
        case NPC_DANS: ApplyActorAnimation(a, "STRIP", NpcDans[NpcAn[n] % sizeof NpcDans], 4.1, 1, 0, 0, 0, 0);
        case 1: ApplyActorAnimation(a, "CASINO", "cards_loop", 4.1, 1, 0, 0, 0, 0);
        case 2: ApplyActorAnimation(a, "BAR", "Barserve_loop", 4.1, 1, 0, 0, 0, 0);
        case NPC_GUV: ApplyActorAnimation(a, "COP_AMBIENT", "Coplook_loop", 4.1, 1, 0, 0, 0, 0);
        case NPC_SIVIL, NPC_WALK: ApplyActorAnimation(a, "PED", "IDLE_chat", 4.1, 1, 0, 0, 0, 0);
    }
}

// Animasyonlarin oyuncuda yuklu olmasi gerekir
stock NpcPreload(playerid)
{
    ApplyAnimation(playerid, "STRIP", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "CASINO", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "BAR", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "COP_AMBIENT", "null", 4.1, 0, 0, 0, 0, 0);
    ApplyAnimation(playerid, "PED", "null", 4.1, 0, 0, 0, 0, 0);
}

stock NpcSpawn(n)
{
    NpcId[n] = CreateActor(NpcSk[n], NpcX[n], NpcY[n], NpcZ[n], NpcA[n]);
    SetActorVirtualWorld(NpcId[n], NpcVw[n]);
    SetActorInvulnerable(NpcId[n], 1);
    // sivil/guvenlik: konuldugu yerden baktigi yone dogru duz git-gel
    if((NpcType[n] == NPC_GUV || NpcType[n] == NPC_SIVIL) && NpcR[n] >= 1.0 && !NpcYolMu(n))
    {
        NpcX2[n] = FrontX(NpcX[n], NpcA[n], NpcR[n]);
        NpcY2[n] = FrontY(NpcY[n], NpcA[n], NpcR[n]);
        NpcZ2[n] = NpcZ[n];
    }
    NpcCX[n] = NpcX[n]; NpcCY[n] = NpcY[n]; NpcCZ[n] = NpcZ[n];
    NpcYuru[n] = false;
    NpcDus[n] = 0;
    NpcDir[n] = 0;
    NpcBekle[n] = 10 + random(30);
    NpcAnim(n);
}

public OnActorStreamIn(actorid, forplayerid)
{
    for(new n = 0; n < MAX_NPC; n++)
        if(NpcUsed[n] && NpcId[n] == actorid) { NpcAnim(n); break; }
    return 1;
}

stock SaveNpcs()
{
    new File:h = fopen("npc.cfg", io_write), s[160];
    if(!h) return;
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(!NpcUsed[n]) continue;
        format(s, sizeof s, "%d|%d|%d|%d|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.1f\r\n", n, NpcType[n], NpcSk[n], NpcVw[n],
            NpcX[n], NpcY[n], NpcZ[n], NpcA[n], NpcX2[n], NpcY2[n], NpcZ2[n], NpcR[n]);
        fwrite(h, s);
    }
    fclose(h);
}

stock LoadNpcs()
{
    new File:h = fopen("npc.cfg", io_read), line[160], v[24];
    if(!h) return;
    while(fread(h, line))
    {
        GetPiece(line, 0, v);
        if(!v[0]) continue;
        new n = strval(v);
        if(n < 0 || n >= MAX_NPC || NpcUsed[n]) continue;
        GetPiece(line, 1, v); NpcType[n] = strval(v);
        if(NpcType[n] < 0 || NpcType[n] >= NPC_TYPES) continue;
        GetPiece(line, 2, v); NpcSk[n] = strval(v);
        GetPiece(line, 3, v); NpcVw[n] = strval(v);
        GetPiece(line, 4, v); NpcX[n] = floatstr(v);
        GetPiece(line, 5, v); NpcY[n] = floatstr(v);
        GetPiece(line, 6, v); NpcZ[n] = floatstr(v);
        GetPiece(line, 7, v); NpcA[n] = floatstr(v);
        GetPiece(line, 8, v); NpcX2[n] = floatstr(v);
        GetPiece(line, 9, v); NpcY2[n] = floatstr(v);
        GetPiece(line, 10, v); NpcZ2[n] = floatstr(v);
        GetPiece(line, 11, v);
        if(v[0]) NpcR[n] = floatstr(v);
        else if(NpcType[n] == NPC_GUV || NpcType[n] == NPC_SIVIL) NpcR[n] = float(NPC_ALAN); // eski kayitlar da yurur
        else NpcR[n] = 0.0;
        NpcUsed[n] = true;
        NpcAn[n] = n;
        NpcSpawn(n);
    }
    fclose(h);
}

stock NpcAdd(type, Float:x, Float:y, Float:z, Float:a, vw, Float:alan = 0.0)
{
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(NpcUsed[n]) continue;
        NpcUsed[n] = true;
        NpcType[n] = type;
        NpcSk[n] = NpcSkin[type][random(6)];
        NpcX[n] = x; NpcY[n] = y; NpcZ[n] = z; NpcA[n] = a;
        NpcX2[n] = x; NpcY2[n] = y; NpcZ2[n] = z;
        NpcVw[n] = vw;
        NpcR[n] = alan;
        NpcAn[n] = random(sizeof NpcDans);
        NpcSpawn(n);
        return n;
    }
    return -1;
}

stock NpcNear(playerid, Float:range)
{
    new best = -1, Float:bd = range;
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(!NpcUsed[n] || NpcVw[n] != GetPlayerVirtualWorld(playerid)) continue;
        new Float:d = GetPlayerDistanceFromPoint(playerid, NpcCX[n], NpcCY[n], NpcCZ[n]);
        if(d < bd) { bd = d; best = n; }
    }
    return best;
}

// Arabanin carptigi NPC savrulur, yerde kalir, sonra ayaga kalkar
stock NpcDusur(n, Float:dx, Float:dy, Float:kmh)
{
    new Float:ang;
    GetActorFacingAngle(NpcId[n], ang);
    // araba onden mi arkadan mi geldi
    NpcOnden[n] = (dy * floatcos(ang, degrees) - dx * floatsin(ang, degrees) < 0.0);
    new Float:itme = 0.6 + kmh / 60.0;
    if(itme > 2.5) itme = 2.5;
    NpcCX[n] += dx * itme;
    NpcCY[n] += dy * itme;
    SetActorPos(NpcId[n], NpcCX[n], NpcCY[n], NpcCZ[n]);
    if(NpcOnden[n]) SetActorFacingAngle(NpcId[n], atan2(-dy, -dx) - 90.0);
    else SetActorFacingAngle(NpcId[n], atan2(dy, dx) - 90.0);
    NpcYuru[n] = false;
    NpcDus[n] = NPC_DUSME;
    NpcAnim(n);
}

stock NpcCarpma()
{
    new Float:vx, Float:vy, Float:vz, Float:px, Float:py, Float:pz;
    for(new p = 0; p < MAX_PLAYERS; p++)
    {
        if(!IsPlayerConnected(p) || GetPlayerState(p) != PLAYER_STATE_DRIVER) continue;
        new v = GetPlayerVehicleID(p);
        GetVehicleVelocity(v, vx, vy, vz);
        new Float:hiz = floatsqroot(vx * vx + vy * vy);
        if(hiz * 180.0 < NPC_CARPMA) continue;
        GetVehiclePos(v, px, py, pz);
        new Float:dx = vx / hiz, Float:dy = vy / hiz;
        new Float:menzil = 3.0 + hiz * 7.5; // hizlandikca biraz daha erken algilar
        for(new n = 0; n < MAX_NPC; n++)
        {
            if(!NpcUsed[n] || NpcDus[n] > 0 || NpcVw[n] != GetPlayerVirtualWorld(p)) continue;
            if(floatabs(NpcCZ[n] - pz) > 2.0) continue;
            new Float:rx = NpcCX[n] - px, Float:ry = NpcCY[n] - py;
            new Float:ileri = rx * dx + ry * dy;
            new Float:yan = floatabs(rx * dy - ry * dx);
            if(ileri < -0.5 || ileri > menzil || yan > 1.5) continue;
            NpcDusur(n, dx, dy, hiz * 180.0);
            PlayerPlaySound(p, 1130, 0.0, 0.0, 0.0);
        }
    }
}

// Sivil/guvenlik duz bir hatta gidip gelir, dansci hareket degistirir, digerleri yerinde kalir
public NpcWalk()
{
    NpcCarpma();
    for(new n = 0; n < MAX_NPC; n++)
    {
        if(!NpcUsed[n]) continue;
        if(NpcDus[n] > 0)
        {
            NpcDus[n]--;
            if(NpcDus[n] == NPC_KALKMA) NpcAnim(n);
            else if(NpcDus[n] == 0)
            {
                if(!NpcYolMu(n)) // sabit NPC yerine doner
                {
                    NpcCX[n] = NpcX[n]; NpcCY[n] = NpcY[n]; NpcCZ[n] = NpcZ[n];
                    SetActorPos(NpcId[n], NpcX[n], NpcY[n], NpcZ[n]);
                    SetActorFacingAngle(NpcId[n], NpcA[n]);
                }
                NpcBekle[n] = 10;
                NpcAnim(n);
            }
            continue;
        }
        if(NpcType[n] == NPC_DANS)
        {
            if(--NpcBekle[n] > 0) continue;
            NpcBekle[n] = 60 + random(40); // 6-10 saniyede bir yeni hareket
            NpcAn[n]++;
            NpcAnim(n);
            continue;
        }
        if(NpcType[n] != NPC_GUV && NpcType[n] != NPC_SIVIL && NpcType[n] != NPC_WALK) continue;
        if(!NpcYolMu(n)) continue;

        if(!NpcYuru[n])
        {
            if(--NpcBekle[n] > 0) continue;
            NpcDir[n] = !NpcDir[n];
            if(NpcDir[n]) { NpcTX[n] = NpcX2[n]; NpcTY[n] = NpcY2[n]; NpcTZ[n] = NpcZ2[n]; }
            else { NpcTX[n] = NpcX[n]; NpcTY[n] = NpcY[n]; NpcTZ[n] = NpcZ[n]; }
            NpcYuru[n] = true;
            SetActorFacingAngle(NpcId[n], atan2(NpcTY[n] - NpcCY[n], NpcTX[n] - NpcCX[n]) - 90.0);
            NpcAnim(n);
            continue;
        }

        // yurume sirasinda SetActorPos YOK; sadece tahmini konum tutulur
        new Float:dx = NpcTX[n] - NpcCX[n], Float:dy = NpcTY[n] - NpcCY[n];
        new Float:len = floatsqroot(dx * dx + dy * dy);
        new Float:adim = NPC_HIZ * NPC_TICK / 1000.0;
        if(len <= adim)
        {
            NpcCX[n] = NpcTX[n]; NpcCY[n] = NpcTY[n]; NpcCZ[n] = NpcTZ[n];
            NpcYuru[n] = false;
            NpcBekle[n] = 15 + random(35);
            SetActorPos(NpcId[n], NpcCX[n], NpcCY[n], NpcCZ[n]);
            NpcAnim(n);
            continue;
        }
        NpcCX[n] += dx / len * adim;
        NpcCY[n] += dy / len * adim;
        NpcCZ[n] += (NpcTZ[n] - NpcCZ[n]) * (adim / len);
    }
    return 1;
}

// Hazir sivil ve guvenlikler (sadece ilk acilista bir kez eklenir)
stock NpcVarsayilan()
{
    if(fexist("npc_def.cfg")) return;
    // Guvenlik: polis departmani onu
    NpcAdd(NPC_GUV, 1552.3, -1671.5, 16.2, 0.0, 0, 3.0);
    NpcAdd(NPC_GUV, 1552.3, -1679.7, 16.2, 180.0, 0, 3.0);
    // Siviller: meydan onu kaldirim
    NpcAdd(NPC_SIVIL, 1466.0, -1739.0, 13.55, 270.0, 0, 8.0);
    NpcAdd(NPC_SIVIL, 1481.0, -1739.0, 13.55, 270.0, 0, 8.0);
    NpcAdd(NPC_SIVIL, 1496.0, -1739.0, 13.55, 270.0, 0, 8.0);
    // Siviller: marketlerin onu
    NpcAdd(NPC_SIVIL, 1347.0, -1762.0, 13.5, 90.0, 0, 4.0);
    NpcAdd(NPC_SIVIL, 1358.0, -1762.0, 13.5, 270.0, 0, 4.0);
    NpcAdd(NPC_SIVIL, 1924.0, -1780.0, 13.5, 90.0, 0, 4.0);
    NpcAdd(NPC_SIVIL, 1933.0, -1780.0, 13.5, 270.0, 0, 4.0);
    SaveNpcs();
    new File:h = fopen("npc_def.cfg", io_write);
    if(h) { fwrite(h, "1"); fclose(h); }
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
    new s[128];
    format(s, sizeof s, "{FF0000}[DUKTUR RP] {FFFFFF}Hos geldin %s! Komutlar: /yardim (v10)", PN[playerid]);
    SendClientMessage(playerid, C_WHITE, s);
    if(P[playerid][pLevel] >= 5)
    {
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s (Level %d) yetkisi verildi. Panel: /panel", LvlTitle[P[playerid][pLevel]], P[playerid][pLevel]);
        SendClientMessage(playerid, C_WHITE, s);
    }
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
    LoadMekans();
    LoadAtms();
    LoadMods();
    LoadStats();
    LoadNpcs();
    NpcVarsayilan();
    LoadHz();
    LoadVehs();
    SetTimer("GpsTick", 300, true);
    SetTimer("NpcWalk", NPC_TICK, true);
    SetTimer("SpeedTick", 250, true);
    for(new i = 0; i < sizeof VehC1; i++) { VehC1[i] = 1; VehC2[i] = 1; }
    for(new i = 0; i < ESP_MAX; i++) for(new j = 0; j < ESP_MAX; j++) EspLab[i][j] = PlayerText3D:INVALID_3DTEXT_ID;
    SetTimer("SecTick", 1000, true);
    SetTimer("FastTick", 500, true);
    Create3DTextLabel("OTO GALERI\n{FFFFFF}Arac almak icin /galeri yaz", 0xFFCC00FF, GAL_X, GAL_Y, GAL_Z + 0.8, 25.0, 0, 0);
    SetTimer("PayDay", 600000, true);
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

public PayDay()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged]) continue;
        new d = P[i][pDept], pay = DeptPay[d] + P[i][pRank] * 250, s[80];
        GivePlayerMoney(i, pay);
        format(s, sizeof s, "[MAAS] %s maasi: $%d", DeptName[d], pay);
        SendClientMessage(i, C_GREEN, s);
    }
    return 1;
}

public OnPlayerConnect(playerid)
{
    ResetP(playerid);
    EspClear(playerid);
    SpdOn[playerid] = false;
    YolVar[playerid] = false;
    GpsOn[playerid] = false; GpsCp[playerid] = false; GpsTdVar[playerid] = false;
    GetPlayerName(playerid, PN[playerid], MAX_PLAYER_NAME);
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
    if(P[playerid][pMode] == 3) ModClose(playerid);
    SavePlayer(playerid);
    if(P[playerid][pLogged]) OvLogout(playerid);
    GpsStop(playerid);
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
    NpcPreload(playerid);
    if(P[playerid][pJail] > 0) PutInJail(playerid);
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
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
    if(P[playerid][pMode] != 0) { SendClientMessage(playerid, C_GREY, "Once acik menuyu kapat."); return 1; }

    new cmd[32], prm[128], s[200], a[32], b[32], c[32];
    new Float:x, Float:y, Float:z;
    SplitCmd(cmdtext, cmd, prm);
    GetField(prm, 0, a);
    GetField(prm, 1, b);
    GetField(prm, 2, c);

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
    if(!strcmp(cmd, "/npcekle", true))
    {
        if(!Need(playerid, 13)) return 1;
        new type = -1;
        for(new i = 0; i < NPC_WALK; i++) if(a[0] && !strcmp(a, NpcKod[i], true)) type = i;
        if(type == -1) return SendClientMessage(playerid, C_GREY, "Kullanim: /npcekle [dans/kumar/barmen/guvenlik/sivil] [adet 1-5] [mesafe 0-30] | yol: /npcyol");
        new count = strval(b), added = 0, Float:ang;
        if(count < 1) count = 1;
        if(count > 5) count = 5;
        new alan = 0;
        if(type == NPC_GUV || type == NPC_SIVIL)
        {
            alan = c[0] ? strval(c) : NPC_ALAN;
            if(alan < 0) alan = 0;
            if(alan > 30) alan = 30;
            if(alan == 1) alan = 2;
        }
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, ang);
        // birden fazlaysa yan yana (1.3 m arayla) dizilir
        for(new i = 0; i < count; i++)
        {
            new Float:off = (i - (count - 1) / 2.0) * 1.3;
            if(NpcAdd(type, x + off * floatcos(ang, degrees), y + off * floatsin(ang, degrees), z, ang, GetPlayerVirtualWorld(playerid), float(alan)) != -1) added++;
        }
        if(!added) return SendClientMessage(playerid, C_RED, "NPC limiti dolu.");
        SaveNpcs();
        SetPlayerPos(playerid, x - 1.5 * floatsin(-ang, degrees), y - 1.5 * floatcos(ang, degrees), z);
        format(s, sizeof s, "%d adet '%s' NPC eklendi.", added, NpcKod[type]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/npcyol", true))
    {
        if(!Need(playerid, 13)) return 1;
        GetPlayerPos(playerid, x, y, z);
        if(!YolVar[playerid])
        {
            YolTip[playerid] = !strcmp(a, "guvenlik", true) && a[0] ? NPC_GUV : NPC_SIVIL;
            YolVar[playerid] = true;
            YolX[playerid] = x; YolY[playerid] = y; YolZ[playerid] = z;
            YolVw[playerid] = GetPlayerVirtualWorld(playerid);
            return SendClientMessage(playerid, C_GREEN, "Baslangic secildi. Duz bir yolda yuru, bitis noktasinda tekrar /npcyol yaz.");
        }
        YolVar[playerid] = false;
        if(GetPlayerVirtualWorld(playerid) != YolVw[playerid] || GetPlayerDistanceFromPoint(playerid, YolX[playerid], YolY[playerid], YolZ[playerid]) < 4.0)
            return SendClientMessage(playerid, C_RED, "Iptal: iki nokta ayni yerde ve en az 4 metre arali olmali.");
        new n = NpcAdd(YolTip[playerid], YolX[playerid], YolY[playerid], YolZ[playerid], 0.0, YolVw[playerid]);
        if(n == -1) return SendClientMessage(playerid, C_RED, "NPC limiti dolu.");
        NpcX2[n] = x; NpcY2[n] = y; NpcZ2[n] = z;
        SaveNpcs();
        return SendClientMessage(playerid, C_GREEN, "Gezen NPC eklendi.");
    }
    if(!strcmp(cmd, "/npcsil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new n = NpcNear(playerid, 5.0);
        if(n == -1) return SendClientMessage(playerid, C_RED, "Yakininda NPC yok.");
        DestroyActor(NpcId[n]);
        NpcUsed[n] = false;
        SaveNpcs();
        return SendClientMessage(playerid, C_GREEN, "NPC silindi.");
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
    if(!strcmp(cmd, "/yardim", true))
    {
        SendClientMessage(playerid, C_RED, "=== DUKTUR RP KOMUTLAR ===");
        SendClientMessage(playerid, C_WHITE, "/meslek /depler /istifa /galeri /para /belgeler /mekanlar /alim /kumar");
        SendClientMessage(playerid, C_WHITE, "Ev/Mulk: /satinal /mulksat /gir /cik /mulklerim /mulkkilit");
        SendClientMessage(playerid, C_WHITE, "Banka (sadece ATM yaninda): /banka /yatir [miktar|hepsi] /cek [miktar|hepsi]");
        SendClientMessage(playerid, C_WHITE, "/rapor [mesaj] - adminlere yaz | /modifiye - atolyede arac modifiye");
        SendClientMessage(playerid, C_WHITE, "Arac: /araclarim /aracgetir /aracbul /aracpark /arackilit /aracsat [no]");
        SendClientMessage(playerid, C_WHITE, "GPS: haritada bir yeri isaretle, kalan mesafe yazar. Kapatmak: /gpskapat");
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

    // ---------- Sahipli araclar ve GPS ----------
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
            return SendClientMessage(playerid, C_GREY, "Kullanim: /mekanint [id] [0-8]  (0 Belediye 1 Polis 2 FBI 3 Ordu 4 Hastane 5 Medya 6 Market 7 FourDragons 8 Caligula)");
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
        SendClientMessage(playerid, C_WHITE, "L13: /npcekle [tip] [adet] [mesafe] /npcyol [sivil/guvenlik] /npcsil /hizlimit [kmh] [metre] /hizsil");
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
