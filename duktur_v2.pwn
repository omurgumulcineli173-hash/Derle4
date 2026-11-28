// DUKTUR RP v2 - SA-MP 0.3.7 (sadece a_samp gerekir)
// ASCII yazildi (Turkce karakter SA-MP'de bozuk gorunur).
// scriptfiles icinde bos bir "Users" klasoru olmali.

#include <a_samp>

#define OWNER_NAME   "Lebron_Clark"   // Bu nick otomatik Level 15 olur
#define MAX_PROPS    100
#define MAX_DEPTS    12
#define GAL_CARS     12
#define PNL_ROWS     8
#define UI_MAX       26

#define C_RED    0xFF0000FF
#define C_WHITE  0xFFFFFFFF
#define C_GREY   0xAAAAAAFF
#define C_GREEN  0x33CC33FF
#define C_BLUE   0x3399FFFF

#define GAL_X    1481.0
#define GAL_Y    -1750.0
#define GAL_Z    15.7

enum { D_NONE, D_REGISTER, D_LOGIN, D_AGE, D_GENDER, D_DEPT }

enum pInfo
{
    pHash, pLevel, pCash, pSkin, pAge, pGender, pDept, pRank, pBank, pWarns,
    bool:pLogged, bool:pDuty, bool:pMuted, bool:pFly, bool:pGod, bool:pVanish,
    bool:pRestore, bool:pSpec,
    pOldSkin, pInProp, pTries, pMode, pSel, pGalIdx, pGalVeh, pTestVeh,
    Float:pSX, Float:pSY, Float:pSZ, Float:pGalAng
}
new P[MAX_PLAYERS][pInfo];
new PN[MAX_PLAYERS][MAX_PLAYER_NAME];
new Text3D:DutyLabel[MAX_PLAYERS];
new PlayerText:UI[MAX_PLAYERS][UI_MAX];
new UIn[MAX_PLAYERS];
new PnlRow[MAX_PLAYERS][PNL_ROWS];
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

forward PayDay();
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
    P[playerid][pFly] = false; P[playerid][pGod] = false; P[playerid][pVanish] = false;
    P[playerid][pRestore] = false; P[playerid][pSpec] = false;
    P[playerid][pOldSkin] = 29; P[playerid][pInProp] = -1; P[playerid][pTries] = 0;
    P[playerid][pMode] = 0; P[playerid][pSel] = -1; P[playerid][pGalIdx] = 0;
    P[playerid][pGalVeh] = 0; P[playerid][pTestVeh] = 0;
    P[playerid][pSX] = 0.0; P[playerid][pSY] = 0.0; P[playerid][pSZ] = 0.0; P[playerid][pGalAng] = 0.0;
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
        format(s, sizeof s, "%d %d %d %s %s\r\n", i, DeptPay[i], DeptSkin[i], DeptName[i], ld);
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
stock SavePlayer(playerid)
{
    if(!P[playerid][pLogged]) return;
    new f[64], s[200];
    format(f, sizeof f, "Users/%s.ini", PN[playerid]);
    new File:h = fopen(f, io_write);
    if(h)
    {
        format(s, sizeof s, "%d %d %d %d %d %d %d %d %d", P[playerid][pHash], P[playerid][pLevel],
            GetPlayerMoney(playerid), P[playerid][pSkin], P[playerid][pAge], P[playerid][pGender],
            P[playerid][pDept], P[playerid][pRank], P[playerid][pBank]);
        fwrite(h, s);
        fclose(h);
    }
}

stock LoadPlayer(playerid)
{
    new f[64], line[200], v[24];
    format(f, sizeof f, "Users/%s.ini", PN[playerid]);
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
    return 1;
}

// =====================================================
//  MULK SISTEMI
// =====================================================
stock SetPropIcon(playerid, id)
{
    RemovePlayerMapIcon(playerid, id);
    if(!PrUsed[id]) return;
    // 31 = yesil ev (satilik), 32 = kirmizi ev (satilmis). Yanlis ikon cikarsa numarayi degistir.
    SetPlayerMapIcon(playerid, id, PrX[id], PrY[id], PrZ[id], PrOwner[id][0] ? 32 : 31, 0, MAPICON_GLOBAL);
}

stock ShowPropIcons(playerid)
{
    for(new i = 0; i < MAX_PROPS; i++) SetPropIcon(playerid, i);
}

