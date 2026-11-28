// DUKTUR RP - SA-MP 0.3.7 gamemode (sadece a_samp gerekir)
// NOT: Turkce karakter (i, s, g) SA-MP'de bozuk gorunur, bu yuzden ASCII yazildi.
// scriptfiles icinde "Users" adinda bos bir klasor olusturulmali.

#include <a_samp>

#define OWNER_NAME   "Lebron_Clark"   // Bu nick otomatik Level 15 olur
#define MAX_PROPS    100

#define C_RED    0xFF0000FF
#define C_WHITE  0xFFFFFFFF
#define C_GREY   0xAAAAAAFF
#define C_GREEN  0x33CC33FF
#define C_BLUE   0x3399FFFF

enum
{
    D_NONE, D_REGISTER, D_LOGIN, D_AGE, D_GENDER, D_DEPT, D_GALERI
}

enum pInfo
{
    pHash, pLevel, pCash, pSkin, pAge, pGender, pDept,
    bool:pLogged, bool:pDuty, pOldSkin, pInProp, pTries
}
new P[MAX_PLAYERS][pInfo];
new Text3D:DutyLabel[MAX_PLAYERS];

// ---------- Departmanlar ----------
new DeptName[7][] = {"Sivil", "Polis", "FBI", "Ordu", "Hastane", "Belediye", "Medya"};
new DeptSkin[7]   = {29, 280, 286, 287, 274, 17, 227};
new DeptPay[7]    = {500, 3000, 4000, 3500, 2500, 2000, 1800};

// ---------- Galeri ----------
new CarName[6][] = {"Infernus", "Elegy", "Sultan", "Banshee", "Turismo", "Bullet"};
new CarModel[6]  = {411, 562, 560, 429, 451, 541};
new CarPrice[6]  = {250000, 90000, 75000, 120000, 200000, 180000};

// ---------- Mulkler ----------
new Float:PrX[MAX_PROPS], Float:PrY[MAX_PROPS], Float:PrZ[MAX_PROPS];
new PrPrice[MAX_PROPS];
new PrOwner[MAX_PROPS][MAX_PLAYER_NAME];
new bool:PrUsed[MAX_PROPS];
new PrPickup[MAX_PROPS];
new Text3D:PrLabel[MAX_PROPS];

// =====================================================
//  YARDIMCI FONKSIYONLAR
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
        if(src[i] == ' ')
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

stock Name(playerid)
{
    new n[MAX_PLAYER_NAME];
    GetPlayerName(playerid, n, sizeof n);
    return n;
}

stock Need(playerid, lvl)
{
    if(P[playerid][pLevel] < lvl)
    {
        new s[64];
        format(s, sizeof s, "Bu komut icin Level %d gerekir.", lvl);
        SendClientMessage(playerid, C_RED, s);
        return 0;
    }
    return 1;
}

stock ValidTarget(id)
{
    return (id >= 0 && id < MAX_PLAYERS && IsPlayerConnected(id) && P[id][pLogged]);
}

// =====================================================
//  KAYIT / OYUNCU DOSYASI
// =====================================================
stock SavePlayer(playerid)
{
    if(!P[playerid][pLogged]) return;
    new f[64], s[160];
    format(f, sizeof f, "Users/%s.ini", Name(playerid));
    new File:h = fopen(f, io_write);
    if(h)
    {
        format(s, sizeof s, "%d %d %d %d %d %d %d", P[playerid][pHash], P[playerid][pLevel],
            GetPlayerMoney(playerid), P[playerid][pSkin], P[playerid][pAge],
            P[playerid][pGender], P[playerid][pDept]);
        fwrite(h, s);
        fclose(h);
    }
}

stock LoadPlayer(playerid)
{
    new f[64], line[160], v[24];
    format(f, sizeof f, "Users/%s.ini", Name(playerid));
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
    return 1;
}

stock EnterGame(playerid)
{
    P[playerid][pLogged] = true;
    if(!strcmp(Name(playerid), OWNER_NAME, true)) P[playerid][pLevel] = 15;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, P[playerid][pCash]);
    SetSpawnInfo(playerid, 0, P[playerid][pSkin], 1481.0, -1750.0, 15.4, 0.0, 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    ShowPropIcons(playerid);
    new s[96];
    format(s, sizeof s, "{FF0000}[DUKTUR RP] {FFFFFF}Hos geldin %s! Komutlar: /yardim", Name(playerid));
    SendClientMessage(playerid, C_WHITE, s);
}