stock SaveProps()
{
    new File:h = fopen("props.cfg", io_write);
    if(!h) return;
    new s[160], ow[MAX_PLAYER_NAME];
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(!PrUsed[i]) continue;
        if(PrOwner[i][0]) format(ow, sizeof ow, "%s", PrOwner[i]);
        else format(ow, sizeof ow, "-");
        format(s, sizeof s, "%d %.3f %.3f %.3f %d %s\r\n", i, PrX[i], PrY[i], PrZ[i], PrPrice[i], ow);
        fwrite(h, s);
    }
    fclose(h);
}

stock RefreshProp(id)
{
    if(PrPickup[id]) DestroyPickup(PrPickup[id]);
    PrPickup[id] = 0;
    Delete3DTextLabel(PrLabel[id]);
    PrLabel[id] = Text3D:INVALID_3DTEXT_ID;
    if(!PrUsed[id])
    {
        for(new p = 0; p < MAX_PLAYERS; p++)
            if(IsPlayerConnected(p)) RemovePlayerMapIcon(p, id);
        return;
    }
    new s[128];
    if(PrOwner[id][0])
    {
        PrPickup[id] = CreatePickup(1272, 1, PrX[id], PrY[id], PrZ[id], 0);
        format(s, sizeof s, "MULK #%d\nSahibi: %s", id, PrOwner[id]);
        PrLabel[id] = Create3DTextLabel(s, C_RED, PrX[id], PrY[id], PrZ[id] + 0.8, 20.0, 0, 0);
    }
    else
    {
        PrPickup[id] = CreatePickup(1273, 1, PrX[id], PrY[id], PrZ[id], 0);
        format(s, sizeof s, "SATILIK MULK #%d\nFiyat: $%d\n/satinal", id, PrPrice[id]);
        PrLabel[id] = Create3DTextLabel(s, C_GREEN, PrX[id], PrY[id], PrZ[id] + 0.8, 20.0, 0, 0);
    }
    for(new p = 0; p < MAX_PLAYERS; p++)
        if(IsPlayerConnected(p) && P[p][pLogged]) SetPropIcon(p, id);
}

stock LoadProps()
{
    new File:h = fopen("props.cfg", io_read);
    if(!h) return;
    new line[160], v[32];
    while(fread(h, line))
    {
        GetField(line, 0, v); new id = strval(v);
        if(id < 0 || id >= MAX_PROPS) continue;
        GetField(line, 1, v); PrX[id] = floatstr(v);
        GetField(line, 2, v); PrY[id] = floatstr(v);
        GetField(line, 3, v); PrZ[id] = floatstr(v);
        GetField(line, 4, v); PrPrice[id] = strval(v);
        GetField(line, 5, v);
        if(v[0] == '-' || !v[0]) PrOwner[id][0] = 0;
        else strmid(PrOwner[id], v, 0, strlen(v), MAX_PLAYER_NAME);
        PrUsed[id] = true;
        RefreshProp(id);
    }
    fclose(h);
}

stock NearProp(playerid)
{
    for(new i = 0; i < MAX_PROPS; i++)
        if(PrUsed[i] && IsPlayerInRangeOfPoint(playerid, 3.0, PrX[i], PrY[i], PrZ[i])) return i;
    return -1;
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
    PlayerTextDrawTextSize(playerid, t, w, 14.0);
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
    GivePlayerMoney(playerid, -GCPrice[i]);
    CloseGallery(playerid);
    new v = CreateVehicle(GCModel[i], P[playerid][pSX] + 3.0, P[playerid][pSY], P[playerid][pSZ] + 0.5, 0.0, random(126), random(126), -1);
    PutPlayerInVehicle(playerid, v, 0);
    new s[80];
    format(s, sizeof s, "%s satin aldin! ($%d)", GCName[i], GCPrice[i]);
    return SendClientMessage(playerid, C_GREEN, s);
}

stock GalTest(playerid)
{
    new i = P[playerid][pGalIdx];
    CloseGallery(playerid);
    new v = CreateVehicle(GCModel[i], P[playerid][pSX] + 3.0, P[playerid][pSY], P[playerid][pSZ] + 0.5, 0.0, random(126), random(126), -1);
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

// =====================================================
//  ADMIN PANELI (textdraw)
// =====================================================
new PanelBtn[12][] = {"HEAL","GOTO","BRING","FREEZE","UNFREEZE","KICK","BAN","SPEC","HAVA","SAAT +1","YENILE","KAPAT"};

stock RefreshPanel(playerid)
{
    new s[128], c = 0, on = 0, up = (GetTickCount() - ServerStart) / 1000;
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) on++;
    format(s, sizeof s, "~w~Online: ~r~%d  ~w~Hava: ~r~%d  ~w~Saat: ~r~%d:00  ~w~Sure: ~r~%02d:%02d:%02d", on, CurWeather, CurHour, up / 3600, (up / 60) % 60, up % 60);
    PlayerTextDrawSetString(playerid, UI[playerid][3], s);

    for(new r = 0; r < PNL_ROWS; r++) { PnlRow[playerid][r] = -1; PlayerTextDrawSetString(playerid, UI[playerid][4 + r], "_"); }
    for(new i = 0; i < MAX_PLAYERS && c < PNL_ROWS; i++)
    {
        if(!ValidTarget(i)) continue;
        PnlRow[playerid][c] = i;
        format(s, sizeof s, "%s#%d %s  L%d  %s  %dms", (i == P[playerid][pSel]) ? "~r~> ~w~" : "~w~", i, PN[i], P[i][pLevel], DeptName[P[i][pDept]], GetPlayerPing(i));
        PlayerTextDrawSetString(playerid, UI[playerid][4 + c], s);
        c++;
    }
    new t = P[playerid][pSel];
    if(ValidTarget(t))
    {
        format(s, sizeof s, "~r~%s~n~~w~%s~n~~w~Meslek: %s~n~~w~Para: $%d~n~~w~Ping: %d~n~~w~Level: %d", PN[t], LvlTitle[P[t][pLevel]], DeptName[P[t][pDept]], GetPlayerMoney(t), GetPlayerPing(t), P[t][pLevel]);
    }
    else format(s, sizeof s, "~w~Soldan bir oyuncu sec");
    PlayerTextDrawSetString(playerid, UI[playerid][12], s);
}

stock OpenPanel(playerid)
{
    if(P[playerid][pMode] != 0) return SendClientMessage(playerid, C_RED, "Once acik menuyu kapat.");
    P[playerid][pMode] = 2;
    P[playerid][pSel] = -1;
    new n = 0;
    UI[playerid][n++] = PTBox(playerid, 40.0, 50.0, 560.0, 380.0, 0x000000DD);
    UI[playerid][n++] = PTBox(playerid, 40.0, 50.0, 560.0, 26.0, 0xCC0000EE);
    UI[playerid][n++] = PTText(playerid, 50.0, 55.0, "DUKTUR RP ~w~ADMIN PANELI", C_WHITE, 0.3, 2, 1);
    UI[playerid][n++] = PTText(playerid, 50.0, 85.0, "_", C_WHITE, 0.22, 2, 1);
    for(new r = 0; r < PNL_ROWS; r++)
    {
        new PlayerText:t = PTText(playerid, 50.0, 115.0 + r * 22.0, "_", C_WHITE, 0.22, 2, 1);
        PlayerTextDrawTextSize(playerid, t, 330.0, 16.0);
        PlayerTextDrawSetSelectable(playerid, t, 1);
        UI[playerid][n++] = t;
    }
    UI[playerid][n++] = PTText(playerid, 400.0, 115.0, "_", C_WHITE, 0.24, 2, 1);
    for(new b = 0; b < 12; b++)
    {
        new Float:bx = 430.0 + (b % 2) * 90.0;
        new Float:by = 250.0 + (b / 2) * 28.0;
        new col = (b == 5 || b == 6) ? 0xCC0000DD : 0x444444DD;
        UI[playerid][n++] = PTBtn(playerid, bx, by, 80.0, PanelBtn[b], col);
    }
    UIn[playerid] = n;
    RefreshPanel(playerid);
    SelectTextDraw(playerid, 0xFF0000FF);
    return 1;
}

stock ClosePanel(playerid)
{
    P[playerid][pMode] = 0;
    DestroyUI(playerid);
    CancelSelectTextDraw(playerid);
}

stock SpecStart(playerid, t)
{
    if(!P[playerid][pSpec]) GetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    P[playerid][pSpec] = true;
    TogglePlayerSpectating(playerid, 1);
    SetPlayerInterior(playerid, GetPlayerInterior(t));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(t));
    PlayerSpectatePlayer(playerid, t);
}