// =====================================================
//  MULK SISTEMI
// =====================================================
stock SaveProps()
{
    new File:h = fopen("props.cfg", io_write);
    if(!h) return;
    new s[160];
    for(new i = 0; i < MAX_PROPS; i++)
    {
        if(!PrUsed[i]) continue;
        format(s, sizeof s, "%d %.3f %.3f %.3f %d %s\r\n", i, PrX[i], PrY[i], PrZ[i], PrPrice[i],
            PrOwner[i][0] ? PrOwner[i] : "-");
        fwrite(h, s);
    }
    fclose(h);
}

stock RefreshProp(id)
{
    if(PrPickup[id]) DestroyPickup(PrPickup[id]);
    PrPickup[id] = 0;
    Delete3DTextLabel(PrLabel[id]);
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

stock SetPropIcon(playerid, id)
{
    RemovePlayerMapIcon(playerid, id);
    if(!PrUsed[id]) return;
    // 31 = yesil ev (satilik), 32 = kirmizi ev (satilmis). Gorunmezse ikon numarasini degistir.
    SetPlayerMapIcon(playerid, id, PrX[id], PrY[id], PrZ[id], PrOwner[id][0] ? 32 : 31, 0, MAPICON_GLOBAL);
}

stock ShowPropIcons(playerid)
{
    for(new i = 0; i < MAX_PROPS; i++) SetPropIcon(playerid, i);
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
//  CALLBACKLER
// =====================================================
main() {}

public OnGameModeInit()
{
    SetGameModeText("Duktur RP");
    AddPlayerClass(0, 1481.0, -1750.0, 15.4, 0.0, 0, 0, 0, 0, 0, 0);
    UsePlayerPedAnims();
    for(new i = 0; i < MAX_PROPS; i++) PrLabel[i] = Text3D:INVALID_3DTEXT_ID;
    LoadProps();
    SetTimer("PayDay", 600000, true); // 10 dakikada bir maas
    return 1;
}

public OnGameModeExit()
{
    for(new i = 0; i < MAX_PLAYERS; i++) if(IsPlayerConnected(i)) SavePlayer(i);
    SaveProps();
    return 1;
}

forward PayDay();
public PayDay()
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(!IsPlayerConnected(i) || !P[i][pLogged]) continue;
        new d = P[i][pDept], s[64];
        GivePlayerMoney(i, DeptPay[d]);
        format(s, sizeof s, "[MAAS] %s maasi: $%d", DeptName[d], DeptPay[d]);
        SendClientMessage(i, C_GREEN, s);
    }
}