stock SpecStop(playerid)
{
    if(!P[playerid][pSpec]) return 0;
    P[playerid][pSpec] = false;
    P[playerid][pRestore] = true;
    TogglePlayerSpectating(playerid, 0);
    return 1;
}

stock PanelAction(playerid, b)
{
    new t = P[playerid][pSel], Float:x, Float:y, Float:z;
    if(b <= 7)
    {
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Once bir oyuncu sec.");
    }
    switch(b)
    {
        case 0: { if(Need(playerid, 9)) SetPlayerHealth(t, 100.0); }
        case 1:
        {
            if(Need(playerid, 9))
            {
                GetPlayerPos(t, x, y, z);
                SetPlayerInterior(playerid, GetPlayerInterior(t));
                SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(t));
                SetPlayerPos(playerid, x + 1.0, y, z);
            }
        }
        case 2:
        {
            if(Need(playerid, 9))
            {
                GetPlayerPos(playerid, x, y, z);
                SetPlayerInterior(t, GetPlayerInterior(playerid));
                SetPlayerVirtualWorld(t, GetPlayerVirtualWorld(playerid));
                SetPlayerPos(t, x + 1.0, y, z);
            }
        }
        case 3: { if(Need(playerid, 10)) TogglePlayerControllable(t, 0); }
        case 4: { if(Need(playerid, 10)) TogglePlayerControllable(t, 1); }
        case 5: { if(Need(playerid, 10)) Kick(t); }
        case 6: { if(Need(playerid, 11)) Ban(t); }
        case 7: { if(Need(playerid, 8)) { ClosePanel(playerid); SpecStart(playerid, t); return 1; } }
        case 8:
        {
            if(Need(playerid, 13)) { CurWeather = (CurWeather + 1) % 21; SetWeather(CurWeather); }
        }
        case 9:
        {
            if(Need(playerid, 13)) { CurHour = (CurHour + 1) % 24; SetWorldTime(CurHour); }
        }
        case 10: { }
        case 11: { ClosePanel(playerid); return 1; }
    }
    RefreshPanel(playerid);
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
    ShowPropIcons(playerid);
    new s[128];
    format(s, sizeof s, "{FF0000}[DUKTUR RP] {FFFFFF}Hos geldin %s! Komutlar: /yardim", PN[playerid]);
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
    for(new i = 0; i < MAX_PROPS; i++) PrLabel[i] = Text3D:INVALID_3DTEXT_ID;
    LoadDepts();
    LoadProps();
    SetTimer("PayDay", 600000, true);
    SetTimer("GalSpin", 100, true);
    return 1;
}

public OnGameModeExit()
{
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
    SaveProps();
    SaveDepts();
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
    GetPlayerName(playerid, PN[playerid], MAX_PLAYER_NAME);
    DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
    SetPlayerColor(playerid, C_WHITE);

    new f[64], s[128];
    format(f, sizeof f, "Users/%s.ini", PN[playerid]);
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
    SavePlayer(playerid);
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
    if(P[playerid][pRestore])
    {
        P[playerid][pRestore] = false;
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, P[playerid][pSX], P[playerid][pSY], P[playerid][pSZ]);
    }
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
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
        if(P[playerid][pMode] == 1) CloseGallery(playerid);
        else if(P[playerid][pMode] == 2) ClosePanel(playerid);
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
    else if(P[playerid][pMode] == 2)
    {
        for(new r = 0; r < PNL_ROWS; r++)
        {
            if(playertextid == UI[playerid][4 + r] && PnlRow[playerid][r] != -1)
            {
                P[playerid][pSel] = PnlRow[playerid][r];
                RefreshPanel(playerid);
                return 1;
            }
        }
        for(new b = 0; b < 12; b++)
        {
            if(playertextid == UI[playerid][13 + b])
            {
                PanelAction(playerid, b);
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

    // ---------- Genel ----------
    if(!strcmp(cmd, "/yardim", true))
    {
        SendClientMessage(playerid, C_RED, "=== DUKTUR RP KOMUTLAR ===");
        SendClientMessage(playerid, C_WHITE, "/meslek /depler /galeri /satinal /mulksat /gir /cik /mulklerim /para");
        SendClientMessage(playerid, C_WHITE, "/banka /yatir [miktar] /cek [miktar]");
        if(P[playerid][pLevel] >= 5) SendClientMessage(playerid, C_BLUE, "Admin: /panel /ahelp /duty");
        return 1;
    }
    if(!strcmp(cmd, "/para", true))
    {
        format(s, sizeof s, "Cuzdan: $%d | Banka: $%d | Meslek: %s (rutbe %d) | Level: %d", GetPlayerMoney(playerid), P[playerid][pBank], DeptName[P[playerid][pDept]], P[playerid][pRank], P[playerid][pLevel]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/banka", true))
    {
        format(s, sizeof s, "Banka bakiyen: $%d (/yatir /cek)", P[playerid][pBank]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/yatir", true))
    {
        new m = strval(a);
        if(m < 1 || m > GetPlayerMoney(playerid)) return SendClientMessage(playerid, C_RED, "Gecersiz miktar.");
        GivePlayerMoney(playerid, -m);
        P[playerid][pBank] += m;
        return SendClientMessage(playerid, C_GREEN, "Para yatirildi.");
    }
    if(!strcmp(cmd, "/cek", true))
    {
        new m = strval(a);
        if(m < 1 || m > P[playerid][pBank]) return SendClientMessage(playerid, C_RED, "Gecersiz miktar.");
        P[playerid][pBank] -= m;
        GivePlayerMoney(playerid, m);
        return SendClientMessage(playerid, C_GREEN, "Para cekildi.");
    }
    if(!strcmp(cmd, "/meslek", true))
    {
        new list[400], n = 0;
        for(new i = 0; i < MAX_DEPTS; i++)
        {
            if(!DeptUsed[i]) continue;
            DlgMap[playerid][n++] = i;
            format(s, sizeof s, "%s  ($%d)\n", DeptName[i], DeptPay[i]);
            strcat(list, s);
        }
        return ShowPlayerDialog(playerid, D_DEPT, DIALOG_STYLE_LIST, "Departman Sec", list, "Sec", "Iptal");
    }
    if(!strcmp(cmd, "/depler", true))
    {
        for(new i = 0; i < MAX_DEPTS; i++)
        {
            if(!DeptUsed[i]) continue;
            format(s, sizeof s, "[%d] %s | Maas $%d | Lider: %s", i, DeptName[i], DeptPay[i], DeptLeader[i][0] ? DeptLeader[i] : "yok");
            SendClientMessage(playerid, C_BLUE, s);
        }
        return 1;
    }
    if(!strcmp(cmd, "/galeri", true)) return OpenGallery(playerid);

    // ---------- Ev / Mulk ----------
    if(!strcmp(cmd, "/satinal", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(PrOwner[id][0]) return SendClientMessage(playerid, C_RED, "Bu mulk zaten satilmis.");
        if(GetPlayerMoney(playerid) < PrPrice[id]) return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
        GivePlayerMoney(playerid, -PrPrice[id]);
        strmid(PrOwner[id], PN[playerid], 0, strlen(PN[playerid]), MAX_PLAYER_NAME);
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulk #%d satin alindi! ($%d) /gir ile iceri gir.", id, PrPrice[id]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mulksat", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(strcmp(PrOwner[id], PN[playerid], true)) return SendClientMessage(playerid, C_RED, "Bu mulk senin degil.");
        new back = PrPrice[id] * 70 / 100;
        GivePlayerMoney(playerid, back);
        PrOwner[id][0] = 0;
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulku sattin, geri odeme: $%d", back);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/gir", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(strcmp(PrOwner[id], PN[playerid], true)) return SendClientMessage(playerid, C_RED, "Bu mulk senin degil.");
        P[playerid][pInProp] = id;
        SetPlayerInterior(playerid, 3);
        SetPlayerVirtualWorld(playerid, id + 1);
        SetPlayerPos(playerid, 2496.05, -1695.1, 1014.74);
        return 1;
    }
    if(!strcmp(cmd, "/cik", true))
    {
        new id = P[playerid][pInProp];
        if(id == -1) return SendClientMessage(playerid, C_RED, "Bir mulkun icinde degilsin.");
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, PrX[id], PrY[id], PrZ[id]);
        P[playerid][pInProp] = -1;
        return 1;
    }
    if(!strcmp(cmd, "/mulklerim", true))
    {
        new cnt = 0;
        for(new i = 0; i < MAX_PROPS; i++)
            if(PrUsed[i] && !strcmp(PrOwner[i], PN[playerid], true))
            {
                format(s, sizeof s, "Mulk #%d - Deger: $%d", i, PrPrice[i]);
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
        new price = strval(a);
        if(price < 1) return SendClientMessage(playerid, C_GREY, "Kullanim: /mulkekle [fiyat]");
        new id = -1;
        for(new i = 0; i < MAX_PROPS; i++) if(!PrUsed[i]) { id = i; break; }
        if(id == -1) return SendClientMessage(playerid, C_RED, "Mulk limiti dolu.");
        GetPlayerPos(playerid, x, y, z);
        PrX[id] = x; PrY[id] = y; PrZ[id] = z;
        PrPrice[id] = price;
        PrOwner[id][0] = 0;
        PrUsed[id] = true;
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulk #%d eklendi. Fiyat: $%d (haritada gorunur)", id, price);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mulksil", true))
    {
        if(!Need(playerid, 13)) return 1;
        new id = strval(a);
        if(id < 0 || id >= MAX_PROPS || !PrUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz mulk ID.");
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

    // ---------- Admin: Departman (Level 12) ----------
    if(!strcmp(cmd, "/depkur", true))
    {
        if(!Need(playerid, 12)) return 1;
        new pay = strval(a), skin = strval(b);
        if(pay < 1 || !c[0]) return SendClientMessage(playerid, C_GREY, "Kullanim: /depkur [maas] [skin] [isim_altcizgili]");
        new id = -1;
        for(new i = 1; i < MAX_DEPTS; i++) if(!DeptUsed[i]) { id = i; break; }
        if(id == -1) return SendClientMessage(playerid, C_RED, "Departman limiti dolu.");
        SetDept(id, c, pay, skin);
        SaveDepts();
        format(s, sizeof s, "Departman kuruldu: [%d] %s | Maas $%d", id, c, pay);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/depsil", true))
    {
        if(!Need(playerid, 12)) return 1;
        new id = strval(a);
        if(id < 1 || id >= MAX_DEPTS || !DeptUsed[id]) return SendClientMessage(playerid, C_RED, "Gecersiz departman ID (0 silinemez).");
        DeptUsed[id] = false;
        for(new i = 0; i < MAX_PLAYERS; i++)
            if(IsPlayerConnected(i) && P[i][pDept] == id) { P[i][pDept] = 0; P[i][pRank] = 0; }
        SaveDepts();
        return SendClientMessage(playerid, C_GREEN, "Departman silindi.");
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
        SendClientMessage(playerid, C_WHITE, "L11: /ban /slay /revive /god /vanish /fly(/noclip) /car /dv /fix(/repair) /flip /engine /vehlock /vehunlock");
        SendClientMessage(playerid, C_WHITE, "L12: /depkur /depsil /deptasima /deprank /depleader /setjob");
        SendClientMessage(playerid, C_WHITE, "L13: /mulkekle /mulksil /mulkfiyat /weather /time /announce /givecash /setbank /giveweapon");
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
        return Kick(t);
    }
    if(!strcmp(cmd, "/mute", true))
    {
        if(!Need(playerid, 10)) return 1;
        new t = strval(a);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /mute [id]");
        P[t][pMuted] = true;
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
    if(!strcmp(cmd, "/vanish", true))
    {
        if(!Need(playerid, 11)) return 1;
        P[playerid][pVanish] = !P[playerid][pVanish];
        SetPlayerColor(playerid, P[playerid][pVanish] ? 0xFFFFFF00 : (P[playerid][pDuty] ? C_RED : C_WHITE));
        return SendClientMessage(playerid, C_GREEN, P[playerid][pVanish] ? "Vanish ACIK (haritada gorunmezsin)." : "Vanish KAPALI.");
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
        new v = CreateVehicle(m, x + 3.0, y, z, ang, 0, 0, -1);
        return PutPlayerInVehicle(playerid, v, 0);
    }
    if(!strcmp(cmd, "/dv", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        return DestroyVehicle(v);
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
        return SendClientMessage(playerid, C_GREEN, "Her sey kaydedildi.");
    }
    if(!strcmp(cmd, "/restart", true))
    {
        if(!Need(playerid, 15)) return 1;
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
        SaveProps();
        SaveDepts();
        return SendRconCommand("gmx");
    }
    if(!strcmp(cmd, "/shutdown", true))
    {
        if(!Need(playerid, 15)) return 1;
        for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
        SaveProps();
        SaveDepts();
        return SendRconCommand("exit");
    }

    SendClientMessage(playerid, C_GREY, "Bilinmeyen komut. /yardim");
    return 1;
}