public OnPlayerConnect(playerid)
{
    P[playerid][pLogged] = false;
    P[playerid][pDuty] = false;
    P[playerid][pLevel] = 0;
    P[playerid][pDept] = 0;
    P[playerid][pInProp] = -1;
    P[playerid][pTries] = 0;
    DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
    SetPlayerColor(playerid, C_WHITE);

    new f[64], s[128];
    format(f, sizeof f, "Users/%s.ini", Name(playerid));
    if(fexist(f))
    {
        LoadPlayer(playerid);
        format(s, sizeof s, "{FF0000}DUKTUR RP\n{FFFFFF}Hos geldin {FF0000}%s\n{FFFFFF}Sifreni gir:", Name(playerid));
        ShowPlayerDialog(playerid, D_LOGIN, DIALOG_STYLE_PASSWORD, "Giris Yap", s, "Giris", "Cikis");
    }
    else
    {
        format(s, sizeof s, "{FF0000}DUKTUR RP\n{FFFFFF}Kayitli degilsin. Bir sifre belirle:");
        ShowPlayerDialog(playerid, D_REGISTER, DIALOG_STYLE_PASSWORD, "Kayit Ol", s, "Devam", "Cikis");
    }
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    SavePlayer(playerid);
    if(DutyLabel[playerid] != Text3D:INVALID_3DTEXT_ID) Delete3DTextLabel(DutyLabel[playerid]);
    P[playerid][pLogged] = false;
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
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    SendDeathMessage(killerid, playerid, reason);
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
            ShowPlayerDialog(playerid, D_GENDER, DIALOG_STYLE_LIST, "Karakter - Cinsiyet",
                "Erkek\nKadin", "Sec", "");
        }
        case D_GENDER:
        {
            P[playerid][pGender] = listitem;
            P[playerid][pSkin] = listitem == 0 ? 29 : 12;
            P[playerid][pCash] = 5000;
            P[playerid][pLevel] = 0;
            P[playerid][pDept] = 0;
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
            P[playerid][pDept] = listitem;
            P[playerid][pSkin] = DeptSkin[listitem];
            SetPlayerSkin(playerid, DeptSkin[listitem]);
            new s[64];
            format(s, sizeof s, "Meslegin: %s | Maas: $%d", DeptName[listitem], DeptPay[listitem]);
            SendClientMessage(playerid, C_BLUE, s);
        }
        case D_GALERI:
        {
            if(!response) return 1;
            if(GetPlayerMoney(playerid) < CarPrice[listitem])
                return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
            GivePlayerMoney(playerid, -CarPrice[listitem]);
            new Float:x, Float:y, Float:z, Float:a;
            GetPlayerPos(playerid, x, y, z);
            GetPlayerFacingAngle(playerid, a);
            new v = CreateVehicle(CarModel[listitem], x + 3.0, y, z, a, 0, 0, -1);
            PutPlayerInVehicle(playerid, v, 0);
            new s[80];
            format(s, sizeof s, "%s satin aldin! ($%d)", CarName[listitem], CarPrice[listitem]);
            SendClientMessage(playerid, C_GREEN, s);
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

    new cmd[32], prm[128], s[160], a[32], b[32];
    new Float:x, Float:y, Float:z;
    SplitCmd(cmdtext, cmd, prm);
    GetField(prm, 0, a);
    GetField(prm, 1, b);

    // ---------- Genel ----------
    if(!strcmp(cmd, "/yardim", true))
    {
        SendClientMessage(playerid, C_RED, "=== DUKTUR RP KOMUTLAR ===");
        SendClientMessage(playerid, C_WHITE, "/meslek /galeri /satinal /mulksat /gir /cik /mulklerim /para /duty");
        if(P[playerid][pLevel] >= 5) SendClientMessage(playerid, C_BLUE, "/ahelp ile admin komutlarini gor.");
        return 1;
    }
    if(!strcmp(cmd, "/para", true))
    {
        format(s, sizeof s, "Paran: $%d | Meslek: %s | Level: %d", GetPlayerMoney(playerid), DeptName[P[playerid][pDept]], P[playerid][pLevel]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/meslek", true))
    {
        new list[256];
        for(new i = 0; i < 7; i++)
        {
            format(s, sizeof s, "%s  ($%d)\n", DeptName[i], DeptPay[i]);
            strcat(list, s);
        }
        return ShowPlayerDialog(playerid, D_DEPT, DIALOG_STYLE_LIST, "Departman Sec", list, "Sec", "Iptal");
    }
    if(!strcmp(cmd, "/galeri", true))
    {
        new list[256];
        for(new i = 0; i < 6; i++)
        {
            format(s, sizeof s, "%s  -  $%d\n", CarName[i], CarPrice[i]);
            strcat(list, s);
        }
        return ShowPlayerDialog(playerid, D_GALERI, DIALOG_STYLE_LIST, "Arac Galerisi", list, "Satin Al", "Kapat");
    }

    // ---------- Ev / Mulk (oyuncu) ----------
    if(!strcmp(cmd, "/satinal", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(PrOwner[id][0]) return SendClientMessage(playerid, C_RED, "Bu mulk zaten satilmis.");
        if(GetPlayerMoney(playerid) < PrPrice[id]) return SendClientMessage(playerid, C_RED, "Yeterli paran yok!");
        GivePlayerMoney(playerid, -PrPrice[id]);
        strmid(PrOwner[id], Name(playerid), 0, strlen(Name(playerid)), MAX_PLAYER_NAME);
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulk #%d satin alindi! ($%d) /gir ile iceri gir.", id, PrPrice[id]);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/mulksat", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(strcmp(PrOwner[id], Name(playerid), true)) return SendClientMessage(playerid, C_RED, "Bu mulk senin degil.");
        new back = PrPrice[id] * 70 / 100;
        GivePlayerMoney(playerid, back);
        PrOwner[id][0] = 0;
        RefreshProp(id);
        SaveProps();
        format(s, sizeof s, "Mulku sattin, %%70 geri odeme: $%d", back);
        return SendClientMessage(playerid, C_GREEN, s);
    }
    if(!strcmp(cmd, "/gir", true))
    {
        new id = NearProp(playerid);
        if(id == -1) return SendClientMessage(playerid, C_RED, "Yakininda mulk yok.");
        if(strcmp(PrOwner[id], Name(playerid), true)) return SendClientMessage(playerid, C_RED, "Bu mulk senin degil.");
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
        new c = 0;
        for(new i = 0; i < MAX_PROPS; i++)
            if(PrUsed[i] && !strcmp(PrOwner[i], Name(playerid), true))
            {
                format(s, sizeof s, "Mulk #%d - Deger: $%d", i, PrPrice[i]);
                SendClientMessage(playerid, C_BLUE, s);
                c++;
            }
        if(!c) SendClientMessage(playerid, C_GREY, "Hic mulkun yok.");
        return 1;
    }

    // ---------- Admin: mulk ----------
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

    // ---------- Duty ----------
    if(!strcmp(cmd, "/duty", true))
    {
        if(!Need(playerid, 5)) return 1;
        if(!P[playerid][pDuty])
        {
            P[playerid][pDuty] = true;
            P[playerid][pOldSkin] = GetPlayerSkin(playerid);
            SetPlayerSkin(playerid, 17); // siyah takim
            SetPlayerColor(playerid, C_RED);
            DutyLabel[playerid] = Create3DTextLabel("ADMIN", C_RED, 0.0, 0.0, 0.0, 30.0, 0, 1);
            Attach3DTextLabelToPlayer(DutyLabel[playerid], playerid, 0.0, 0.0, 0.4);
            format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s artik gorevde (duty).", Name(playerid));
            SendClientMessageToAll(C_WHITE, s);
        }
        else
        {
            P[playerid][pDuty] = false;
            SetPlayerSkin(playerid, P[playerid][pOldSkin]);
            SetPlayerColor(playerid, C_WHITE);
            Delete3DTextLabel(DutyLabel[playerid]);
            DutyLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
            format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s gorevden ayrildi.", Name(playerid));
            SendClientMessageToAll(C_WHITE, s);
        }
        return 1;
    }

    // ---------- Admin komutlari ----------
    if(!strcmp(cmd, "/ahelp", true))
    {
        if(!Need(playerid, 5)) return 1;
        SendClientMessage(playerid, C_RED, "=== ADMIN KOMUTLARI ===");
        SendClientMessage(playerid, C_WHITE, "L5: /duty | L9: /goto /bring /heal /armor | L10: /kick /freeze /unfreeze");
        SendClientMessage(playerid, C_WHITE, "L11: /ban /car /dv /fix | L13: /mulkekle /mulksil /mulkfiyat /setjob /weather /time /announce");
        SendClientMessage(playerid, C_WHITE, "L14: /givecash | L15: /setlevel /saveall");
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
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s sunucudan atildi.", Name(t));
        SendClientMessageToAll(C_WHITE, s);
        return Kick(t);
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
        format(s, sizeof s, "{FF0000}[ADMIN] {FFFFFF}%s yasaklandi.", Name(t));
        SendClientMessageToAll(C_WHITE, s);
        return Ban(t);
    }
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
    if(!strcmp(cmd, "/fix", true))
    {
        if(!Need(playerid, 11)) return 1;
        new v = GetPlayerVehicleID(playerid);
        if(!v) return SendClientMessage(playerid, C_RED, "Aracta degilsin.");
        return RepairVehicle(v);
    }
    if(!strcmp(cmd, "/setjob", true))
    {
        if(!Need(playerid, 13)) return 1;
        new t = strval(a), d = strval(b);
        if(!ValidTarget(t) || d < 0 || d > 6) return SendClientMessage(playerid, C_GREY, "Kullanim: /setjob [id] [0-6] (0 Sivil,1 Polis,2 FBI,3 Ordu,4 Hastane,5 Belediye,6 Medya)");
        P[t][pDept] = d;
        P[t][pSkin] = DeptSkin[d];
        SetPlayerSkin(t, DeptSkin[d]);
        return SendClientMessage(playerid, C_GREEN, "Meslek ayarlandi.");
    }
    if(!strcmp(cmd, "/weather", true))
    {
        if(!Need(playerid, 13)) return 1;
        return SetWeather(strval(a));
    }
    if(!strcmp(cmd, "/time", true))
    {
        if(!Need(playerid, 13)) return 1;
        return SetWorldTime(strval(a));
    }
    if(!strcmp(cmd, "/announce", true))
    {
        if(!Need(playerid, 13)) return 1;
        format(s, sizeof s, "~r~DUKTUR RP~n~~w~%s", prm);
        return GameTextForAll(s, 5000, 3);
    }
    if(!strcmp(cmd, "/givecash", true))
    {
        if(!Need(playerid, 14)) return 1;
        new t = strval(a), m = strval(b);
        if(!ValidTarget(t)) return SendClientMessage(playerid, C_GREY, "Kullanim: /givecash [id] [miktar]");
        return GivePlayerMoney(t, m);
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
        return SendClientMessage(playerid, C_GREEN, "Her sey kaydedildi.");
    }

    SendClientMessage(playerid, C_GREY, "Bilinmeyen komut. /yardim");
    return 1;
}
