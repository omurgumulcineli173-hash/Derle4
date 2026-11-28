/*==============================================================
  DUKTUR RP - tek dosya gamemode (galeri + mulk + arac sistemi dahil)
  Plugin gerekmez (SA-MP'in dahili SQLite'i kullanilir).
  Derleme: pawno/qawno ile rp.pwn -> rp.amx
  Veritabani: scriptfiles/rp_server.db (otomatik olusur)

  NOT: Turkce karakter (s,g,i,u,o,c) kullanilmadi, cunku
  SA-MP istemcisinde bozuk gorunur.
==============================================================*/

#include <a_samp>

#pragma tabsize 0

// Sesli sohbet (SampVoice) kullanacaksan alttaki satirin basindaki // isaretini kaldir.
//#define SESI_AKTIF

#if defined SESI_AKTIF
    #include <sampvoice>
#endif

// ------------------------- AYARLAR -------------------------
#define SUNUCU_ADI       "Duktur Rp"
#define OTO_ADMIN_NICK   "Lebron123"   // bu nick ile girince otomatik en yuksek admin (5)
#define DB_DOSYA         "rp_server.db"
#define MAX_BINA         30
#define BASLANGIC_PARA   2500
#define PASAPORT_UCRET   500
#define ADMIN_SKIN       187
#define CINS_SKIN_SAYI   10

#define SPAWN_X          1481.0
#define SPAWN_Y          -1772.3
#define SPAWN_Z          18.79
#define SPAWN_A          0.0


// ----------------- GALERI / ARAC AYARLARI -----------------
// Galeri girisi (Belediye onu). /galeri bu noktanin 12 metre yakininda calisir.
#define GALERI_X        1486.0
#define GALERI_Y        -1766.0
#define GALERI_Z        18.79
// Test surusu aracinin dogdugu yer
#define TEST_X   1520.0
#define TEST_Y   -1690.0
#define TEST_Z   13.4
#define TEST_A   270.0
// Satin alinan aracin dogdugu yer
#define BUY_X    1530.0
#define BUY_Y    -1690.0
#define BUY_Z    13.4
#define BUY_A    270.0
// Bir oyuncunun sahip olabilecegi max arac
#define ARAC_LIMIT      3

#define C_BEYAZ          0xFFFFFFFF
#define C_KIRMIZI        0xFF0000FF
#define C_YESIL          0x33CC33FF
#define C_SARI           0xFFFF00FF
#define C_MAVI           0x3399FFFF
#define C_GRI            0xAFAFAFFF
#define C_TURUNCU        0xFF9900FF
#define C_ADMIN          0xFF4444FF

enum
{
    D_YOK,
    D_KAYIT,
    D_GIRIS,
    D_CINSIYET,
    D_SKIN,
    D_ISIM,
    D_GARDROP,
    D_ALIM,
    D_BILGI,
    D_APANEL,
    D_AP_HAVA,
    D_AP_SAAT,
    D_AP_DUYURU
}

// ---------------------- DEPARTMANLAR ----------------------
#define DEP_YOK       0
#define DEP_BELEDIYE  1
#define DEP_HASTANE   2
#define DEP_MEDYA     3
#define DEP_ORDU      4
#define DEP_FBI       5
#define DEP_POLIS     6

new DepAdi[7][10] = {"Sivil", "Belediye", "Hastane", "Medya", "Ordu", "FBI", "Polis"};
new DepRenk[7] = {0xFFFFFFFF, 0xCCCC00FF, 0xFF6699FF, 0xFF9900FF, 0x669900FF, 0x336699FF, 0x3366FFFF};
new DepSkinSay[7] = {0, 3, 3, 3, 2, 3, 5};
// Kiyafet (uniforma) skinleri. Istedigin skin ID ile degistirebilirsin.
new DepSkin[7][5] =
{
    {0, 0, 0, 0, 0},
    {17, 187, 240, 0, 0},
    {274, 275, 276, 0, 0},
    {24, 59, 98, 0, 0},
    {287, 61, 0, 0, 0},
    {286, 165, 166, 0, 0},
    {280, 281, 282, 283, 284}
};

// Bina ici (interior) hazir ayarlari: 0 = Polis, 1 = FBI, 2 = Belediye tipi
new Float:PresetKonum[3][3] =
{
    {246.783996, 63.900199, 1003.640625},
    {246.375991, 109.245994, 1003.218750},
    {389.8, 173.8, 1008.38}
};
new PresetInt[3] = {6, 10, 3};
// Her kurum varsayilan olarak hangi interior'u kullanir
new DepPreset[7] = {2, 2, 2, 2, 2, 1, 0};

// ---------------------- KARAKTER SKINLERI ----------------------
new ErkekSkin[CINS_SKIN_SAYI] = {7, 14, 15, 20, 21, 22, 23, 24, 29, 34};
new KadinSkin[CINS_SKIN_SAYI] = {9, 10, 11, 12, 13, 31, 38, 39, 40, 41};

new HavaListe[13] = {1, 2, 3, 4, 5, 10, 11, 12, 14, 15, 17, 18, 8};

// ---------------------- GLOBAL DEGISKENLER ----------------------
new DB:gDb;
new gHava = 1;
new bool:gHavaOto = true;
new gSaat = -1;

// Oyuncu verileri
new pDbId[MAX_PLAYERS];
new pAsama[MAX_PLAYERS];            // 0 yok, 1 giris/kayit, 2 cinsiyet, 3 skin, 4 isim, 5 oyunda
new pHata[MAX_PLAYERS];
new pTuz[MAX_PLAYERS];
new pHash[MAX_PLAYERS][40];
new pRpAdi[MAX_PLAYERS][MAX_PLAYER_NAME];
new pSkin[MAX_PLAYERS];
new pParaKayit[MAX_PLAYERS];
new pAdmin[MAX_PLAYERS];
new pDep[MAX_PLAYERS];
new pRutbe[MAX_PLAYERS];
new pPasaport[MAX_PLAYERS];
new pCins[MAX_PLAYERS];
new pSkinIdx[MAX_PLAYERS];
new pSonTP[MAX_PLAYERS];
new pIcBina[MAX_PLAYERS];
new pGardBina[MAX_PLAYERS];
new pAlimBina[MAX_PLAYERS];
new pArac[MAX_PLAYERS];
new bool:pOtoAdmin[MAX_PLAYERS];
new pDutySkin[MAX_PLAYERS];
new bool:pDuty[MAX_PLAYERS];
new bool:pHudVar[MAX_PLAYERS];
new Text3D:pAdminLabel[MAX_PLAYERS];
new PlayerText:pHud[MAX_PLAYERS];

#if defined SESI_AKTIF
new SV_LSTREAM:pLStream[MAX_PLAYERS] = { SV_NULL, ... };
#endif

// Bina verileri
new bool:bVar[MAX_BINA];
new bDb[MAX_BINA];
new bDep[MAX_BINA];
new bPreset[MAX_BINA];
new Float:bGiris[MAX_BINA][3];
new Float:bGard[MAX_BINA][3];
new Float:bAlim[MAX_BINA][3];
new bPkEnt[MAX_BINA];
new bPkExit[MAX_BINA];
new bPkWard[MAX_BINA];
new bPkApp[MAX_BINA];
new Text3D:bLbl[MAX_BINA][4];

forward Saniye();
forward HavaDegis();
forward OtoKaydet();
forward GirisBaslat(playerid);
forward KickGec(playerid);
forward BanGec(playerid);

// ============================================================
//                       YARDIMCI FONKSIYONLAR
// ============================================================

stock Esc(const src[], dest[], len = sizeof dest)
{
    new j = 0;
    for (new i = 0; src[i] != EOS && j < len - 2; i++)
    {
        if (src[i] == '\'') dest[j++] = '\'';
        dest[j++] = src[i];
    }
    dest[j] = EOS;
}

stock Sorgu(const q[])
{
    new DBResult:r = db_query(gDb, q);
    if (_:r != 0) db_free_result(r);
}

stock SifreHash(const sifre[], tuz, hash[], len = sizeof hash)
{
    new h1 = 5381, h2 = 0, s[64];
    format(s, sizeof s, "%d%s", tuz, sifre);
    for (new i = 0; s[i] != EOS; i++)
    {
        h1 = ((h1 << 5) + h1) + s[i];
        h2 = s[i] + (h2 << 6) + (h2 << 16) - h2;
    }
    format(hash, len, "%d-%d", h1, h2);
}

stock Param(const str[], &idx, dest[], len = sizeof dest)
{
    while (str[idx] == ' ') idx++;
    new i = 0;
    while (str[idx] != ' ' && str[idx] != EOS && i < len - 1)
    {
        dest[i++] = str[idx++];
    }
    dest[i] = EOS;
    return i;
}

stock Kalan(const str[], idx, dest[], len = sizeof dest)
{
    while (str[idx] == ' ') idx++;
    format(dest, len, "%s", str[idx]);
    return strlen(dest);
}

stock HedefBul(const s[])
{
    if (!strlen(s)) return INVALID_PLAYER_ID;
    if (s[0] >= '0' && s[0] <= '9')
    {
        new id = strval(s);
        if (id >= 0 && id < MAX_PLAYERS && IsPlayerConnected(id) && pAsama[id] == 5) return id;
        return INVALID_PLAYER_ID;
    }
    new n[MAX_PLAYER_NAME];
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i) || pAsama[i] != 5) continue;
        GetPlayerName(i, n, sizeof n);
        if (strfind(n, s, true) != -1) return i;
    }
    return INVALID_PLAYER_ID;
}

stock RpAd(playerid, dest[], len = sizeof dest)
{
    GetPlayerName(playerid, dest, len);
    for (new i = 0; dest[i] != EOS; i++)
    {
        if (dest[i] == '_') dest[i] = ' ';
    }
}

stock CinsSkin(cins, idx)
{
    if (cins == 0) return ErkekSkin[idx];
    return KadinSkin[idx];
}

stock YakinMesaj(playerid, color, const msg[], Float:range = 20.0)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new vw = GetPlayerVirtualWorld(playerid);
    new itr = GetPlayerInterior(playerid);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i) || pAsama[i] != 5) continue;
        if (GetPlayerVirtualWorld(i) != vw || GetPlayerInterior(i) != itr) continue;
        if (IsPlayerInRangeOfPoint(i, range, x, y, z)) SendClientMessage(i, color, msg);
    }
}

stock AdminMesaj(color, const msg[])
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && pAsama[i] == 5 && pAdmin[i] >= 1) SendClientMessage(i, color, msg);
    }
}

stock Duyuru(const msg[])
{
    SendClientMessageToAll(C_KIRMIZI, " ");
    SendClientMessageToAll(C_KIRMIZI, "[DUYURU]");
    SendClientMessageToAll(C_BEYAZ, msg);
    SendClientMessageToAll(C_KIRMIZI, " ");
}

stock YetkiYok(playerid)
{
    SendClientMessage(playerid, C_GRI, "Bu komutu kullanma yetkin yok.");
    return 1;
}

stock AdminKontrol(playerid, lvl)
{
    if (pAdmin[playerid] < lvl)
    {
        SendClientMessage(playerid, C_GRI, "Bu komutu kullanma yetkin yok.");
        return 0;
    }
    if (!pDuty[playerid])
    {
        SendClientMessage(playerid, C_GRI, "Once /duty yazarak admin moduna gecmelisin.");
        return 0;
    }
    return 1;
}

stock RenkAyarla(playerid)
{
    if (pDuty[playerid]) SetPlayerColor(playerid, C_KIRMIZI);
    else if (pDep[playerid] > 0) SetPlayerColor(playerid, DepRenk[pDep[playerid]]);
    else SetPlayerColor(playerid, 0xE0E0E0FF);
}


// ============================================================
//        OTOMATIK ADMIN (OTO_ADMIN_NICK)
// ============================================================
stock OtoAdminUygula(playerid)
{
    if (!pOtoAdmin[playerid]) return 0;
    if (pAdmin[playerid] < 5)
    {
        pAdmin[playerid] = 5;
        SendClientMessage(playerid, C_YESIL, "Otomatik olarak en yuksek admin seviyesi (5) verildi. /duty ile goreve basla.");
    }
    return 1;
}

// ============================================================
//                          HESAP SISTEMI
// ============================================================

stock HesapKaydet(playerid)
{
    if (pAsama[playerid] != 5 || pDbId[playerid] <= 0) return 0;
    new q[300], e[64];
    Esc(pRpAdi[playerid], e);
    format(q, sizeof q, "UPDATE hesaplar SET rpadi='%s',skin=%d,para=%d,admin=%d,dep=%d,rutbe=%d,pasaport=%d,cins=%d WHERE id=%d",
        e, pSkin[playerid], GetPlayerMoney(playerid), pAdmin[playerid], pDep[playerid], pRutbe[playerid], pPasaport[playerid], pCins[playerid], pDbId[playerid]);
    Sorgu(q);
    return 1;
}

stock HesapYukle(playerid)
{
    new q[200], f[40];
    format(q, sizeof q, "SELECT rpadi,skin,para,admin,dep,rutbe,pasaport,cins FROM hesaplar WHERE id=%d", pDbId[playerid]);
    new DBResult:r = db_query(gDb, q);
    if (_:r == 0) return 0;
    if (db_num_rows(r) < 1)
    {
        db_free_result(r);
        return 0;
    }
    db_get_field(r, 0, pRpAdi[playerid], MAX_PLAYER_NAME);
    db_get_field(r, 1, f, sizeof f); pSkin[playerid] = strval(f);
    db_get_field(r, 2, f, sizeof f); pParaKayit[playerid] = strval(f);
    db_get_field(r, 3, f, sizeof f); pAdmin[playerid] = strval(f);
    db_get_field(r, 4, f, sizeof f); pDep[playerid] = strval(f);
    db_get_field(r, 5, f, sizeof f); pRutbe[playerid] = strval(f);
    db_get_field(r, 6, f, sizeof f); pPasaport[playerid] = strval(f);
    db_get_field(r, 7, f, sizeof f); pCins[playerid] = strval(f);
    db_free_result(r);
    return 1;
}

stock GirisDialog(playerid)
{
    new s[200], ad[MAX_PLAYER_NAME];
    GetPlayerName(playerid, ad, sizeof ad);
    if (pDbId[playerid] > 0)
    {
        format(s, sizeof s, "Tekrar hos geldin %s!\nDevam etmek icin sifreni gir:", ad);
        ShowPlayerDialog(playerid, D_GIRIS, DIALOG_STYLE_PASSWORD, "Giris Yap", s, "Giris", "Cikis");
    }
    else
    {
        format(s, sizeof s, "%s sunucusuna hos geldin %s!\nHesabin yok. Bir sifre belirle (4-24 karakter):", SUNUCU_ADI, ad);
        ShowPlayerDialog(playerid, D_KAYIT, DIALOG_STYLE_PASSWORD, "Kayit Ol", s, "Kayit Ol", "Cikis");
    }
}

stock CinsiyetDialog(playerid)
{
    ShowPlayerDialog(playerid, D_CINSIYET, DIALOG_STYLE_LIST, "Karakter - Cinsiyet", "Erkek\nKadin", "Devam", "");
}

stock SkinDialogGoster(playerid)
{
    new s[160];
    format(s, sizeof s, "Karakter %d / %d\nSkin ID: %d\n\nBegendiysen 'Sec', degilse 'Sonraki' tusuna bas.",
        pSkinIdx[playerid] + 1, CINS_SKIN_SAYI, CinsSkin(pCins[playerid], pSkinIdx[playerid]));
    ShowPlayerDialog(playerid, D_SKIN, DIALOG_STYLE_MSGBOX, "Karakter Secimi", s, "Sec", "Sonraki");
}

stock IsimDialog(playerid)
{
    ShowPlayerDialog(playerid, D_ISIM, DIALOG_STYLE_INPUT, "Karakter Ismi",
        "Rol ismini Ad_Soyad seklinde yaz.\nOrnek: Ahmet_Yilmaz\n\nSadece harf kullan, arada tek bir _ olsun.",
        "Onayla", "");
}

stock RpAdGecerli(const ad[])
{
    new len = strlen(ad), alt = -1;
    if (len < 5 || len > 22) return 0;
    for (new i = 0; i < len; i++)
    {
        if (ad[i] == '_')
        {
            if (alt != -1 || i == 0 || i == len - 1) return 0;
            alt = i;
        }
        else if (!((ad[i] >= 'a' && ad[i] <= 'z') || (ad[i] >= 'A' && ad[i] <= 'Z'))) return 0;
    }
    if (alt == -1) return 0;
    return 1;
}

stock HudOlustur(playerid)
{
    if (pHudVar[playerid]) return 1;
    pHud[playerid] = CreatePlayerTextDraw(playerid, 320.0, 427.0, "_");
    PlayerTextDrawAlignment(playerid, pHud[playerid], 2);
    PlayerTextDrawFont(playerid, pHud[playerid], 1);
    PlayerTextDrawLetterSize(playerid, pHud[playerid], 0.28, 1.1);
    PlayerTextDrawColor(playerid, pHud[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, pHud[playerid], 1);
    PlayerTextDrawSetProportional(playerid, pHud[playerid], 1);
    PlayerTextDrawShow(playerid, pHud[playerid]);
    pHudVar[playerid] = true;
    return 1;
}

stock KarakterTamamla(playerid)
{
    pAsama[playerid] = 5;
    pParaKayit[playerid] = BASLANGIC_PARA;
    TogglePlayerControllable(playerid, 1);
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, BASLANGIC_PARA);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
    SetPlayerFacingAngle(playerid, SPAWN_A);
    SetCameraBehindPlayer(playerid);
    SetPlayerSkin(playerid, pSkin[playerid]);
    pIcBina[playerid] = -1;
    RenkAyarla(playerid);
    HudOlustur(playerid);
    HesapKaydet(playerid);
    OtoAdminUygula(playerid);
    HesapKaydet(playerid);
    SendClientMessage(playerid, C_YESIL, "Karakterin olusturuldu. Iyi roller!");
    SendClientMessage(playerid, C_SARI, "Bir kuruma katilmak icin once Belediye'den PASAPORT almalisin.");
    SendClientMessage(playerid, C_BEYAZ, "Komutlar icin /yardim yaz.");
}

// ============================================================
//                          BINA SISTEMI
// ============================================================

stock BinaKur(k)
{
    new vw = 1000 + k;
    new p = bPreset[k];
    new d = bDep[k];
    new s[80];

    bPkEnt[k] = CreatePickup(1318, 1, bGiris[k][0], bGiris[k][1], bGiris[k][2], 0);
    format(s, sizeof s, "%s\nGirmek icin uzerine yuru", DepAdi[d]);
    bLbl[k][0] = Create3DTextLabel(s, DepRenk[d], bGiris[k][0], bGiris[k][1], bGiris[k][2] + 0.8, 15.0, 0, 1);

    bPkExit[k] = CreatePickup(1318, 1, PresetKonum[p][0], PresetKonum[p][1], PresetKonum[p][2], vw);
    bLbl[k][1] = Create3DTextLabel("Cikis", C_BEYAZ, PresetKonum[p][0], PresetKonum[p][1], PresetKonum[p][2] + 0.8, 8.0, vw, 1);

    bPkWard[k] = CreatePickup(1275, 1, bGard[k][0], bGard[k][1], bGard[k][2], vw);
    format(s, sizeof s, "%s Gardrop\nUniforma giymek icin uzerine yuru", DepAdi[d]);
    bLbl[k][2] = Create3DTextLabel(s, C_MAVI, bGard[k][0], bGard[k][1], bGard[k][2] + 0.8, 8.0, vw, 1);

    bPkApp[k] = CreatePickup(1239, 1, bAlim[k][0], bAlim[k][1], bAlim[k][2], vw);
    if (d == DEP_BELEDIYE) format(s, sizeof s, "Pasaport / Alim\nIslem yapmak icin uzerine yuru");
    else format(s, sizeof s, "%s Alim\nBasvurmak icin uzerine yuru", DepAdi[d]);
    bLbl[k][3] = Create3DTextLabel(s, C_YESIL, bAlim[k][0], bAlim[k][1], bAlim[k][2] + 0.8, 8.0, vw, 1);
}

stock BinaKaldir(k)
{
    DestroyPickup(bPkEnt[k]);
    DestroyPickup(bPkExit[k]);
    DestroyPickup(bPkWard[k]);
    DestroyPickup(bPkApp[k]);
    for (new i = 0; i < 4; i++) Delete3DTextLabel(bLbl[k][i]);
}

stock BinalariYukle()
{
    new DBResult:r = db_query(gDb, "SELECT id,dep,preset,ex,ey,ez,wx,wy,wz,ax,ay,az FROM binalar");
    if (_:r == 0) return 0;
    new n = db_num_rows(r);
    for (new k = 0; k < n && k < MAX_BINA; k++)
    {
        new f[32];
        db_get_field(r, 0, f, sizeof f); bDb[k] = strval(f);
        db_get_field(r, 1, f, sizeof f); bDep[k] = strval(f);
        db_get_field(r, 2, f, sizeof f); bPreset[k] = strval(f);
        db_get_field(r, 3, f, sizeof f); bGiris[k][0] = floatstr(f);
        db_get_field(r, 4, f, sizeof f); bGiris[k][1] = floatstr(f);
        db_get_field(r, 5, f, sizeof f); bGiris[k][2] = floatstr(f);
        db_get_field(r, 6, f, sizeof f); bGard[k][0] = floatstr(f);
        db_get_field(r, 7, f, sizeof f); bGard[k][1] = floatstr(f);
        db_get_field(r, 8, f, sizeof f); bGard[k][2] = floatstr(f);
        db_get_field(r, 9, f, sizeof f); bAlim[k][0] = floatstr(f);
        db_get_field(r, 10, f, sizeof f); bAlim[k][1] = floatstr(f);
        db_get_field(r, 11, f, sizeof f); bAlim[k][2] = floatstr(f);
        bVar[k] = true;
        BinaKur(k);
        db_next_row(r);
    }
    db_free_result(r);
    printf("[RP] %d bina yuklendi.", n);
    return 1;
}

stock BinaKaydet(k)
{
    new q[300];
    format(q, sizeof q, "UPDATE binalar SET wx=%f,wy=%f,wz=%f,ax=%f,ay=%f,az=%f WHERE id=%d",
        bGard[k][0], bGard[k][1], bGard[k][2], bAlim[k][0], bAlim[k][1], bAlim[k][2], bDb[k]);
    Sorgu(q);
}

stock BinaGir(playerid, k)
{
    new p = bPreset[k];
    SetPlayerInterior(playerid, PresetInt[p]);
    SetPlayerVirtualWorld(playerid, 1000 + k);
    SetPlayerPos(playerid, PresetKonum[p][0], PresetKonum[p][1], PresetKonum[p][2]);
    SetCameraBehindPlayer(playerid);
    pIcBina[playerid] = k;
    pSonTP[playerid] = GetTickCount();
}

stock BinaCik(playerid, k)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, bGiris[k][0], bGiris[k][1], bGiris[k][2] + 0.3);
    SetCameraBehindPlayer(playerid);
    pIcBina[playerid] = -1;
    pSonTP[playerid] = GetTickCount();
}

stock GardropAc(playerid, k)
{
    new d = bDep[k];
    if (pDep[playerid] != d)
    {
        SendClientMessage(playerid, C_GRI, "Bu kurumun uyesi degilsin, gardrobu kullanamazsin.");
        return 1;
    }
    new s[200];
    for (new i = 0; i < DepSkinSay[d]; i++)
    {
        format(s, sizeof s, "%sUniforma %d (Skin %d)\n", s, i + 1, DepSkin[d][i]);
    }
    strcat(s, "Sivil kiyafetime don");
    pGardBina[playerid] = k;
    ShowPlayerDialog(playerid, D_GARDROP, DIALOG_STYLE_LIST, "Gardrop", s, "Giy", "Kapat");
    return 1;
}

stock AlimAc(playerid, k)
{
    pAlimBina[playerid] = k;
    if (bDep[k] == DEP_BELEDIYE)
    {
        new s[100];
        format(s, sizeof s, "Pasaport Al ($%d)\nBelediye Calisani Ol", PASAPORT_UCRET);
        ShowPlayerDialog(playerid, D_ALIM, DIALOG_STYLE_LIST, "Belediye - Islemler", s, "Sec", "Kapat");
    }
    else
    {
        new s[100];
        format(s, sizeof s, "%s Kurumuna Basvur (Pasaport gerekli)", DepAdi[bDep[k]]);
        ShowPlayerDialog(playerid, D_ALIM, DIALOG_STYLE_LIST, "Alim", s, "Sec", "Kapat");
    }
    return 1;
}

// ============================================================
//                       ADMIN / DUTY SISTEMI
// ============================================================

stock DutyDegistir(playerid)
{
    new ad[MAX_PLAYER_NAME], s[100];
    GetPlayerName(playerid, ad, sizeof ad);
    if (!pDuty[playerid])
    {
        pDuty[playerid] = true;
        pDutySkin[playerid] = GetPlayerSkin(playerid);
        SetPlayerSkin(playerid, ADMIN_SKIN);
        pAdminLabel[playerid] = Create3DTextLabel("ADMIN", C_KIRMIZI, 0.0, 0.0, 0.0, 40.0, -1, 1);
        Attach3DTextLabelToPlayer(pAdminLabel[playerid], playerid, 0.0, 0.0, 0.35);
        SetPlayerHealth(playerid, 100.0);
        SetPlayerArmour(playerid, 100.0);
        RenkAyarla(playerid);
        format(s, sizeof s, "[ADMIN] %s admin gorevine basladi.", ad);
        AdminMesaj(C_ADMIN, s);
        SendClientMessage(playerid, C_YESIL, "Admin moduna gectin. Ustunde kirmizi ADMIN yaziyor, takim elbise giydin.");
    }
    else
    {
        pDuty[playerid] = false;
        Delete3DTextLabel(pAdminLabel[playerid]);
        SetPlayerSkin(playerid, pDutySkin[playerid]);
        RenkAyarla(playerid);
        format(s, sizeof s, "[ADMIN] %s admin gorevinden ayrildi.", ad);
        AdminMesaj(C_ADMIN, s);
        SendClientMessage(playerid, C_YESIL, "Admin modundan ciktin, oyuncu moduna dondun.");
    }
}


// ============================================================
//            GALERI NOKTASI + KALICI ARAC SAHIPLIGI
// ============================================================
#define MAX_OARAC       200
#define ARAC_GETIR_UCRET 500
#define ARAC_SATIS_ORAN  70

#define DLG_ARAC_LISTE  7720
#define DLG_ARAC_ISLEM  7721

new bool:oVar[MAX_OARAC];
new oDb[MAX_OARAC];
new oSahip[MAX_OARAC];
new oModel[MAX_OARAC];
new oRenk[MAX_OARAC];
new oFiyat[MAX_OARAC];
new oVeh[MAX_OARAC];
new bool:oKilit[MAX_OARAC];
new oAd[MAX_OARAC][40];
new oPlaka[MAX_OARAC][12];
new Float:oPos[MAX_OARAC][4];
new pAracSec[MAX_PLAYERS];
new pAracMap[MAX_PLAYERS][ARAC_LIMIT];
new Text3D:gGaleriLbl;
new gGaleriPickup;

stock Arac_Slot(vehicleid)
{
    for (new i = 0; i < MAX_OARAC; i++)
    {
        if (oVar[i] && oVeh[i] == vehicleid) return i;
    }
    return -1;
}

stock Arac_SahipSayisi(dbid)
{
    new n = 0;
    for (new i = 0; i < MAX_OARAC; i++)
    {
        if (oVar[i] && oSahip[i] == dbid) n++;
    }
    return n;
}

stock Arac_Plaka(dest[], len = sizeof dest)
{
    format(dest, len, "34 DKT %03d", 100 + random(900));
}

stock Arac_Spawn(slot)
{
    oVeh[slot] = CreateVehicle(oModel[slot], oPos[slot][0], oPos[slot][1], oPos[slot][2], oPos[slot][3], oRenk[slot], oRenk[slot], 600);
    if (oVeh[slot] == INVALID_VEHICLE_ID) return 0;
    SetVehicleNumberPlate(oVeh[slot], oPlaka[slot]);
    return 1;
}

stock Arac_Kaydet(slot)
{
    if (!oVar[slot]) return 0;
    if (oVeh[slot] != INVALID_VEHICLE_ID && oVeh[slot] > 0)
    {
        GetVehiclePos(oVeh[slot], oPos[slot][0], oPos[slot][1], oPos[slot][2]);
        GetVehicleZAngle(oVeh[slot], oPos[slot][3]);
    }
    new q[200];
    format(q, sizeof q, "UPDATE araclar SET x=%f,y=%f,z=%f,a=%f WHERE id=%d", oPos[slot][0], oPos[slot][1], oPos[slot][2], oPos[slot][3], oDb[slot]);
    Sorgu(q);
    return 1;
}

// Yeni arac ekler. Satin alinan arac galeri cikisinda dogar ve oyuncu icine biner.
stock Arac_Ekle(playerid, model, col, const ad[], fiyat)
{
    new k = -1;
    for (new i = 0; i < MAX_OARAC; i++)
    {
        if (!oVar[i]) { k = i; break; }
    }
    if (k == -1) return 0;

    oSahip[k] = pDbId[playerid];
    oModel[k] = model;
    oRenk[k] = col;
    oFiyat[k] = fiyat;
    oKilit[k] = true;
    format(oAd[k], 40, "%s", ad);
    Arac_Plaka(oPlaka[k], 12);
    oPos[k][0] = BUY_X; oPos[k][1] = BUY_Y; oPos[k][2] = BUY_Z; oPos[k][3] = BUY_A;
    if (!Arac_Spawn(k)) return 0;

    new q[400], e[48], f[16];
    Esc(oAd[k], e);
    format(q, sizeof q, "INSERT INTO araclar (sahip,model,renk,fiyat,ad,plaka,x,y,z,a) VALUES (%d,%d,%d,%d,'%s','%s',%f,%f,%f,%f)",
        oSahip[k], model, col, fiyat, e, oPlaka[k], oPos[k][0], oPos[k][1], oPos[k][2], oPos[k][3]);
    Sorgu(q);
    new DBResult:r = db_query(gDb, "SELECT last_insert_rowid()");
    if (_:r != 0)
    {
        db_get_field(r, 0, f, sizeof f);
        oDb[k] = strval(f);
        db_free_result(r);
    }
    oVar[k] = true;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    PutPlayerInVehicle(playerid, oVeh[k], 0);
    return 1;
}

stock Arac_Sil(slot)
{
    new q[60];
    format(q, sizeof q, "DELETE FROM araclar WHERE id=%d", oDb[slot]);
    Sorgu(q);
    if (oVeh[slot] > 0) DestroyVehicle(oVeh[slot]);
    oVar[slot] = false;
    oVeh[slot] = INVALID_VEHICLE_ID;
    oSahip[slot] = 0;
}

// Oyuncu girince araclarini son park yerinde dogurur.
stock Arac_Yukle(playerid)
{
    new q[120], f[48];
    format(q, sizeof q, "SELECT id,model,renk,fiyat,ad,plaka,x,y,z,a FROM araclar WHERE sahip=%d LIMIT %d", pDbId[playerid], ARAC_LIMIT);
    new DBResult:r = db_query(gDb, q);
    if (_:r == 0) return 0;
    new n = db_num_rows(r);
    for (new j = 0; j < n; j++)
    {
        new k = -1;
        for (new i = 0; i < MAX_OARAC; i++)
        {
            if (!oVar[i]) { k = i; break; }
        }
        if (k == -1) break;
        db_get_field(r, 0, f, sizeof f); oDb[k] = strval(f);
        db_get_field(r, 1, f, sizeof f); oModel[k] = strval(f);
        db_get_field(r, 2, f, sizeof f); oRenk[k] = strval(f);
        db_get_field(r, 3, f, sizeof f); oFiyat[k] = strval(f);
        db_get_field(r, 4, oAd[k], 40);
        db_get_field(r, 5, oPlaka[k], 12);
        db_get_field(r, 6, f, sizeof f); oPos[k][0] = floatstr(f);
        db_get_field(r, 7, f, sizeof f); oPos[k][1] = floatstr(f);
        db_get_field(r, 8, f, sizeof f); oPos[k][2] = floatstr(f);
        db_get_field(r, 9, f, sizeof f); oPos[k][3] = floatstr(f);
        oSahip[k] = pDbId[playerid];
        oKilit[k] = true;
        if (Arac_Spawn(k)) oVar[k] = true;
        db_next_row(r);
    }
    db_free_result(r);
    return 1;
}

// Oyuncu cikinca araclari kaydedilir ve haritadan kaldirilir.
stock Arac_Kaldir(playerid)
{
    if (pDbId[playerid] <= 0) return 0;
    for (new i = 0; i < MAX_OARAC; i++)
    {
        if (!oVar[i] || oSahip[i] != pDbId[playerid]) continue;
        Arac_Kaydet(i);
        if (oVeh[i] > 0) DestroyVehicle(oVeh[i]);
        oVar[i] = false;
        oVeh[i] = INVALID_VEHICLE_ID;
        oSahip[i] = 0;
    }
    return 1;
}

stock Arac_HepsiniKaydet()
{
    for (new i = 0; i < MAX_OARAC; i++)
    {
        if (oVar[i]) Arac_Kaydet(i);
    }
}

stock Arac_Init()
{
    Sorgu("CREATE TABLE IF NOT EXISTS araclar (id INTEGER PRIMARY KEY AUTOINCREMENT, sahip INTEGER, model INTEGER, renk INTEGER, fiyat INTEGER, ad TEXT, plaka TEXT, x REAL, y REAL, z REAL, a REAL)");
    for (new i = 0; i < MAX_OARAC; i++)
    {
        oVar[i] = false;
        oVeh[i] = INVALID_VEHICLE_ID;
    }
    gGaleriPickup = CreatePickup(1274, 1, GALERI_X, GALERI_Y, GALERI_Z, 0);
    gGaleriLbl = Create3DTextLabel("DUKTUR RP GALERI\n/galeri yazarak arac sec ve satin al", 0xFFC800FF, GALERI_X, GALERI_Y, GALERI_Z + 0.8, 20.0, 0, 1);
    return 1;
}

// Kullanici yakin degilken surucu koltuguna oturmaya calisanlari engeller.
stock Arac_Durum(playerid, newstate)
{
    if (newstate != PLAYER_STATE_DRIVER && newstate != PLAYER_STATE_PASSENGER) return 0;
    new k = Arac_Slot(GetPlayerVehicleID(playerid));
    if (k == -1) return 0;
    if (oSahip[k] == pDbId[playerid]) return 0;
    if (oKilit[k])
    {
        RemovePlayerFromVehicle(playerid);
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        SetPlayerPos(playerid, x, y, z + 0.5);
        GameTextForPlayer(playerid, "~r~Arac kilitli", 2000, 3);
        return 1;
    }
    return 0;
}

stock Arac_ListeAc(playerid)
{
    new s[300], t[80], n = 0;
    for (new i = 0; i < ARAC_LIMIT; i++) pAracMap[playerid][i] = -1;
    for (new i = 0; i < MAX_OARAC && n < ARAC_LIMIT; i++)
    {
        if (!oVar[i] || oSahip[i] != pDbId[playerid]) continue;
        if (oKilit[i]) format(t, sizeof t, "%s  [%s]  Kilitli\n", oAd[i], oPlaka[i]);
        else format(t, sizeof t, "%s  [%s]  Acik\n", oAd[i], oPlaka[i]);
        strcat(s, t);
        pAracMap[playerid][n] = i;
        n++;
    }
    if (!n)
    {
        SendClientMessage(playerid, C_GRI, "Hic aracin yok. Galeriden arac alabilirsin.");
        return 1;
    }
    ShowPlayerDialog(playerid, DLG_ARAC_LISTE, DIALOG_STYLE_LIST, "Araclarim", s, "Sec", "Kapat");
    return 1;
}

stock Arac_Komut(playerid, const cmd[])
{
    if (!strcmp(cmd, "/araclarim", true))
    {
        Arac_ListeAc(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/kilit", true))
    {
        new k = Arac_Slot(GetPlayerVehicleID(playerid));
        if (k == -1 || oSahip[k] != pDbId[playerid])
        {
            // araca binmediyse en yakin kendi aracini bul
            new Float:x, Float:y, Float:z;
            k = -1;
            for (new i = 0; i < MAX_OARAC; i++)
            {
                if (!oVar[i] || oSahip[i] != pDbId[playerid] || oVeh[i] < 1) continue;
                GetVehiclePos(oVeh[i], x, y, z);
                if (IsPlayerInRangeOfPoint(playerid, 6.0, x, y, z)) { k = i; break; }
            }
        }
        if (k == -1) return SendClientMessage(playerid, C_GRI, "Yakininda kendi aracin yok."), 1;
        oKilit[k] = !oKilit[k];
        if (oKilit[k]) GameTextForPlayer(playerid, "~r~Arac Kilitlendi", 2000, 3);
        else GameTextForPlayer(playerid, "~g~Arac Acildi", 2000, 3);
        return 1;
    }
    if (!strcmp(cmd, "/parket", true))
    {
        new k = Arac_Slot(GetPlayerVehicleID(playerid));
        if (k == -1 || oSahip[k] != pDbId[playerid] || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return SendClientMessage(playerid, C_GRI, "Park etmek icin kendi aracinin surucu koltugunda olmalisin."), 1;
        Arac_Kaydet(k);
        SendClientMessage(playerid, C_YESIL, "Arac bulundugun yere park edildi ve kaydedildi.");
        return 1;
    }
    return 0;
}

stock Arac_DlgResp(playerid, dialogid, response, listitem)
{
    if (dialogid == DLG_ARAC_LISTE)
    {
        if (!response) return 1;
        if (listitem < 0 || listitem >= ARAC_LIMIT || pAracMap[playerid][listitem] == -1) return 1;
        pAracSec[playerid] = pAracMap[playerid][listitem];
        new s[120];
        format(s, sizeof s, "Aracimi yanima getir ($%d)\nAracimi sat ($%d)", ARAC_GETIR_UCRET, (oFiyat[pAracSec[playerid]] * ARAC_SATIS_ORAN) / 100);
        ShowPlayerDialog(playerid, DLG_ARAC_ISLEM, DIALOG_STYLE_LIST, oAd[pAracSec[playerid]], s, "Sec", "Geri");
        return 1;
    }
    if (dialogid == DLG_ARAC_ISLEM)
    {
        if (!response) { Arac_ListeAc(playerid); return 1; }
        new k = pAracSec[playerid];
        if (k < 0 || k >= MAX_OARAC || !oVar[k] || oSahip[k] != pDbId[playerid]) return 1;
        if (listitem == 0)
        {
            if (GetPlayerMoney(playerid) < ARAC_GETIR_UCRET) return SendClientMessage(playerid, C_KIRMIZI, "Yeterli paran yok."), 1;
            if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return SendClientMessage(playerid, C_GRI, "Bina icindeyken araci getiremezsin."), 1;
            new Float:x, Float:y, Float:z, Float:a;
            GetPlayerPos(playerid, x, y, z);
            GetPlayerFacingAngle(playerid, a);
            GivePlayerMoney(playerid, -ARAC_GETIR_UCRET);
            SetVehiclePos(oVeh[k], x + 3.0, y, z + 0.5);
            SetVehicleZAngle(oVeh[k], a);
            Arac_Kaydet(k);
            SendClientMessage(playerid, C_YESIL, "Araciniz yanina getirildi.");
        }
        else
        {
            new para = (oFiyat[k] * ARAC_SATIS_ORAN) / 100, s[80];
            Arac_Sil(k);
            GivePlayerMoney(playerid, para);
            HesapKaydet(playerid);
            format(s, sizeof s, "Araci galeriye $%d karsiliginda sattin.", para);
            SendClientMessage(playerid, C_YESIL, s);
        }
        return 1;
    }
    return 0;
}

// ============================================================
//                  GALERI SISTEMI (DUKTUR RP)
// ============================================================


// ------------------------------------------------------------
//  AYARLAR
// ------------------------------------------------------------
#define GAL_P              50          // desteklenen max oyuncu slotu (maxplayers 30 ise yeter)
#define GAL_TEST_SURE      120         // test surusu suresi (saniye)
#define GAL_VIP_KONTROL    0           // 1 yaparsan VIP araclar icin SetPVarInt(playerid,"VIP",1) sart


// Kamera acilari (n/Arka/Yan butonlari). Araba ters gorunurse degistir.
#define CAM_ON   330.0
#define CAM_ARKA 150.0
#define CAM_YAN  60.0

// ------------------------------------------------------------
//  SABITLER
// ------------------------------------------------------------
#define MAX_GAL_VEH   130
#define GAL_CATS      13
#define GAL_TURK      11
#define GAL_FAV       12
#define GAL_CARDS     6
#define GAL_COLS      6
#define MAX_GAL_TD    220

// --- ARAYUZ OLCEGI (kucultme) ---
// GAL_SC: 1.0 = eski buyuk hali, 0.80 = daha kucuk. Daha da kucuk istersen 0.75 yap.
// GAL_OX / GAL_OY: arayuzun ekrandaki kaydirmasi (OX sagda, OY asagida).
//   OX=100 -> sol ustteki minimap'in altinda kalmaz. Alt butonlar ekran disina tasmaz.
#define GAL_SC        0.80
#define GAL_OX        100.0
#define GAL_OY        18.0
#define GAL_X(%0)     (GAL_OX + (%0) * GAL_SC)
#define GAL_Y(%0)     (GAL_OY + (%0) * GAL_SC)
#define GAL_S(%0)     ((%0) * GAL_SC)

// 1 yaparsan bir tusa basinca sohbete "tiklanan td id" yazar (tiklama sorununu test icin)
#define GAL_DEBUG     0

#define BAR_X         486.0
#define BAR_W         130.0

#define COL_YEL       0xFFC800FF
#define COL_WHITE     0xFFFFFFFF
#define COL_GREEN     0x39D353FF
#define COL_GRAY      0xB4B4B4FF
#define COL_PANEL     0x0B0B0BCC
#define COL_BTN       0x1C1C1CD0
#define COL_CARD      0x161616D8

#define DLG_FILTER    7710
#define DLG_SEARCH    7711
#define DLG_BRAND     7712
#define DLG_MINP      7713
#define DLG_MAXP      7714
#define DLG_SPD       7715
#define DLG_BUY       7716
#define DLG_COMPARE   7717

// ------------------------------------------------------------
//  ARAC VERILERI
//  tag: 0 yok, 1 VIP, 2 indirim(%20), 3 yeni
// ------------------------------------------------------------
enum E_GVEH
{
    gModel,
    gName[16],
    gBrand[14],
    gCat,
    gPrice,
    gSpd,
    gAcc,
    gBrk,
    gHnd,
    gFuel[10],
    gGear[12],
    gDrive[4],
    gTag
}

new GVeh[][E_GVEH] =
{
    // ---- 0: SPOR ----
    {560, "Sultan",     "Karin",       0,  450000, 92, 85, 78, 88, "Benzin", "Manuel",      "AWD", 3},
    {562, "Elegy",      "Annis",       0,  500000, 90, 88, 75, 90, "Benzin", "Manuel",      "RWD", 0},
    {559, "Jester",     "Dinka",       0,  600000, 91, 87, 80, 89, "Benzin", "Manuel",      "AWD", 2},
    {429, "Banshee",    "Bravado",     0,  750000, 94, 90, 78, 82, "Benzin", "Manuel",      "RWD", 0},
    {565, "Flash",      "Maibatsu",    0,  420000, 86, 84, 74, 87, "Benzin", "Manuel",      "FWD", 0},
    {558, "Uranus",     "Vapid",       0,  430000, 85, 83, 73, 86, "Benzin", "Manuel",      "FWD", 0},
    {589, "Club",       "Maibatsu",    0,  300000, 80, 80, 70, 84, "Benzin", "Manuel",      "FWD", 0},
    // ---- 1: SUPER ----
    {411, "Infernus",   "Pegassi",     1, 1200000, 97, 95, 82, 85, "Benzin", "Sekvansiyel", "RWD", 0},
    {451, "Turismo",    "Grotti",      1, 1300000, 98, 94, 80, 84, "Benzin", "Sekvansiyel", "RWD", 3},
    {415, "Cheetah",    "Grotti",      1, 1100000, 95, 92, 79, 83, "Benzin", "Manuel",      "RWD", 0},
    {541, "Bullet",     "Vapid",       1, 1250000, 96, 96, 82, 86, "Benzin", "Sekvansiyel", "RWD", 0},
    {506, "Super GT",   "Dewbauchee",  1,  980000, 93, 90, 80, 85, "Benzin", "Manuel",      "RWD", 2},
    {480, "Comet",      "Pfister",     1,  850000, 91, 88, 78, 86, "Benzin", "Manuel",      "RWD", 0},
    {477, "ZR-350",     "Annis",       1,  900000, 94, 91, 81, 90, "Benzin", "Manuel",      "RWD", 0},
    // ---- 2: KASLI ----
    {402, "Buffalo",    "Bravado",     2,  400000, 88, 86, 72, 74, "Benzin", "Manuel",      "RWD", 0},
    {603, "Phoenix",    "Imponte",     2,  380000, 86, 84, 70, 72, "Benzin", "Manuel",      "RWD", 0},
    {475, "Sabre",      "Declasse",    2,  350000, 84, 82, 70, 70, "Benzin", "Otomatik",    "RWD", 0},
    {545, "Hustler",    "Vapid",       2,  300000, 80, 78, 68, 70, "Benzin", "Manuel",      "RWD", 0},
    {549, "Tampa",      "Declasse",    2,  280000, 78, 76, 66, 68, "Benzin", "Manuel",      "RWD", 0},
    {602, "Alpha",      "Albany",      2,  420000, 87, 85, 71, 73, "Benzin", "Manuel",      "RWD", 0},
    // ---- 3: SEDAN ----
    {426, "Premier",    "Declasse",    3,  120000, 70, 68, 65, 68, "Benzin", "Otomatik",    "RWD", 0},
    {421, "Washington", "Albany",      3,  150000, 68, 66, 66, 66, "Benzin", "Otomatik",    "RWD", 0},
    {445, "Admiral",    "Albany",      3,  160000, 70, 68, 66, 67, "Benzin", "Otomatik",    "RWD", 0},
    {405, "Sentinel",   "Ubermacht",   3,  220000, 74, 72, 68, 72, "Benzin", "Otomatik",    "RWD", 2},
    {507, "Elegant",    "Enus",        3,  200000, 72, 70, 67, 70, "Benzin", "Otomatik",    "RWD", 0},
    {546, "Intruder",   "Vulcar",      3,  140000, 66, 64, 64, 66, "Benzin", "Otomatik",    "FWD", 0},
    {551, "Merit",      "Vapid",       3,  130000, 67, 65, 64, 66, "Benzin", "Otomatik",    "RWD", 0},
    {547, "Primo",      "Albany",      3,  110000, 64, 62, 62, 64, "Benzin", "Otomatik",    "FWD", 0},
    // ---- 4: SUV ----
    {400, "Landstalker","Canis",       4,  280000, 70, 66, 68, 62, "Dizel",  "Otomatik",    "AWD", 0},
    {579, "Huntley",    "Enus",        4,  350000, 74, 70, 70, 64, "Benzin", "Otomatik",    "AWD", 0},
    {489, "Rancher",    "Declasse",    4,  240000, 68, 64, 66, 60, "Dizel",  "Manuel",      "AWD", 0},
    {500, "Mesa",       "Canis",       4,  220000, 66, 62, 64, 60, "Dizel",  "Manuel",      "AWD", 0},
    {470, "Patriot",    "Mammoth",     4,  450000, 72, 66, 72, 62, "Dizel",  "Otomatik",    "AWD", 3},
    {554, "Yosemite",   "Declasse",    4,  260000, 66, 62, 64, 60, "Dizel",  "Manuel",      "RWD", 0},
    {422, "Bobcat",     "Vapid",       4,  180000, 62, 60, 62, 58, "Benzin", "Manuel",      "RWD", 0},
    // ---- 5: OFF-ROAD ----
    {495, "Sandking",   "Vapid",       5,  400000, 76, 72, 68, 66, "Dizel",  "Manuel",      "AWD", 0},
    {424, "BF Injection","Bandito",    5,  200000, 70, 74, 60, 64, "Benzin", "Manuel",      "RWD", 0},
    {573, "Dune",       "Brute",       5,  300000, 60, 62, 62, 56, "Dizel",  "Manuel",      "RWD", 0},
    {505, "Rancher L.", "Declasse",    5,  280000, 70, 66, 66, 62, "Dizel",  "Manuel",      "AWD", 2},
    {471, "Quad",       "Nagasaki",    5,  120000, 62, 70, 52, 66, "Benzin", "Manuel",      "RWD", 0},
    {444, "Monster",    "Vapid",       5,  800000, 58, 60, 56, 40, "Dizel",  "Manuel",      "AWD", 0},
    // ---- 6: MOTOSIKLET ----
    {522, "NRG-500",    "Pegassi",     6,  650000, 95, 96, 70, 90, "Benzin", "Manuel",      "RWD", 0},
    {521, "FCR-900",    "Pegassi",     6,  300000, 86, 88, 66, 86, "Benzin", "Manuel",      "RWD", 0},
    {461, "PCJ-600",    "Shitzu",      6,  280000, 84, 86, 64, 85, "Benzin", "Manuel",      "RWD", 0},
    {468, "Sanchez",    "Maibatsu",    6,  140000, 74, 78, 60, 80, "Benzin", "Manuel",      "RWD", 0},
    {463, "Freeway",    "Western",     6,  180000, 72, 74, 62, 76, "Benzin", "Manuel",      "RWD", 0},
    {581, "BF-400",     "Nagasaki",    6,  220000, 78, 82, 62, 82, "Benzin", "Manuel",      "RWD", 0},
    // ---- 7: KLASIK ----
    {439, "Stallion",   "Declasse",    7,  250000, 76, 74, 66, 66, "Benzin", "Manuel",      "RWD", 0},
    {533, "Feltzer",    "Benefactor",  7,  300000, 74, 72, 66, 70, "Benzin", "Otomatik",    "RWD", 0},
    {410, "Manana",     "Albany",      7,  120000, 62, 60, 60, 62, "Benzin", "Manuel",      "FWD", 0},
    {466, "Glendale",   "Albany",      7,  140000, 64, 62, 62, 64, "Benzin", "Otomatik",    "RWD", 0},
    {527, "Cadrona",    "Albany",      7,  100000, 60, 58, 58, 60, "Benzin", "Manuel",      "FWD", 0},
    {419, "Esperanto",  "Albany",      7,  160000, 66, 64, 62, 64, "Benzin", "Otomatik",    "RWD", 0},
    // ---- 8: LOWRIDER ----
    {536, "Blade",      "Declasse",    8,  220000, 72, 70, 64, 60, "Benzin", "Otomatik",    "RWD", 0},
    {535, "Slamvan",    "Vapid",       8,  260000, 70, 66, 66, 58, "Benzin", "Otomatik",    "RWD", 0},
    {412, "Voodoo",     "Declasse",    8,  200000, 70, 68, 62, 60, "Benzin", "Otomatik",    "RWD", 0},
    {534, "Remington",  "Declasse",    8,  230000, 74, 72, 64, 60, "Benzin", "Otomatik",    "RWD", 0},
    {567, "Savanna",    "Albany",      8,  240000, 72, 70, 64, 60, "Benzin", "Otomatik",    "RWD", 0},
    {576, "Tornado",    "Declasse",    8,  210000, 68, 66, 62, 58, "Benzin", "Otomatik",    "RWD", 0},
    {575, "Broadway",   "Declasse",    8,  215000, 68, 66, 62, 58, "Benzin", "Otomatik",    "RWD", 0},
    // ---- 9: ACIL ----
    {596, "Polis (LS)", "Vapid",       9,  150000, 80, 80, 74, 76, "Benzin", "Otomatik",    "RWD", 0},
    {598, "Polis (SF)", "Vapid",       9,  150000, 80, 80, 74, 76, "Benzin", "Otomatik",    "RWD", 0},
    {416, "Ambulans",   "Brute",       9,  200000, 66, 62, 66, 58, "Dizel",  "Otomatik",    "RWD", 0},
    {407, "Itfaiye",    "Brute",       9,  300000, 58, 52, 58, 46, "Dizel",  "Otomatik",    "RWD", 0},
    {427, "Enforcer",   "Vapid",       9,  400000, 70, 66, 70, 58, "Dizel",  "Otomatik",    "RWD", 0},
    {490, "FBI Rancher","Declasse",    9,  350000, 76, 74, 70, 66, "Benzin", "Otomatik",    "AWD", 0},
    // ---- 10: VIP ----
    {409, "Stretch",    "Albany",     10, 1500000, 74, 66, 68, 56, "Benzin", "Otomatik",    "RWD", 1},
    {494, "Hotring",    "Declasse",   10, 1800000, 99, 98, 85, 92, "Benzin", "Sekvansiyel", "RWD", 1},
    {502, "Hotring A",  "Declasse",   10, 1900000, 99, 98, 85, 93, "Benzin", "Sekvansiyel", "RWD", 1},
    {503, "Hotring B",  "Declasse",   10, 1900000, 99, 98, 85, 93, "Benzin", "Sekvansiyel", "RWD", 1},
    {587, "Euros",      "Dinka",      10, 1000000, 90, 86, 78, 88, "Benzin", "Manuel",      "RWD", 1},
    // ---- 11: TURK ARACLARI (model = GTA SA modeli, isim Turk) ----
    {587, "Togg T10X",  "Togg",       11,  600000, 88, 90, 76, 82, "Elektrik","Otomatik",   "AWD", 3},
    {529, "Sahin 131",  "Tofas",      11,   35000, 62, 58, 56, 58, "Benzin", "Manuel",      "RWD", 0},
    {436, "Anadol A1",  "Otosan",     11,   28000, 58, 54, 52, 54, "Benzin", "Manuel",      "RWD", 0},
    {479, "Toros R12",  "Renault",    11,   40000, 62, 58, 58, 60, "Benzin", "Manuel",      "FWD", 0},
    {589, "Clio",       "Renault",    11,  120000, 70, 68, 64, 70, "Benzin", "Manuel",      "FWD", 0},
    {560, "Megane RS",  "Renault",    11,  450000, 90, 86, 78, 88, "Benzin", "Manuel",      "FWD", 2},
    {405, "Linea",      "Fiat",       11,  200000, 70, 66, 66, 68, "Dizel",  "Manuel",      "FWD", 0},
    {426, "Egea",       "Fiat",       11,  230000, 72, 68, 68, 70, "Dizel",  "Manuel",      "FWD", 3},
    {492, "Doblo",      "Fiat",       11,  150000, 62, 58, 62, 56, "Dizel",  "Manuel",      "FWD", 0},
    {551, "Passat",     "Volkswagen", 11,  350000, 74, 72, 70, 72, "Dizel",  "Otomatik",    "FWD", 0},
    {562, "Civic",      "Honda",      11,  400000, 84, 82, 72, 86, "Benzin", "Manuel",      "FWD", 0},
    {586, "CG 125",     "Honda",      11,   25000, 62, 64, 52, 74, "Benzin", "Manuel",      "RWD", 3},
    {462, "Mondial 50", "Mondial",    11,   12000, 48, 52, 48, 70, "Benzin", "Otomatik",    "RWD", 0},
    {463, "XR 150",     "Honda",      11,   45000, 66, 68, 56, 74, "Benzin", "Manuel",      "RWD", 0},
    {521, "R25",        "Yamaha",     11,  160000, 82, 84, 66, 84, "Benzin", "Manuel",      "RWD", 0},
    {431, "Karsan Otobus","Karsan",   11,  500000, 52, 44, 52, 40, "Dizel",  "Otomatik",    "RWD", 0},
    {578, "BMC Kamyon", "BMC",        11,  420000, 54, 46, 54, 38, "Dizel",  "Manuel",      "RWD", 0}
};

new const CatName[GAL_CATS][] =
{
    "Spor Arabalar", "Super Arabalar", "Kasli Arabalar", "Sedanlar",
    "SUV'lar", "Off-Road", "Motosikletler", "Klasik Arabalar",
    "Lowrider", "Acil Araclar", "VIP Araclar", "Turk Araclari", "Favori Araclar"
};

new const SwatchRGBA[GAL_COLS]   = {0x111111FF, 0xFFFFFFFF, 0xC81E1EFF, 0x1E50C8FF, 0x1EA03CFF, 0xF0C814FF};
new const SwatchVehCol[GAL_COLS] = {0, 1, 3, 79, 86, 6};

new const BarLbl[4][] = {"Maksimum Hiz", "Hizlanma", "Fren", "Yol Tutusu"};
new const CamLbl[6][] = {"Yakin", "Uzak", "360", "On", "Arka", "Yan"};
new const BtnLbl[6][] = {"Geri Don (ESC)", "Favorilere Ekle", "Filtre / Ara", "Test Surusu", "SATIN AL", "Karsilastir"};

new GAL_COUNT = 0;

// ------------------------------------------------------------
//  OYUNCU DURUMU
// ------------------------------------------------------------
new bool:G_Open[GAL_P];
new bool:G_InDialog[GAL_P];
new bool:G_Testing[GAL_P];
new bool:G_Spin[GAL_P];
new G_Cat[GAL_P];
new G_Sel[GAL_P];
new G_Page[GAL_P];
new G_Color[GAL_P];
new G_Count[GAL_P];
new G_List[GAL_P][MAX_GAL_VEH];
new bool:G_Fav[GAL_P][MAX_GAL_VEH];
new Float:G_RotZ[GAL_P];
new Float:G_Zoom[GAL_P];
new G_Timer[GAL_P];
new G_FMinP[GAL_P];
new G_FMaxP[GAL_P];
new G_FMinSpd[GAL_P];
new G_FBrand[GAL_P][24];
new G_FSearch[GAL_P][24];
new G_Compare[GAL_P];
new G_BarCur[GAL_P][4];
new G_BarTar[GAL_P][4];
new Float:G_Pos[GAL_P][4];
new G_PosInt[GAL_P];
new G_PosVW[GAL_P];
new G_TestVeh[GAL_P];
new G_TestSec[GAL_P];
new G_TestTimer[GAL_P];
new G_LastBought[GAL_P];

// Textdraw tutaclari
new PlayerText:G_All[GAL_P][MAX_GAL_TD];
new G_AllCnt[GAL_P];
new PlayerText:G_TDTest[GAL_P];

new PlayerText:TD_Name[GAL_P];
new PlayerText:TD_Brand[GAL_P];
new PlayerText:TD_PriceTxt[GAL_P];
new PlayerText:TD_Tag[GAL_P];
new PlayerText:TD_Model[GAL_P];
new PlayerText:TD_IBrand[GAL_P];
new PlayerText:TD_IModel[GAL_P];
new PlayerText:TD_IPrice[GAL_P];
new PlayerText:TD_IFuel[GAL_P];
new PlayerText:TD_IGear[GAL_P];
new PlayerText:TD_IDrive[GAL_P];
new PlayerText:TD_BarPct[GAL_P][4];
new PlayerText:TD_BarFill[GAL_P][4];
new PlayerText:TD_CatBtn[GAL_P][GAL_CATS];
new PlayerText:TD_CatTxt[GAL_P][GAL_CATS];
new PlayerText:TD_Cam[GAL_P][6];
new PlayerText:TD_CamTxt[GAL_P][6];
new PlayerText:TD_SwFrame[GAL_P][GAL_COLS];
new PlayerText:TD_Sw[GAL_P][GAL_COLS];
new PlayerText:TD_CardBg[GAL_P][GAL_CARDS];
new PlayerText:TD_CardGlow[GAL_P][GAL_CARDS];
new PlayerText:TD_CardMdl[GAL_P][GAL_CARDS];
new PlayerText:TD_CardName[GAL_P][GAL_CARDS];
new PlayerText:TD_CardPrice[GAL_P][GAL_CARDS];
new PlayerText:TD_CardFav[GAL_P][GAL_CARDS];
new PlayerText:TD_ArrL[GAL_P];
new PlayerText:TD_ArrR[GAL_P];
new PlayerText:TD_ArrLT[GAL_P];
new PlayerText:TD_ArrRT[GAL_P];
new PlayerText:TD_Btn[GAL_P][6];
new PlayerText:TD_BtnTxt[GAL_P][6];

// ------------------------------------------------------------
//  YARDIMCI FONKSIYONLAR
// ------------------------------------------------------------
stock FmtMoney(amount, dest[], len = 24)
{
    new s[16], o[24], j = 0, l;
    format(s, sizeof s, "%d", amount);
    l = strlen(s);
    for(new k = 0; k < l; k++)
    {
        if(k > 0 && ((l - k) % 3) == 0)
        {
            o[j] = '.';
            j++;
        }
        o[j] = s[k];
        j++;
    }
    o[j] = 0;
    format(dest, len, "$%s", o);
    return 1;
}

stock Galeri_Fiyat(v)
{
    if(GVeh[v][gTag] == 2) return (GVeh[v][gPrice] * 80) / 100;
    return GVeh[v][gPrice];
}

stock Galeri_ListeYap(playerid)
{
    new n = 0;
    for(new i = 0; i < GAL_COUNT; i++)
    {
        if(G_Cat[playerid] == GAL_FAV)
        {
            if(!G_Fav[playerid][i]) continue;
        }
        else if(GVeh[i][gCat] != G_Cat[playerid]) continue;

        new fp = Galeri_Fiyat(i);
        if(G_FMinP[playerid] > 0 && fp < G_FMinP[playerid]) continue;
        if(G_FMaxP[playerid] > 0 && fp > G_FMaxP[playerid]) continue;
        if(G_FMinSpd[playerid] > 0 && GVeh[i][gSpd] < G_FMinSpd[playerid]) continue;
        if(G_FBrand[playerid][0] != 0 && strfind(GVeh[i][gBrand], G_FBrand[playerid], true) == -1) continue;
        if(G_FSearch[playerid][0] != 0)
        {
            if(strfind(GVeh[i][gName], G_FSearch[playerid], true) == -1 && strfind(GVeh[i][gBrand], G_FSearch[playerid], true) == -1) continue;
        }
        G_List[playerid][n] = i;
        n++;
    }
    G_Count[playerid] = n;
    return 1;
}

stock Galeri_Kaydet(playerid, PlayerText:t)
{
    if(G_AllCnt[playerid] < MAX_GAL_TD)
    {
        G_All[playerid][G_AllCnt[playerid]] = t;
        G_AllCnt[playerid]++;
    }
    return 1;
}

stock PlayerText:Galeri_BoxRaw(playerid, Float:x, Float:y, Float:w, Float:h, color, bool:sel = false)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, "_");
    PlayerTextDrawFont(playerid, t, 1);
    PlayerTextDrawLetterSize(playerid, t, 0.0, h / 9.0);
    PlayerTextDrawTextSize(playerid, t, x + w, 0.0);
    PlayerTextDrawUseBox(playerid, t, 1);
    PlayerTextDrawBoxColor(playerid, t, color);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 0);
    if(sel) PlayerTextDrawSetSelectable(playerid, t, true);
    Galeri_Kaydet(playerid, t);
    return t;
}

// olcekli kutu (arayuz kucultme burada uygulanir)
stock PlayerText:Galeri_Box(playerid, Float:x, Float:y, Float:w, Float:h, color, bool:sel = false)
{
    return Galeri_BoxRaw(playerid, GAL_X(x), GAL_Y(y), GAL_S(w), GAL_S(h), color, sel);
}

// Tiklanabilir kutu: SPRITE olarak cizilir (mobil launcher'da kutu-textdraw tiklamasi
// guvenilmez, sprite ise tam dikdortgen olarak tiklanir). Rengi PlayerTextDrawColor ile degisir.
stock PlayerText:Galeri_Spr(playerid, Float:x, Float:y, Float:w, Float:h, color, bool:sel = false)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, GAL_X(x), GAL_Y(y), "LD_SPAC:white");
    PlayerTextDrawFont(playerid, t, 4);
    PlayerTextDrawTextSize(playerid, t, GAL_S(w), GAL_S(h));
    PlayerTextDrawColor(playerid, t, color);
    PlayerTextDrawBackgroundColor(playerid, t, 0x00000000);
    if(sel) PlayerTextDrawSetSelectable(playerid, t, true);
    Galeri_Kaydet(playerid, t);
    return t;
}

// selw > 0 ise yazi da tiklanabilir olur (selw = tiklanabilir genislik).
// Boylece yazinin ustune basinca tus "yutulmaz", ayni tusa basilmis sayilir.
stock PlayerText:Galeri_Txt(playerid, Float:x, Float:y, const text[], Float:lx, Float:ly, color, font, align, Float:selw = 0.0)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, GAL_X(x), GAL_Y(y), text);
    PlayerTextDrawLetterSize(playerid, t, GAL_S(lx), GAL_S(ly));
    PlayerTextDrawColor(playerid, t, color);
    PlayerTextDrawFont(playerid, t, font);
    PlayerTextDrawAlignment(playerid, t, align);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 1);
    PlayerTextDrawBackgroundColor(playerid, t, 0x000000FF);
    PlayerTextDrawSetProportional(playerid, t, 1);
    if(selw > 0.0)
    {
        if(align == 2) PlayerTextDrawTextSize(playerid, t, GAL_S(selw), 0.0);
        else PlayerTextDrawTextSize(playerid, t, GAL_X(x) + GAL_S(selw), 0.0);
        PlayerTextDrawSetSelectable(playerid, t, true);
    }
    Galeri_Kaydet(playerid, t);
    return t;
}

stock PlayerText:Galeri_Model(playerid, Float:x, Float:y, Float:w, Float:h, model, Float:rx, Float:rz, Float:zoom, vcol, bool:sel = false)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, GAL_X(x), GAL_Y(y), "_");
    PlayerTextDrawFont(playerid, t, 5);
    PlayerTextDrawTextSize(playerid, t, GAL_S(w), GAL_S(h));
    PlayerTextDrawBackgroundColor(playerid, t, 0x00000000);
    PlayerTextDrawSetPreviewModel(playerid, t, model);
    PlayerTextDrawSetPreviewRot(playerid, t, rx, 0.0, rz, zoom);
    PlayerTextDrawSetPreviewVehCol(playerid, t, vcol, vcol);
    if(sel) PlayerTextDrawSetSelectable(playerid, t, true);
    Galeri_Kaydet(playerid, t);
    return t;
}

stock Galeri_Sifirla(playerid)
{
    G_Open[playerid] = false;
    G_InDialog[playerid] = false;
    G_Testing[playerid] = false;
    G_Spin[playerid] = true;
    G_Cat[playerid] = GAL_TURK;
    G_Sel[playerid] = 0;
    G_Page[playerid] = 0;
    G_Color[playerid] = 0;
    G_Count[playerid] = 0;
    G_RotZ[playerid] = CAM_ON;
    G_Zoom[playerid] = 1.0;
    G_Timer[playerid] = 0;
    G_FMinP[playerid] = 0;
    G_FMaxP[playerid] = 0;
    G_FMinSpd[playerid] = 0;
    G_FBrand[playerid][0] = 0;
    G_FSearch[playerid][0] = 0;
    G_Compare[playerid] = -1;
    G_AllCnt[playerid] = 0;
    G_TestVeh[playerid] = INVALID_VEHICLE_ID;
    G_TestSec[playerid] = 0;
    G_TestTimer[playerid] = 0;
    G_LastBought[playerid] = INVALID_VEHICLE_ID;
    for(new b = 0; b < 4; b++)
    {
        G_BarCur[playerid][b] = 0;
        G_BarTar[playerid][b] = 0;
    }
    for(new i = 0; i < MAX_GAL_VEH; i++) G_Fav[playerid][i] = false;
    return 1;
}

stock Galeri_UIYokEt(playerid)
{
    for(new i = 0; i < G_AllCnt[playerid]; i++) PlayerTextDrawDestroy(playerid, G_All[playerid][i]);
    G_AllCnt[playerid] = 0;
    return 1;
}

stock Galeri_Dialog(playerid, id, style, const caption[], const info[], const b1[], const b2[])
{
    G_InDialog[playerid] = true;
    CancelSelectTextDraw(playerid);
    ShowPlayerDialog(playerid, id, style, caption, info, b1, b2);
    return 1;
}

// ------------------------------------------------------------
//  ONIZLEME / YENILEME
// ------------------------------------------------------------
stock Galeri_Onizleme(playerid)
{
    PlayerTextDrawSetPreviewRot(playerid, TD_Model[playerid], -14.0, 0.0, G_RotZ[playerid], G_Zoom[playerid]);
    PlayerTextDrawShow(playerid, TD_Model[playerid]);
    return 1;
}

stock Galeri_Yenile(playerid)
{
    new cnt = G_Count[playerid];
    new str[96], str2[24];

    if(G_Sel[playerid] >= cnt) G_Sel[playerid] = cnt - 1;
    if(G_Sel[playerid] < 0) G_Sel[playerid] = 0;
    if(G_Sel[playerid] < G_Page[playerid]) G_Page[playerid] = G_Sel[playerid];
    if(G_Sel[playerid] >= G_Page[playerid] + GAL_CARDS) G_Page[playerid] = G_Sel[playerid] - GAL_CARDS + 1;
    if(G_Page[playerid] < 0) G_Page[playerid] = 0;

    // kategori butonlari
    for(new c = 0; c < GAL_CATS; c++)
    {
        if(c == G_Cat[playerid])
        {
            PlayerTextDrawColor(playerid, TD_CatBtn[playerid][c], COL_YEL);
            PlayerTextDrawColor(playerid, TD_CatTxt[playerid][c], 0x000000FF);
        }
        else
        {
            PlayerTextDrawColor(playerid, TD_CatBtn[playerid][c], COL_BTN);
            PlayerTextDrawColor(playerid, TD_CatTxt[playerid][c], COL_WHITE);
        }
        PlayerTextDrawShow(playerid, TD_CatBtn[playerid][c]);
        PlayerTextDrawShow(playerid, TD_CatTxt[playerid][c]);
    }

    // renk cerceveleri
    for(new s = 0; s < GAL_COLS; s++)
    {
        if(s == G_Color[playerid]) PlayerTextDrawBoxColor(playerid, TD_SwFrame[playerid][s], COL_YEL);
        else PlayerTextDrawBoxColor(playerid, TD_SwFrame[playerid][s], 0x00000000);
        PlayerTextDrawShow(playerid, TD_SwFrame[playerid][s]);
    }

    // arac kartlari
    for(new c = 0; c < GAL_CARDS; c++)
    {
        new idx = G_Page[playerid] + c;
        if(idx < cnt)
        {
            new cv = G_List[playerid][idx];
            PlayerTextDrawSetPreviewModel(playerid, TD_CardMdl[playerid][c], GVeh[cv][gModel]);
            PlayerTextDrawSetPreviewVehCol(playerid, TD_CardMdl[playerid][c], SwatchVehCol[cv % GAL_COLS], SwatchVehCol[cv % GAL_COLS]);
            PlayerTextDrawSetString(playerid, TD_CardName[playerid][c], GVeh[cv][gName]);
            FmtMoney(Galeri_Fiyat(cv), str2, sizeof str2);
            PlayerTextDrawSetString(playerid, TD_CardPrice[playerid][c], str2);
            if(G_Fav[playerid][cv]) PlayerTextDrawSetString(playerid, TD_CardFav[playerid][c], "FAV");
            else PlayerTextDrawSetString(playerid, TD_CardFav[playerid][c], " ");

            if(idx == G_Sel[playerid])
            {
                PlayerTextDrawColor(playerid, TD_CardBg[playerid][c], 0x3A2F00E0);
                PlayerTextDrawColor(playerid, TD_CardName[playerid][c], COL_YEL);
                PlayerTextDrawShow(playerid, TD_CardGlow[playerid][c]);
            }
            else
            {
                PlayerTextDrawColor(playerid, TD_CardBg[playerid][c], COL_CARD);
                PlayerTextDrawColor(playerid, TD_CardName[playerid][c], COL_WHITE);
                PlayerTextDrawHide(playerid, TD_CardGlow[playerid][c]);
            }
            PlayerTextDrawShow(playerid, TD_CardBg[playerid][c]);
            PlayerTextDrawShow(playerid, TD_CardMdl[playerid][c]);
            PlayerTextDrawShow(playerid, TD_CardName[playerid][c]);
            PlayerTextDrawShow(playerid, TD_CardPrice[playerid][c]);
            PlayerTextDrawShow(playerid, TD_CardFav[playerid][c]);
        }
        else
        {
            PlayerTextDrawHide(playerid, TD_CardBg[playerid][c]);
            PlayerTextDrawHide(playerid, TD_CardGlow[playerid][c]);
            PlayerTextDrawHide(playerid, TD_CardMdl[playerid][c]);
            PlayerTextDrawHide(playerid, TD_CardName[playerid][c]);
            PlayerTextDrawHide(playerid, TD_CardPrice[playerid][c]);
            PlayerTextDrawHide(playerid, TD_CardFav[playerid][c]);
        }
    }

    // secili arac detaylari
    if(cnt > 0)
    {
        new sv = G_List[playerid][G_Sel[playerid]];
        new col = SwatchVehCol[G_Color[playerid]];

        PlayerTextDrawSetString(playerid, TD_Name[playerid], GVeh[sv][gName]);
        format(str, sizeof str, "%s / %s", GVeh[sv][gBrand], GVeh[sv][gName]);
        PlayerTextDrawSetString(playerid, TD_Brand[playerid], str);
        FmtMoney(Galeri_Fiyat(sv), str2, sizeof str2);
        PlayerTextDrawSetString(playerid, TD_PriceTxt[playerid], str2);
        PlayerTextDrawSetString(playerid, TD_IBrand[playerid], GVeh[sv][gBrand]);
        PlayerTextDrawSetString(playerid, TD_IModel[playerid], GVeh[sv][gName]);
        PlayerTextDrawSetString(playerid, TD_IPrice[playerid], str2);
        PlayerTextDrawSetString(playerid, TD_IFuel[playerid], GVeh[sv][gFuel]);
        PlayerTextDrawSetString(playerid, TD_IGear[playerid], GVeh[sv][gGear]);
        PlayerTextDrawSetString(playerid, TD_IDrive[playerid], GVeh[sv][gDrive]);

        switch(GVeh[sv][gTag])
        {
            case 1:
            {
                PlayerTextDrawSetString(playerid, TD_Tag[playerid], "PREMIUM VIP ARAC");
                PlayerTextDrawColor(playerid, TD_Tag[playerid], 0xFFD700FF);
            }
            case 2:
            {
                FmtMoney(GVeh[sv][gPrice], str2, sizeof str2);
                format(str, sizeof str, "-%%20 INDIRIM!  Eski fiyat: %s", str2);
                PlayerTextDrawSetString(playerid, TD_Tag[playerid], str);
                PlayerTextDrawColor(playerid, TD_Tag[playerid], 0xFF7A1AFF);
            }
            case 3:
            {
                PlayerTextDrawSetString(playerid, TD_Tag[playerid], "YENI ARAC");
                PlayerTextDrawColor(playerid, TD_Tag[playerid], COL_GREEN);
            }
            default:
            {
                PlayerTextDrawSetString(playerid, TD_Tag[playerid], " ");
            }
        }
        PlayerTextDrawShow(playerid, TD_Tag[playerid]);

        G_BarTar[playerid][0] = GVeh[sv][gSpd];
        G_BarTar[playerid][1] = GVeh[sv][gAcc];
        G_BarTar[playerid][2] = GVeh[sv][gBrk];
        G_BarTar[playerid][3] = GVeh[sv][gHnd];

        PlayerTextDrawSetPreviewModel(playerid, TD_Model[playerid], GVeh[sv][gModel]);
        PlayerTextDrawSetPreviewVehCol(playerid, TD_Model[playerid], col, col);
        Galeri_Onizleme(playerid);

        if(G_Fav[playerid][sv]) PlayerTextDrawSetString(playerid, TD_BtnTxt[playerid][1], "Favoriden Cikar");
        else PlayerTextDrawSetString(playerid, TD_BtnTxt[playerid][1], "Favorilere Ekle");
    }
    else
    {
        PlayerTextDrawSetString(playerid, TD_Name[playerid], "ARAC YOK");
        PlayerTextDrawSetString(playerid, TD_Brand[playerid], "Filtreye uygun arac bulunamadi");
        PlayerTextDrawSetString(playerid, TD_PriceTxt[playerid], "$0");
        PlayerTextDrawSetString(playerid, TD_IBrand[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_IModel[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_IPrice[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_IFuel[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_IGear[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_IDrive[playerid], "-");
        PlayerTextDrawSetString(playerid, TD_Tag[playerid], " ");
        PlayerTextDrawHide(playerid, TD_Model[playerid]);
        for(new b = 0; b < 4; b++) G_BarTar[playerid][b] = 0;
        PlayerTextDrawSetString(playerid, TD_BtnTxt[playerid][1], "Favorilere Ekle");
    }
    return 1;
}

stock Galeri_Yeniden(playerid)
{
    G_Sel[playerid] = 0;
    G_Page[playerid] = 0;
    Galeri_ListeYap(playerid);
    Galeri_Yenile(playerid);
    return 1;
}

// ------------------------------------------------------------
//  ARAYUZ KURULUMU
// ------------------------------------------------------------
stock Galeri_UIKur(playerid)
{
    new Float:x, Float:y;
    G_AllCnt[playerid] = 0;

    // --- arka plan ---
    Galeri_BoxRaw(playerid, 0.0, 0.0, 640.0, 449.0, 0x00000070);
    Galeri_BoxRaw(playerid, 0.0, 0.0, 640.0, 40.0, 0x000000A0);

    // --- logo ---
    Galeri_Txt(playerid, 14.0, 4.0, "DUKTUR RP", 0.55, 2.0, COL_WHITE, 3, 1);
    Galeri_Txt(playerid, 16.0, 34.0, "ROLEPLAY", 0.30, 1.2, COL_YEL, 3, 1);
    Galeri_Txt(playerid, 626.0, 8.0, "SAN ANDREAS", 0.30, 1.2, COL_YEL, 3, 3);
    Galeri_Txt(playerid, 626.0, 24.0, "ARAC GALERISI", 0.20, 0.95, COL_GRAY, 2, 3);

    // --- orta ust: isim / marka / fiyat ---
    TD_Name[playerid] = Galeri_Txt(playerid, 320.0, 2.0, "SULTAN", 0.65, 2.4, COL_WHITE, 3, 2);
    TD_Brand[playerid] = Galeri_Txt(playerid, 320.0, 33.0, "Karin / Sultan", 0.22, 1.0, COL_GRAY, 2, 2);
    Galeri_Box(playerid, 268.0, 46.0, 104.0, 15.0, COL_YEL);
    TD_PriceTxt[playerid] = Galeri_Txt(playerid, 320.0, 47.0, "$0", 0.28, 1.1, 0x000000FF, 2, 2);
    PlayerTextDrawSetOutline(playerid, TD_PriceTxt[playerid], 0);
    TD_Tag[playerid] = Galeri_Txt(playerid, 320.0, 64.0, " ", 0.22, 1.0, COL_WHITE, 2, 2);

    // --- sol panel ---
    Galeri_Box(playerid, 12.0, 70.0, 150.0, 285.0, COL_PANEL);
    Galeri_Txt(playerid, 22.0, 75.0, "Arac Galerisi", 0.30, 1.3, COL_WHITE, 2, 1);
    Galeri_Txt(playerid, 22.0, 90.0, "Hayalindeki araci sec!", 0.17, 0.85, COL_GRAY, 2, 1);
    Galeri_Box(playerid, 16.0, 103.0, 142.0, 2.0, COL_YEL);
    for(new i = 0; i < GAL_CATS; i++)
    {
        y = 108.0 + float(i) * 17.5;
        TD_CatBtn[playerid][i] = Galeri_Spr(playerid, 16.0, y, 142.0, 16.0, COL_BTN, true);
        TD_CatTxt[playerid][i] = Galeri_Txt(playerid, 24.0, y + 2.5, CatName[i], 0.22, 1.0, COL_WHITE, 2, 1, 130.0);
    }

    // --- orta: 3D onizleme ---
    TD_Model[playerid] = Galeri_Model(playerid, 170.0, 84.0, 300.0, 230.0, 560, -14.0, CAM_ON, 1.0, 3);

    // --- kamera butonlari ---
    for(new i = 0; i < 6; i++)
    {
        x = 170.0 + float(i) * 50.0;
        TD_Cam[playerid][i] = Galeri_Spr(playerid, x, 322.0, 46.0, 16.0, COL_BTN, true);
        TD_CamTxt[playerid][i] = Galeri_Txt(playerid, x + 23.0, 325.0, CamLbl[i], 0.20, 0.95, COL_WHITE, 2, 2, 46.0);
    }

    // --- renk secimi ---
    Galeri_Txt(playerid, 226.0, 345.0, "Renk:", 0.20, 0.95, COL_GRAY, 2, 1);
    for(new i = 0; i < GAL_COLS; i++)
    {
        x = 262.0 + float(i) * 24.0;
        TD_SwFrame[playerid][i] = Galeri_Box(playerid, x - 2.0, 340.0, 20.0, 18.0, 0x00000000);
        TD_Sw[playerid][i] = Galeri_Spr(playerid, x, 342.0, 16.0, 14.0, SwatchRGBA[i], true);
    }

    // --- sag panel: bilgiler ---
    Galeri_Box(playerid, 478.0, 70.0, 148.0, 238.0, COL_PANEL);
    Galeri_Txt(playerid, 486.0, 75.0, "Arac Bilgileri", 0.28, 1.2, COL_WHITE, 2, 1);
    Galeri_Box(playerid, 482.0, 91.0, 140.0, 2.0, COL_YEL);

    Galeri_Txt(playerid, 486.0, 97.0, "Marka", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IBrand[playerid] = Galeri_Txt(playerid, 618.0, 97.0, " ", 0.20, 0.95, COL_WHITE, 2, 3);
    Galeri_Txt(playerid, 486.0, 110.0, "Model", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IModel[playerid] = Galeri_Txt(playerid, 618.0, 110.0, " ", 0.20, 0.95, COL_WHITE, 2, 3);
    Galeri_Txt(playerid, 486.0, 123.0, "Fiyat", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IPrice[playerid] = Galeri_Txt(playerid, 618.0, 123.0, " ", 0.22, 1.0, COL_GREEN, 2, 3);

    for(new b = 0; b < 4; b++)
    {
        y = 142.0 + float(b) * 27.0;
        Galeri_Txt(playerid, 486.0, y, BarLbl[b], 0.20, 0.95, COL_WHITE, 2, 1);
        TD_BarPct[playerid][b] = Galeri_Txt(playerid, 618.0, y, "0%", 0.20, 0.95, COL_WHITE, 2, 3);
        Galeri_Box(playerid, BAR_X, y + 13.0, BAR_W, 5.0, 0x333333FF);
        TD_BarFill[playerid][b] = Galeri_Box(playerid, BAR_X, y + 13.0, 1.0, 5.0, COL_YEL);
    }

    Galeri_Box(playerid, 482.0, 253.0, 140.0, 1.5, 0x555555FF);
    Galeri_Txt(playerid, 486.0, 259.0, "Yakit Turu", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IFuel[playerid] = Galeri_Txt(playerid, 618.0, 259.0, " ", 0.20, 0.95, COL_WHITE, 2, 3);
    Galeri_Txt(playerid, 486.0, 272.0, "Vites", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IGear[playerid] = Galeri_Txt(playerid, 618.0, 272.0, " ", 0.20, 0.95, COL_WHITE, 2, 3);
    Galeri_Txt(playerid, 486.0, 285.0, "Cekis Sistemi", 0.20, 0.95, COL_GRAY, 2, 1);
    TD_IDrive[playerid] = Galeri_Txt(playerid, 618.0, 285.0, " ", 0.20, 0.95, COL_WHITE, 2, 3);

    // --- alt: secilen arac kartlari ---
    Galeri_Txt(playerid, 34.0, 358.0, "SECILEN ARAC", 0.25, 1.1, COL_YEL, 3, 1);
    TD_ArrL[playerid] = Galeri_Spr(playerid, 4.0, 372.0, 24.0, 58.0, COL_BTN, true);
    TD_ArrLT[playerid] = Galeri_Txt(playerid, 16.0, 391.0, "<", 0.40, 1.6, COL_YEL, 2, 2, 24.0);
    TD_ArrR[playerid] = Galeri_Spr(playerid, 588.0, 372.0, 32.0, 58.0, COL_BTN, true);
    TD_ArrRT[playerid] = Galeri_Txt(playerid, 604.0, 391.0, ">", 0.40, 1.6, COL_YEL, 2, 2, 32.0);

    for(new i = 0; i < GAL_CARDS; i++)
    {
        x = 32.0 + float(i) * 92.0;
        TD_CardBg[playerid][i] = Galeri_Spr(playerid, x, 372.0, 88.0, 58.0, COL_CARD, true);
        TD_CardGlow[playerid][i] = Galeri_Box(playerid, x, 368.5, 88.0, 3.0, COL_YEL);
        TD_CardMdl[playerid][i] = Galeri_Model(playerid, x + 4.0, 373.0, 80.0, 36.0, 560, -14.0, CAM_ON, 1.0, 3, true);
        TD_CardName[playerid][i] = Galeri_Txt(playerid, x + 44.0, 409.0, "-", 0.20, 0.95, COL_WHITE, 2, 2, 88.0);
        TD_CardPrice[playerid][i] = Galeri_Txt(playerid, x + 44.0, 419.0, "-", 0.20, 0.95, COL_GREEN, 2, 2, 88.0);
        TD_CardFav[playerid][i] = Galeri_Txt(playerid, x + 84.0, 375.0, " ", 0.15, 0.75, 0xFF5C8AFF, 2, 3);
    }

    // --- alt butonlar ---
    for(new i = 0; i < 6; i++)
    {
        x = 10.0 + float(i) * 103.0;
        if(i == 4)
        {
            TD_Btn[playerid][i] = Galeri_Spr(playerid, x, 436.0, 98.0, 26.0, COL_YEL, true);
            TD_BtnTxt[playerid][i] = Galeri_Txt(playerid, x + 49.0, 443.0, BtnLbl[i], 0.27, 1.15, 0x000000FF, 2, 2, 98.0);
            PlayerTextDrawSetOutline(playerid, TD_BtnTxt[playerid][i], 0);
        }
        else
        {
            TD_Btn[playerid][i] = Galeri_Spr(playerid, x, 436.0, 98.0, 26.0, COL_BTN, true);
            TD_BtnTxt[playerid][i] = Galeri_Txt(playerid, x + 49.0, 443.0, BtnLbl[i], 0.24, 1.1, COL_WHITE, 2, 2, 98.0);
        }
    }

    // hepsini goster
    for(new i = 0; i < G_AllCnt[playerid]; i++) PlayerTextDrawShow(playerid, G_All[playerid][i]);
    return 1;
}

// ------------------------------------------------------------
//  AC / KAPAT
// ------------------------------------------------------------
stock Galeri_Ac(playerid, bool:yeni = true)
{
    if(G_Open[playerid]) return 0;

    if(yeni)
    {
        GetPlayerPos(playerid, G_Pos[playerid][0], G_Pos[playerid][1], G_Pos[playerid][2]);
        GetPlayerFacingAngle(playerid, G_Pos[playerid][3]);
        G_PosInt[playerid] = GetPlayerInterior(playerid);
        G_PosVW[playerid] = GetPlayerVirtualWorld(playerid);
        G_Cat[playerid] = GAL_TURK;
        G_Sel[playerid] = 0;
        G_Page[playerid] = 0;
        G_Color[playerid] = 0;
        G_FMinP[playerid] = 0;
        G_FMaxP[playerid] = 0;
        G_FMinSpd[playerid] = 0;
        G_FBrand[playerid][0] = 0;
        G_FSearch[playerid][0] = 0;
        G_Compare[playerid] = -1;
        G_Zoom[playerid] = 1.0;
        G_RotZ[playerid] = CAM_ON;
        G_Spin[playerid] = true;
    }

    Galeri_ListeYap(playerid);
    Galeri_UIKur(playerid);
    G_Open[playerid] = true;
    for(new b = 0; b < 4; b++) G_BarCur[playerid][b] = 0;
    Galeri_Yenile(playerid);

    TogglePlayerControllable(playerid, 0);
    SelectTextDraw(playerid, COL_YEL);
    G_Timer[playerid] = SetTimerEx("Galeri_Zamanlayici", 70, true, "i", playerid);
    return 1;
}

stock Galeri_Kapat(playerid, bool:kontrol = true)
{
    if(!G_Open[playerid]) return 0;
    G_Open[playerid] = false;
    KillTimer(G_Timer[playerid]);
    CancelSelectTextDraw(playerid);
    Galeri_UIYokEt(playerid);
    if(kontrol) TogglePlayerControllable(playerid, 1);
    return 1;
}

// ------------------------------------------------------------
//  TEST SURUSU
// ------------------------------------------------------------
stock Galeri_TestBitir(playerid, bool:galeriAc = true)
{
    if(!G_Testing[playerid]) return 0;
    G_Testing[playerid] = false;
    KillTimer(G_TestTimer[playerid]);
    PlayerTextDrawDestroy(playerid, G_TDTest[playerid]);

    if(galeriAc)
    {
        SetPlayerVirtualWorld(playerid, G_PosVW[playerid]);
        SetPlayerInterior(playerid, G_PosInt[playerid]);
        SetPlayerPos(playerid, G_Pos[playerid][0], G_Pos[playerid][1], G_Pos[playerid][2]);
        SetPlayerFacingAngle(playerid, G_Pos[playerid][3]);
    }
    if(G_TestVeh[playerid] != INVALID_VEHICLE_ID)
    {
        DestroyVehicle(G_TestVeh[playerid]);
        G_TestVeh[playerid] = INVALID_VEHICLE_ID;
    }
    if(galeriAc)
    {
        SendClientMessage(playerid, COL_YEL, "[Galeri] Test surusu bitti.");
        Galeri_Ac(playerid, false);
    }
    return 1;
}

stock Galeri_TestBaslat(playerid)
{
    if(G_Count[playerid] < 1) return 0;
    new sv = G_List[playerid][G_Sel[playerid]];
    new col = SwatchVehCol[G_Color[playerid]];

    Galeri_Kapat(playerid, true);
    G_Testing[playerid] = true;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    G_TestVeh[playerid] = CreateVehicle(GVeh[sv][gModel], TEST_X, TEST_Y, TEST_Z, TEST_A, col, col, -1);
    PutPlayerInVehicle(playerid, G_TestVeh[playerid], 0);

    G_TestSec[playerid] = GAL_TEST_SURE;
    G_TDTest[playerid] = CreatePlayerTextDraw(playerid, 320.0, 400.0, "Test Surusu: 02:00");
    PlayerTextDrawAlignment(playerid, G_TDTest[playerid], 2);
    PlayerTextDrawFont(playerid, G_TDTest[playerid], 3);
    PlayerTextDrawLetterSize(playerid, G_TDTest[playerid], 0.45, 1.8);
    PlayerTextDrawColor(playerid, G_TDTest[playerid], COL_YEL);
    PlayerTextDrawSetOutline(playerid, G_TDTest[playerid], 1);
    PlayerTextDrawSetProportional(playerid, G_TDTest[playerid], 1);
    PlayerTextDrawShow(playerid, G_TDTest[playerid]);

    G_TestTimer[playerid] = SetTimerEx("Galeri_TestTick", 1000, true, "i", playerid);
    SendClientMessage(playerid, COL_YEL, "[Galeri] Test surusu basladi! Erken bitirmek icin /testbitir yaz.");
    return 1;
}

// ------------------------------------------------------------
//  SATIN ALMA / FAVORI / KARSILASTIR
// ------------------------------------------------------------
stock Galeri_SatinAl(playerid)
{
    if(G_Count[playerid] < 1) return 0;
    new sv = G_List[playerid][G_Sel[playerid]];
    new fiyat = Galeri_Fiyat(sv);

    if(Arac_SahipSayisi(pDbId[playerid]) >= ARAC_LIMIT)
    {
        new lm[80];
        format(lm, sizeof lm, "[Galeri] En fazla %d araca sahip olabilirsin. Once /araclarim ile birini sat.", ARAC_LIMIT);
        SendClientMessage(playerid, 0xFF4040FF, lm);
        return 0;
    }
    if(GetPlayerMoney(playerid) < fiyat)
    {
        SendClientMessage(playerid, 0xFF4040FF, "[Galeri] Yeterli paran yok!");
        return 0;
    }

    new model = GVeh[sv][gModel];
    new col = SwatchVehCol[G_Color[playerid]];
    new msg[96], fs[24];

    Galeri_Kapat(playerid, true);
    new adx[40];
    format(adx, sizeof adx, "%s %s", GVeh[sv][gBrand], GVeh[sv][gName]);
    if(!Arac_Ekle(playerid, model, col, adx, fiyat))
    {
        SendClientMessage(playerid, 0xFF4040FF, "[Galeri] Arac olusturulamadi, tekrar dene.");
        return 0;
    }
    GivePlayerMoney(playerid, -fiyat);
    HesapKaydet(playerid);

    FmtMoney(fiyat, fs, sizeof fs);
    format(msg, sizeof msg, "[Galeri] %s %s satin aldin! (%s)", GVeh[sv][gBrand], GVeh[sv][gName], fs);
    SendClientMessage(playerid, COL_GREEN, msg);
    SendClientMessage(playerid, COL_YEL, "[Galeri] Aracin kilitli baslar: /kilit ile ac-kapat, /araclarim ile yonet.");
    return 1;
}

stock Galeri_FavDegistir(playerid)
{
    if(G_Count[playerid] < 1) return 0;
    new sv = G_List[playerid][G_Sel[playerid]];
    G_Fav[playerid][sv] = !G_Fav[playerid][sv];

    if(G_Fav[playerid][sv]) SendClientMessage(playerid, COL_YEL, "[Galeri] Favorilere eklendi.");
    else SendClientMessage(playerid, COL_YEL, "[Galeri] Favorilerden cikarildi.");

    if(G_Cat[playerid] == GAL_FAV) Galeri_Yeniden(playerid);
    else Galeri_Yenile(playerid);
    return 1;
}

stock Galeri_Karsilastir(playerid)
{
    if(G_Count[playerid] < 1) return 0;
    new sv = G_List[playerid][G_Sel[playerid]];

    if(G_Compare[playerid] == -1 || G_Compare[playerid] == sv)
    {
        G_Compare[playerid] = sv;
        SendClientMessage(playerid, COL_YEL, "[Galeri] Karsilastirma icin simdi baska bir arac sec ve tekrar Karsilastir'a bas.");
        return 1;
    }

    new a = G_Compare[playerid];
    new info[600], p1[24], p2[24];
    FmtMoney(Galeri_Fiyat(a), p1, sizeof p1);
    FmtMoney(Galeri_Fiyat(sv), p2, sizeof p2);

    format(info, sizeof info,
        "Ozellik\t%s\t%s\nFiyat\t%s\t%s\nMaks. Hiz\t%d%%\t%d%%\nHizlanma\t%d%%\t%d%%\nFren\t%d%%\t%d%%\nYol Tutusu\t%d%%\t%d%%\nYakit\t%s\t%s\nVites\t%s\t%s\nCekis\t%s\t%s",
        GVeh[a][gName], GVeh[sv][gName],
        p1, p2,
        GVeh[a][gSpd], GVeh[sv][gSpd],
        GVeh[a][gAcc], GVeh[sv][gAcc],
        GVeh[a][gBrk], GVeh[sv][gBrk],
        GVeh[a][gHnd], GVeh[sv][gHnd],
        GVeh[a][gFuel], GVeh[sv][gFuel],
        GVeh[a][gGear], GVeh[sv][gGear],
        GVeh[a][gDrive], GVeh[sv][gDrive]);

    G_Compare[playerid] = -1;
    Galeri_Dialog(playerid, DLG_COMPARE, DIALOG_STYLE_TABLIST_HEADERS, "Arac Karsilastirma", info, "Tamam", "");
    return 1;
}

// ------------------------------------------------------------
//  CALLBACKLER
// ------------------------------------------------------------
forward Galeri_Zamanlayici(playerid);
public Galeri_Zamanlayici(playerid)
{
    if(!G_Open[playerid]) return 1;

    if(G_Spin[playerid] && G_Count[playerid] > 0)
    {
        G_RotZ[playerid] += 4.0;
        if(G_RotZ[playerid] >= 360.0) G_RotZ[playerid] -= 360.0;
        Galeri_Onizleme(playerid);
    }

    new str[16];
    for(new b = 0; b < 4; b++)
    {
        if(G_BarCur[playerid][b] == G_BarTar[playerid][b]) continue;

        if(G_BarCur[playerid][b] < G_BarTar[playerid][b])
        {
            G_BarCur[playerid][b] += 4;
            if(G_BarCur[playerid][b] > G_BarTar[playerid][b]) G_BarCur[playerid][b] = G_BarTar[playerid][b];
        }
        else
        {
            G_BarCur[playerid][b] -= 4;
            if(G_BarCur[playerid][b] < G_BarTar[playerid][b]) G_BarCur[playerid][b] = G_BarTar[playerid][b];
        }

        PlayerTextDrawTextSize(playerid, TD_BarFill[playerid][b], GAL_X(BAR_X) + GAL_S(1.0 + (BAR_W - 1.0) * float(G_BarCur[playerid][b]) / 100.0), 0.0);
        PlayerTextDrawShow(playerid, TD_BarFill[playerid][b]);
        format(str, sizeof str, "%d%%", G_BarCur[playerid][b]);
        PlayerTextDrawSetString(playerid, TD_BarPct[playerid][b], str);
    }
    return 1;
}

forward Galeri_TestTick(playerid);
public Galeri_TestTick(playerid)
{
    if(!G_Testing[playerid]) return 1;

    G_TestSec[playerid]--;
    if(G_TestSec[playerid] <= 0 || !IsPlayerInVehicle(playerid, G_TestVeh[playerid]))
    {
        Galeri_TestBitir(playerid, true);
        return 1;
    }
    new s[40];
    format(s, sizeof s, "Test Surusu: %02d:%02d", G_TestSec[playerid] / 60, G_TestSec[playerid] % 60);
    PlayerTextDrawSetString(playerid, G_TDTest[playerid], s);
    return 1;
}

stock Galeri_Init()
{
    GAL_COUNT = sizeof(GVeh);
    if(GAL_COUNT > MAX_GAL_VEH) GAL_COUNT = MAX_GAL_VEH;
    for(new i = 0; i < GAL_P; i++) Galeri_Sifirla(i);
    printf("[Galeri] Duktur RP Arac Galerisi yuklendi (%d arac).", GAL_COUNT);
    return 1;
}

stock Galeri_Exit()
{
    for(new i = 0; i < GAL_P; i++)
    {
        if(!IsPlayerConnected(i)) continue;
        if(G_Open[i]) Galeri_Kapat(i, true);
        if(G_Testing[i]) Galeri_TestBitir(i, false);
    }
    return 1;
}

stock Galeri_Connect(playerid)
{
    if(playerid >= GAL_P) return 1;
    Galeri_Sifirla(playerid);
    return 1;
}

stock Galeri_Disconnect(playerid)
{
    if(playerid >= GAL_P) return 1;
    if(G_Open[playerid])
    {
        G_Open[playerid] = false;
        KillTimer(G_Timer[playerid]);
    }
    if(G_Testing[playerid])
    {
        G_Testing[playerid] = false;
        KillTimer(G_TestTimer[playerid]);
        if(G_TestVeh[playerid] != INVALID_VEHICLE_ID) DestroyVehicle(G_TestVeh[playerid]);
    }
    if(G_LastBought[playerid] != INVALID_VEHICLE_ID) DestroyVehicle(G_LastBought[playerid]);
    Galeri_Sifirla(playerid);
    return 1;
}

stock Galeri_Death(playerid)
{
    if(playerid >= GAL_P) return 1;
    if(G_Open[playerid]) Galeri_Kapat(playerid, true);
    if(G_Testing[playerid]) Galeri_TestBitir(playerid, false);
    return 1;
}

stock Galeri_Komut(playerid, cmdtext[])
{
    if(playerid >= GAL_P) return 0;

    if(!strcmp(cmdtext, "/galeri", true))
    {
        if(G_Open[playerid] || G_Testing[playerid]) return 1;
        if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        {
            SendClientMessage(playerid, 0xFF4040FF, "[Galeri] Galeriyi acmak icin araktan inmelisin.");
            return 1;
        }
        if(GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || !IsPlayerInRangeOfPoint(playerid, 12.0, GALERI_X, GALERI_Y, GALERI_Z))
        {
            SendClientMessage(playerid, 0xFF4040FF, "[Galeri] Galeriye yakin olmalisin (Belediye onundeki galeri noktasi).");
            return 1;
        }
        Galeri_Ac(playerid, true);
        return 1;
    }
    if(!strcmp(cmdtext, "/testbitir", true))
    {
        if(G_Testing[playerid]) Galeri_TestBitir(playerid, true);
        return 1;
    }
    return 0;
}

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    if(playerid >= GAL_P) return 0;
    if(clickedid == Text:INVALID_TEXT_DRAW)
    {
        if(G_Open[playerid] && !G_InDialog[playerid])
        {
            Galeri_Kapat(playerid, true);
            return 1;
        }
    }
    return 0;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(playerid >= GAL_P || !G_Open[playerid]) return 0;

    #if GAL_DEBUG
    new dbg[56];
    format(dbg, sizeof dbg, "[Galeri-DEBUG] tiklanan td id: %d", _:playertextid);
    SendClientMessage(playerid, 0x00FFFFFF, dbg);
    #endif

    // kategoriler
    for(new c = 0; c < GAL_CATS; c++)
    {
        if(playertextid == TD_CatBtn[playerid][c] || playertextid == TD_CatTxt[playerid][c])
        {
            G_Cat[playerid] = c;
            Galeri_Yeniden(playerid);
            return 1;
        }
    }

    // arac kartlari
    for(new c = 0; c < GAL_CARDS; c++)
    {
        if(playertextid == TD_CardBg[playerid][c] || playertextid == TD_CardMdl[playerid][c] || playertextid == TD_CardName[playerid][c] || playertextid == TD_CardPrice[playerid][c])
        {
            new idx = G_Page[playerid] + c;
            if(idx < G_Count[playerid])
            {
                G_Sel[playerid] = idx;
                Galeri_Yenile(playerid);
            }
            return 1;
        }
    }

    // onceki / sonraki arac
    if(playertextid == TD_ArrL[playerid] || playertextid == TD_ArrLT[playerid])
    {
        if(G_Count[playerid] > 0)
        {
            if(G_Sel[playerid] > 0) G_Sel[playerid]--;
            else G_Sel[playerid] = G_Count[playerid] - 1;
            Galeri_Yenile(playerid);
        }
        return 1;
    }
    if(playertextid == TD_ArrR[playerid] || playertextid == TD_ArrRT[playerid])
    {
        if(G_Count[playerid] > 0)
        {
            if(G_Sel[playerid] < G_Count[playerid] - 1) G_Sel[playerid]++;
            else G_Sel[playerid] = 0;
            Galeri_Yenile(playerid);
        }
        return 1;
    }

    // kamera
    for(new c = 0; c < 6; c++)
    {
        if(playertextid == TD_Cam[playerid][c] || playertextid == TD_CamTxt[playerid][c])
        {
            switch(c)
            {
                case 0:
                {
                    G_Zoom[playerid] += 0.15;
                    if(G_Zoom[playerid] > 2.0) G_Zoom[playerid] = 2.0;
                }
                case 1:
                {
                    G_Zoom[playerid] -= 0.15;
                    if(G_Zoom[playerid] < 0.5) G_Zoom[playerid] = 0.5;
                }
                case 2: G_Spin[playerid] = !G_Spin[playerid];
                case 3:
                {
                    G_Spin[playerid] = false;
                    G_RotZ[playerid] = CAM_ON;
                }
                case 4:
                {
                    G_Spin[playerid] = false;
                    G_RotZ[playerid] = CAM_ARKA;
                }
                case 5:
                {
                    G_Spin[playerid] = false;
                    G_RotZ[playerid] = CAM_YAN;
                }
            }
            if(G_Count[playerid] > 0) Galeri_Onizleme(playerid);
            return 1;
        }
    }

    // renkler
    for(new c = 0; c < GAL_COLS; c++)
    {
        if(playertextid == TD_Sw[playerid][c])
        {
            G_Color[playerid] = c;
            Galeri_Yenile(playerid);
            return 1;
        }
    }

    // alt butonlar
    if(playertextid == TD_Btn[playerid][0] || playertextid == TD_BtnTxt[playerid][0])
    {
        Galeri_Kapat(playerid, true);
        return 1;
    }
    if(playertextid == TD_Btn[playerid][1] || playertextid == TD_BtnTxt[playerid][1])
    {
        Galeri_FavDegistir(playerid);
        return 1;
    }
    if(playertextid == TD_Btn[playerid][2] || playertextid == TD_BtnTxt[playerid][2])
    {
        Galeri_Dialog(playerid, DLG_FILTER, DIALOG_STYLE_LIST, "Filtreleme",
            "Arama (isim / marka)\nMarka Filtresi\nMinimum Fiyat\nMaksimum Fiyat\nMinimum Maks. Hiz (%)\nFiltreleri Temizle",
            "Sec", "Geri");
        return 1;
    }
    if(playertextid == TD_Btn[playerid][3] || playertextid == TD_BtnTxt[playerid][3])
    {
        Galeri_TestBaslat(playerid);
        return 1;
    }
    if(playertextid == TD_Btn[playerid][4] || playertextid == TD_BtnTxt[playerid][4])
    {
        if(G_Count[playerid] < 1) return 1;
        new sv = G_List[playerid][G_Sel[playerid]];

        #if GAL_VIP_KONTROL
        if(GVeh[sv][gTag] == 1 && GetPVarInt(playerid, "VIP") == 0)
        {
            SendClientMessage(playerid, 0xFF4040FF, "[Galeri] Bu arac sadece VIP uyelere ozel!");
            return 1;
        }
        #endif

        new info[200], fs[24];
        FmtMoney(Galeri_Fiyat(sv), fs, sizeof fs);
        format(info, sizeof info, "{FFFFFF}Bu araci satin almak istiyor musun?\n\n{FFC800}Arac:  {FFFFFF}%s %s\n{FFC800}Fiyat: {39D353}%s", GVeh[sv][gBrand], GVeh[sv][gName], fs);
        Galeri_Dialog(playerid, DLG_BUY, DIALOG_STYLE_MSGBOX, "Satin Alma Onayi", info, "Satin Al", "Iptal");
        return 1;
    }
    if(playertextid == TD_Btn[playerid][5] || playertextid == TD_BtnTxt[playerid][5])
    {
        Galeri_Karsilastir(playerid);
        return 1;
    }
    return 0;
}

stock Galeri_DlgResp(playerid, dialogid, response, listitem, inputtext[])
{
    if(playerid >= GAL_P) return 0;
    if(dialogid < DLG_FILTER || dialogid > DLG_COMPARE) return 0;

    G_InDialog[playerid] = false;
    if(!G_Open[playerid]) return 1;

    switch(dialogid)
    {
        case DLG_FILTER:
        {
            if(response)
            {
                switch(listitem)
                {
                    case 0: Galeri_Dialog(playerid, DLG_SEARCH, DIALOG_STYLE_INPUT, "Arama", "Arac veya marka adi yaz (bos birak = temizle):", "Ara", "Geri");
                    case 1: Galeri_Dialog(playerid, DLG_BRAND, DIALOG_STYLE_INPUT, "Marka Filtresi", "Marka adi yaz (ornek: Karin, Grotti) (bos = temizle):", "Uygula", "Geri");
                    case 2: Galeri_Dialog(playerid, DLG_MINP, DIALOG_STYLE_INPUT, "Minimum Fiyat", "Minimum fiyat yaz (0 = sinir yok):", "Uygula", "Geri");
                    case 3: Galeri_Dialog(playerid, DLG_MAXP, DIALOG_STYLE_INPUT, "Maksimum Fiyat", "Maksimum fiyat yaz (0 = sinir yok):", "Uygula", "Geri");
                    case 4: Galeri_Dialog(playerid, DLG_SPD, DIALOG_STYLE_INPUT, "Minimum Maks. Hiz", "Minimum hiz yuzdesi yaz (ornek: 90) (0 = sinir yok):", "Uygula", "Geri");
                    case 5:
                    {
                        G_FMinP[playerid] = 0;
                        G_FMaxP[playerid] = 0;
                        G_FMinSpd[playerid] = 0;
                        G_FBrand[playerid][0] = 0;
                        G_FSearch[playerid][0] = 0;
                        Galeri_Yeniden(playerid);
                    }
                }
            }
        }
        case DLG_SEARCH:
        {
            if(response)
            {
                format(G_FSearch[playerid], 24, "%s", inputtext);
                Galeri_Yeniden(playerid);
            }
        }
        case DLG_BRAND:
        {
            if(response)
            {
                format(G_FBrand[playerid], 24, "%s", inputtext);
                Galeri_Yeniden(playerid);
            }
        }
        case DLG_MINP:
        {
            if(response)
            {
                G_FMinP[playerid] = strval(inputtext);
                if(G_FMinP[playerid] < 0) G_FMinP[playerid] = 0;
                Galeri_Yeniden(playerid);
            }
        }
        case DLG_MAXP:
        {
            if(response)
            {
                G_FMaxP[playerid] = strval(inputtext);
                if(G_FMaxP[playerid] < 0) G_FMaxP[playerid] = 0;
                Galeri_Yeniden(playerid);
            }
        }
        case DLG_SPD:
        {
            if(response)
            {
                G_FMinSpd[playerid] = strval(inputtext);
                if(G_FMinSpd[playerid] < 0) G_FMinSpd[playerid] = 0;
                Galeri_Yeniden(playerid);
            }
        }
        case DLG_BUY:
        {
            if(response) Galeri_SatinAl(playerid);
        }
        case DLG_COMPARE:
        {
            // sadece bilgi penceresi
        }
    }

    if(G_Open[playerid] && !G_InDialog[playerid]) SelectTextDraw(playerid, COL_YEL);
    return 1;
}

// ============================================================
//                    MULK (EV) SISTEMI
//  Admin /mulkekle [fiyat] [tip] ile bulundugu yere mulk ekler.
//  Oyuncular girisindeki yesil eve basarak satin alir.
//  Veriler rp_server.db icindeki 'mulkler' tablosunda tutulur.
// ============================================================
#define MAX_MULK        150
#define MULK_LIMIT      2
#define MULK_SATIS_ORAN 80
#define MULK_TIP_SAYI   6
#define DLG_MULK_AL     7730
#define DLG_MULK_YONET  7731

new const MulkTipAd[MULK_TIP_SAYI][] =
{
    "Studyo Daire", "Kucuk Ev", "Orta Ev", "Genis Ev", "Buyuk Villa", "Luks Daire"
};
new const Float:MulkIc[MULK_TIP_SAYI][3] =
{
    {266.4, 304.9, 999.15},
    {244.4, 305.0, 999.15},
    {2496.0, -1692.1, 1014.74},
    {2324.4, -1149.5, 1050.71},
    {140.2, 1366.5, 1083.86},
    {295.1, 1473.4, 1080.26}
};
new const MulkIcInt[MULK_TIP_SAYI] = {2, 1, 3, 12, 5, 15};

new bool:mVar[MAX_MULK];
new mDb[MAX_MULK];
new mTip[MAX_MULK];
new mFiyat[MAX_MULK];
new mSahip[MAX_MULK];
new mSahipAd[MAX_MULK][MAX_PLAYER_NAME];
new bool:mKilit[MAX_MULK];
new Float:mGiris[MAX_MULK][3];
new mPkGiris[MAX_MULK];
new mPkCikis[MAX_MULK];
new Text3D:mLblG[MAX_MULK];
new Text3D:mLblC[MAX_MULK];
new pIcMulk[MAX_PLAYERS];
new pMulkSec[MAX_PLAYERS];

stock Mulk_Sayi(dbid)
{
    new n = 0;
    for (new i = 0; i < MAX_MULK; i++)
    {
        if (mVar[i] && mSahip[i] == dbid) n++;
    }
    return n;
}

stock Mulk_Kur(k)
{
    new s[140], t = mTip[k], vw = 2000 + k;
    if (mSahip[k] == 0)
    {
        mPkGiris[k] = CreatePickup(1273, 1, mGiris[k][0], mGiris[k][1], mGiris[k][2], 0);
        format(s, sizeof s, "SATILIK - %s\nFiyat: $%d\nSatin almak icin uzerine yuru", MulkTipAd[t], mFiyat[k]);
        mLblG[k] = Create3DTextLabel(s, 0x33CC33FF, mGiris[k][0], mGiris[k][1], mGiris[k][2] + 0.8, 15.0, 0, 1);
    }
    else
    {
        mPkGiris[k] = CreatePickup(1272, 1, mGiris[k][0], mGiris[k][1], mGiris[k][2], 0);
        if (mKilit[k]) format(s, sizeof s, "%s\nSahibi: %s\nKilitli", MulkTipAd[t], mSahipAd[k]);
        else format(s, sizeof s, "%s\nSahibi: %s\nAcik", MulkTipAd[t], mSahipAd[k]);
        mLblG[k] = Create3DTextLabel(s, 0xFF9900FF, mGiris[k][0], mGiris[k][1], mGiris[k][2] + 0.8, 15.0, 0, 1);
    }
    mPkCikis[k] = CreatePickup(1318, 1, MulkIc[t][0], MulkIc[t][1], MulkIc[t][2], vw);
    mLblC[k] = Create3DTextLabel("Cikis", C_BEYAZ, MulkIc[t][0], MulkIc[t][1], MulkIc[t][2] + 0.8, 8.0, vw, 1);
}

stock Mulk_Kaldir(k)
{
    DestroyPickup(mPkGiris[k]);
    DestroyPickup(mPkCikis[k]);
    Delete3DTextLabel(mLblG[k]);
    Delete3DTextLabel(mLblC[k]);
}

stock Mulk_Yenile(k)
{
    Mulk_Kaldir(k);
    Mulk_Kur(k);
}

stock Mulk_Kaydet(k)
{
    new q[300], e[MAX_PLAYER_NAME * 2];
    Esc(mSahipAd[k], e);
    format(q, sizeof q, "UPDATE mulkler SET fiyat=%d,sahip=%d,sahipad='%s',kilit=%d WHERE id=%d", mFiyat[k], mSahip[k], e, _:mKilit[k], mDb[k]);
    Sorgu(q);
}

stock Mulk_Init()
{
    Sorgu("CREATE TABLE IF NOT EXISTS mulkler (id INTEGER PRIMARY KEY AUTOINCREMENT, tip INTEGER, fiyat INTEGER, sahip INTEGER, sahipad TEXT, kilit INTEGER, x REAL, y REAL, z REAL)");
    for (new i = 0; i < MAX_MULK; i++) mVar[i] = false;
    new DBResult:r = db_query(gDb, "SELECT id,tip,fiyat,sahip,sahipad,kilit,x,y,z FROM mulkler");
    if (_:r == 0) return 0;
    new n = db_num_rows(r), f[32];
    for (new k = 0; k < n && k < MAX_MULK; k++)
    {
        db_get_field(r, 0, f, sizeof f); mDb[k] = strval(f);
        db_get_field(r, 1, f, sizeof f); mTip[k] = strval(f);
        db_get_field(r, 2, f, sizeof f); mFiyat[k] = strval(f);
        db_get_field(r, 3, f, sizeof f); mSahip[k] = strval(f);
        db_get_field(r, 4, mSahipAd[k], MAX_PLAYER_NAME);
        db_get_field(r, 5, f, sizeof f); mKilit[k] = (strval(f) != 0);
        db_get_field(r, 6, f, sizeof f); mGiris[k][0] = floatstr(f);
        db_get_field(r, 7, f, sizeof f); mGiris[k][1] = floatstr(f);
        db_get_field(r, 8, f, sizeof f); mGiris[k][2] = floatstr(f);
        if (mTip[k] < 0 || mTip[k] >= MULK_TIP_SAYI) mTip[k] = 0;
        mVar[k] = true;
        Mulk_Kur(k);
        db_next_row(r);
    }
    db_free_result(r);
    printf("[RP] %d mulk yuklendi.", n);
    return 1;
}

stock Mulk_Gir(playerid, k)
{
    new t = mTip[k];
    SetPlayerInterior(playerid, MulkIcInt[t]);
    SetPlayerVirtualWorld(playerid, 2000 + k);
    SetPlayerPos(playerid, MulkIc[t][0], MulkIc[t][1], MulkIc[t][2]);
    SetCameraBehindPlayer(playerid);
    pIcMulk[playerid] = k;
    pSonTP[playerid] = GetTickCount();
}

stock Mulk_Cik(playerid, k)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, mGiris[k][0], mGiris[k][1], mGiris[k][2] + 0.3);
    SetCameraBehindPlayer(playerid);
    pIcMulk[playerid] = -1;
    pSonTP[playerid] = GetTickCount();
}

// Giris pickup'ina basinca: satilik ise satin alma penceresi, sahipli ise giris.
stock Mulk_Pickup(playerid, pickupid)
{
    for (new k = 0; k < MAX_MULK; k++)
    {
        if (!mVar[k]) continue;
        if (pickupid == mPkCikis[k])
        {
            Mulk_Cik(playerid, k);
            return 1;
        }
        if (pickupid != mPkGiris[k]) continue;
        if (mSahip[k] == 0)
        {
            new s[220];
            pMulkSec[playerid] = k;
            format(s, sizeof s, "{FFFFFF}Bu mulk satilik!\n\n{FFC800}Tip:   {FFFFFF}%s\n{FFC800}Fiyat: {39D353}$%d\n\n{FFFFFF}Satin almak istiyor musun?", MulkTipAd[mTip[k]], mFiyat[k]);
            ShowPlayerDialog(playerid, DLG_MULK_AL, DIALOG_STYLE_MSGBOX, "Mulk Satin Al", s, "Satin Al", "Iptal");
            return 1;
        }
        if (mSahip[k] == pDbId[playerid] || !mKilit[k])
        {
            Mulk_Gir(playerid, k);
        }
        else GameTextForPlayer(playerid, "~r~Kapi kilitli", 2000, 3);
        return 1;
    }
    return 0;
}

// Oyuncunun yakinindaki veya icinde bulundugu mulk
stock Mulk_Bul(playerid)
{
    if (pIcMulk[playerid] >= 0 && mVar[pIcMulk[playerid]]) return pIcMulk[playerid];
    for (new k = 0; k < MAX_MULK; k++)
    {
        if (mVar[k] && IsPlayerInRangeOfPoint(playerid, 3.0, mGiris[k][0], mGiris[k][1], mGiris[k][2])) return k;
    }
    return -1;
}

stock Mulk_DlgResp(playerid, dialogid, response)
{
    if (dialogid == DLG_MULK_AL)
    {
        if (!response) return 1;
        new k = pMulkSec[playerid], s[100];
        if (k < 0 || k >= MAX_MULK || !mVar[k]) return 1;
        if (mSahip[k] != 0) return SendClientMessage(playerid, C_KIRMIZI, "Bu mulk artik satilik degil."), 1;
        if (Mulk_Sayi(pDbId[playerid]) >= MULK_LIMIT)
        {
            format(s, sizeof s, "En fazla %d mulke sahip olabilirsin.", MULK_LIMIT);
            SendClientMessage(playerid, C_KIRMIZI, s);
            return 1;
        }
        if (GetPlayerMoney(playerid) < mFiyat[k])
        {
            SendClientMessage(playerid, C_KIRMIZI, "Yeterli paran yok.");
            return 1;
        }
        GivePlayerMoney(playerid, -mFiyat[k]);
        mSahip[k] = pDbId[playerid];
        GetPlayerName(playerid, mSahipAd[k], MAX_PLAYER_NAME);
        mKilit[k] = true;
        Mulk_Kaydet(k);
        Mulk_Yenile(k);
        HesapKaydet(playerid);
        SendClientMessage(playerid, C_YESIL, "Tebrikler, mulku satin aldin! /mulkkilit ile kapiyi kilitleyebilir, /mulksat ile satabilirsin.");
        return 1;
    }
    if (dialogid == DLG_MULK_YONET)
    {
        if (!response) return 1;
        new k = pMulkSec[playerid];
        if (k < 0 || k >= MAX_MULK || !mVar[k] || mSahip[k] != pDbId[playerid]) return 1;
        new para = (mFiyat[k] * MULK_SATIS_ORAN) / 100, s[100];
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pIcMulk[i] == k) Mulk_Cik(i, k);
        }
        GivePlayerMoney(playerid, para);
        mSahip[k] = 0;
        mSahipAd[k][0] = EOS;
        mKilit[k] = false;
        Mulk_Kaydet(k);
        Mulk_Yenile(k);
        HesapKaydet(playerid);
        format(s, sizeof s, "Mulku $%d karsiliginda sattin.", para);
        SendClientMessage(playerid, C_YESIL, s);
        return 1;
    }
    return 0;
}

stock Mulk_Komut(playerid, const cmd[], const cmdtext[], idx)
{
    // ---------- ADMIN ----------
    if (!strcmp(cmd, "/mulkekle", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new a1[12], a2[4], s[160];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new fiyat = strval(a1), tip = strval(a2);
        if (!strlen(a1) || fiyat < 1 || tip < 0 || tip >= MULK_TIP_SAYI)
        {
            SendClientMessage(playerid, C_GRI, "Kullanim: /mulkekle [fiyat] [tip 0-5]");
            for (new i = 0; i < MULK_TIP_SAYI; i++)
            {
                format(s, sizeof s, "  Tip %d: %s", i, MulkTipAd[i]);
                SendClientMessage(playerid, C_GRI, s);
            }
            return 1;
        }
        if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
            return SendClientMessage(playerid, C_GRI, "Mulk girisi sadece disarida (interior 0) eklenebilir."), 1;
        new k = -1;
        for (new i = 0; i < MAX_MULK; i++)
        {
            if (!mVar[i]) { k = i; break; }
        }
        if (k == -1) return SendClientMessage(playerid, C_KIRMIZI, "Mulk limiti doldu."), 1;

        GetPlayerPos(playerid, mGiris[k][0], mGiris[k][1], mGiris[k][2]);
        mTip[k] = tip;
        mFiyat[k] = fiyat;
        mSahip[k] = 0;
        mSahipAd[k][0] = EOS;
        mKilit[k] = false;
        new q[220], f[16];
        format(q, sizeof q, "INSERT INTO mulkler (tip,fiyat,sahip,sahipad,kilit,x,y,z) VALUES (%d,%d,0,'',0,%f,%f,%f)", tip, fiyat, mGiris[k][0], mGiris[k][1], mGiris[k][2]);
        Sorgu(q);
        new DBResult:r = db_query(gDb, "SELECT last_insert_rowid()");
        if (_:r != 0)
        {
            db_get_field(r, 0, f, sizeof f);
            mDb[k] = strval(f);
            db_free_result(r);
        }
        mVar[k] = true;
        Mulk_Kur(k);
        format(s, sizeof s, "Mulk eklendi (No: %d, %s, $%d). Oyuncular satin alabilir.", k, MulkTipAd[tip], fiyat);
        SendClientMessage(playerid, C_YESIL, s);
        return 1;
    }
    if (!strcmp(cmd, "/mulksil", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new k = Mulk_Bul(playerid);
        if (k < 0) return SendClientMessage(playerid, C_GRI, "Silinecek mulkun girisine yakin ol veya mulkun icinde ol."), 1;
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pIcMulk[i] == k) Mulk_Cik(i, k);
        }
        new q[60];
        format(q, sizeof q, "DELETE FROM mulkler WHERE id=%d", mDb[k]);
        Sorgu(q);
        Mulk_Kaldir(k);
        mVar[k] = false;
        SendClientMessage(playerid, C_YESIL, "Mulk silindi.");
        return 1;
    }
    if (!strcmp(cmd, "/mulkfiyat", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new a1[12];
        Param(cmdtext, idx, a1);
        new fiyat = strval(a1), k = Mulk_Bul(playerid);
        if (fiyat < 1 || k < 0) return SendClientMessage(playerid, C_GRI, "Kullanim: mulkun yakininda /mulkfiyat [fiyat]"), 1;
        mFiyat[k] = fiyat;
        Mulk_Kaydet(k);
        Mulk_Yenile(k);
        SendClientMessage(playerid, C_YESIL, "Mulk fiyati guncellendi.");
        return 1;
    }
    if (!strcmp(cmd, "/mulkliste", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new s[144], say = 0;
        for (new k = 0; k < MAX_MULK; k++)
        {
            if (!mVar[k]) continue;
            if (mSahip[k] == 0) format(s, sizeof s, "[%d] %s - $%d - SATILIK - X:%.1f Y:%.1f", k, MulkTipAd[mTip[k]], mFiyat[k], mGiris[k][0], mGiris[k][1]);
            else format(s, sizeof s, "[%d] %s - $%d - Sahip: %s", k, MulkTipAd[mTip[k]], mFiyat[k], mSahipAd[k]);
            SendClientMessage(playerid, C_BEYAZ, s);
            say++;
        }
        if (!say) SendClientMessage(playerid, C_GRI, "Henuz mulk yok. /mulkekle kullan.");
        return 1;
    }
    // ---------- OYUNCU ----------
    if (!strcmp(cmd, "/mulkkilit", true))
    {
        new k = Mulk_Bul(playerid);
        if (k < 0 || mSahip[k] != pDbId[playerid]) return SendClientMessage(playerid, C_GRI, "Kendi mulkunun yaninda veya icinde olmalisin."), 1;
        mKilit[k] = !mKilit[k];
        Mulk_Kaydet(k);
        Mulk_Yenile(k);
        if (mKilit[k]) SendClientMessage(playerid, C_YESIL, "Mulk kilitlendi.");
        else SendClientMessage(playerid, C_YESIL, "Mulkun kilidi acildi.");
        return 1;
    }
    if (!strcmp(cmd, "/mulksat", true))
    {
        new k = Mulk_Bul(playerid), s[160];
        if (k < 0 || mSahip[k] != pDbId[playerid]) return SendClientMessage(playerid, C_GRI, "Kendi mulkunun yaninda veya icinde olmalisin."), 1;
        pMulkSec[playerid] = k;
        format(s, sizeof s, "{FFFFFF}%s mulkunu devlete satmak istiyor musun?\n\n{FFC800}Alacagin tutar: {39D353}$%d", MulkTipAd[mTip[k]], (mFiyat[k] * MULK_SATIS_ORAN) / 100);
        ShowPlayerDialog(playerid, DLG_MULK_YONET, DIALOG_STYLE_MSGBOX, "Mulk Sat", s, "Sat", "Iptal");
        return 1;
    }
    if (!strcmp(cmd, "/evim", true))
    {
        new s[100], say = 0;
        for (new k = 0; k < MAX_MULK; k++)
        {
            if (!mVar[k] || mSahip[k] != pDbId[playerid]) continue;
            if (mKilit[k]) format(s, sizeof s, "Mulkun [%d]: %s - Kilitli", k, MulkTipAd[mTip[k]]);
            else format(s, sizeof s, "Mulkun [%d]: %s - Acik", k, MulkTipAd[mTip[k]]);
            SendClientMessage(playerid, C_BEYAZ, s);
            if (!say) SetPlayerCheckpoint(playerid, mGiris[k][0], mGiris[k][1], mGiris[k][2], 3.0);
            say++;
        }
        if (!say) SendClientMessage(playerid, C_GRI, "Hic mulkun yok. Satilik evlerin yesil ev isaretine basarak satin alabilirsin.");
        else SendClientMessage(playerid, C_SARI, "Ilk mulkunun yeri haritada isaretlendi.");
        return 1;
    }
    return 0;
}

// ============================================================
//                          CALLBACKLER
// ============================================================

main()
{
    print("\n----------------------------------");
    print(" Duktur RP yuklendi");
    print("----------------------------------\n");
}

public OnGameModeInit()
{
    SetGameModeText("Duktur RP");
    DisableInteriorEnterExits();
    EnableStuntBonusForAll(0);
    UsePlayerPedAnims();
    ShowPlayerMarkers(0);
    SetNameTagDrawDistance(25.0);
    AddPlayerClass(0, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);

    gDb = db_open(DB_DOSYA);
    if (_:gDb == 0) print("[RP] HATA: Veritabani acilamadi!");

    Sorgu("CREATE TABLE IF NOT EXISTS hesaplar (id INTEGER PRIMARY KEY AUTOINCREMENT, nick TEXT, rpadi TEXT, tuz TEXT, hash TEXT, skin INTEGER, para INTEGER, admin INTEGER, dep INTEGER, rutbe INTEGER, pasaport INTEGER, cins INTEGER)");
    Sorgu("CREATE TABLE IF NOT EXISTS binalar (id INTEGER PRIMARY KEY AUTOINCREMENT, dep INTEGER, preset INTEGER, ex REAL, ey REAL, ez REAL, wx REAL, wy REAL, wz REAL, ax REAL, ay REAL, az REAL)");

    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        pIcBina[i] = -1;
        pIcMulk[i] = -1;
    }
    BinalariYukle();
    Arac_Init();
    Mulk_Init();
    Galeri_Init();

    SetTimer("Saniye", 1000, true);
    SetTimer("HavaDegis", 600000, true);
    SetTimer("OtoKaydet", 300000, true);
    HavaDegis();
    return 1;
}

public OnGameModeExit()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i)) HesapKaydet(i);
    }
    Galeri_Exit();
    Arac_HepsiniKaydet();
    db_close(gDb);
    return 1;
}

public Saniye()
{
    new h, m, s;
    gettime(h, m, s);
    if (gSaat != -1)
    {
        h = gSaat;
        m = 0;
    }
    SetWorldTime(h);
    new str[144], ad[MAX_PLAYER_NAME];
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i) || pAsama[i] != 5) continue;
        SetPlayerTime(i, h, m);
        if (pDuty[i])
        {
            SetPlayerHealth(i, 100.0);
            SetPlayerArmour(i, 100.0);
        }
        if (pHudVar[i])
        {
            RpAd(i, ad);
            format(str, sizeof str, "~y~%s~n~~g~$%d  ~w~%s  ~r~%02d:%02d", ad, GetPlayerMoney(i), DepAdi[pDep[i]], h, m);
            PlayerTextDrawSetString(i, pHud[i], str);
        }
    }
    return 1;
}

public HavaDegis()
{
    if (!gHavaOto) return 1;
    gHava = HavaListe[random(sizeof HavaListe)];
    SetWeather(gHava);
    return 1;
}

public OtoKaydet()
{
    Arac_HepsiniKaydet();
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i)) HesapKaydet(i);
    }
    return 1;
}

public KickGec(playerid)
{
    Kick(playerid);
    return 1;
}

public BanGec(playerid)
{
    Ban(playerid);
    return 1;
}

public OnPlayerConnect(playerid)
{
    pAsama[playerid] = 0;
    pDbId[playerid] = 0;
    pHata[playerid] = 0;
    pTuz[playerid] = 0;
    pHash[playerid][0] = EOS;
    pRpAdi[playerid][0] = EOS;
    pSkin[playerid] = 0;
    pParaKayit[playerid] = 0;
    pAdmin[playerid] = 0;
    pDep[playerid] = 0;
    pRutbe[playerid] = 0;
    pPasaport[playerid] = 0;
    pCins[playerid] = 0;
    pSkinIdx[playerid] = 0;
    pSonTP[playerid] = 0;
    pIcBina[playerid] = -1;
    pArac[playerid] = 0;
    pDuty[playerid] = false;
    pHudVar[playerid] = false;
    pIcMulk[playerid] = -1;
    pOtoAdmin[playerid] = false;
    {
        new nm[MAX_PLAYER_NAME];
        GetPlayerName(playerid, nm, sizeof nm);
        if (!strcmp(nm, OTO_ADMIN_NICK, true)) pOtoAdmin[playerid] = true;
    }
    Galeri_Connect(playerid);

#if defined SESI_AKTIF
    pLStream[playerid] = SV_NULL;
    if (SvGetVersion(playerid) == SV_NULL)
    {
        SendClientMessage(playerid, C_GRI, "SampVoice eklentisi bulunamadi, sesli sohbeti kullanamazsin.");
    }
    else if (SvHasMicro(playerid) == SV_FALSE)
    {
        SendClientMessage(playerid, C_GRI, "Mikrofon bulunamadi.");
    }
    else
    {
        pLStream[playerid] = SvCreateDLStreamAtPlayer(30.0, SV_INFINITY, playerid, 0xFF0000FF, "Yakin");
        if (pLStream[playerid])
        {
            SvAddKey(playerid, 0x42);
            SvAttachSpeakerToStream(pLStream[playerid], playerid);
            SendClientMessage(playerid, C_YESIL, "Konusmak icin B tusuna bas.");
        }
    }
#endif
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    if (pAsama[playerid] == 0)
    {
        pAsama[playerid] = 1;
        TogglePlayerSpectating(playerid, 1);
        SetTimerEx("GirisBaslat", 600, false, "i", playerid);
    }
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if (pAsama[playerid] != 5) return 0;
    return 1;
}

public GirisBaslat(playerid)
{
    if (!IsPlayerConnected(playerid)) return 0;
    SetPlayerCameraPos(playerid, 1520.0, -1690.0, 45.0);
    SetPlayerCameraLookAt(playerid, 1481.0, -1772.0, 20.0);

    new nick[MAX_PLAYER_NAME], e[64], q[300], f[40];
    GetPlayerName(playerid, nick, sizeof nick);
    Esc(nick, e);
    format(q, sizeof q, "SELECT id,tuz,hash FROM hesaplar WHERE nick='%s' COLLATE NOCASE OR rpadi='%s' COLLATE NOCASE LIMIT 1", e, e);
    new DBResult:r = db_query(gDb, q);
    pDbId[playerid] = 0;
    if (_:r != 0)
    {
        if (db_num_rows(r) > 0)
        {
            db_get_field(r, 0, f, sizeof f); pDbId[playerid] = strval(f);
            db_get_field(r, 1, f, sizeof f); pTuz[playerid] = strval(f);
            db_get_field(r, 2, pHash[playerid], 40);
        }
        db_free_result(r);
    }
    GirisDialog(playerid);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (pAsama[playerid] == 3)
    {
        // Karakter secimi onizlemesi
        TogglePlayerControllable(playerid, 0);
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
        SetPlayerFacingAngle(playerid, SPAWN_A);
        SetPlayerSkin(playerid, CinsSkin(pCins[playerid], pSkinIdx[playerid]));
        SetPlayerCameraPos(playerid, SPAWN_X, SPAWN_Y + 3.5, SPAWN_Z + 0.8);
        SetPlayerCameraLookAt(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z + 0.3);
        SkinDialogGoster(playerid);
        return 1;
    }
    if (pAsama[playerid] != 5) return 1;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    pIcBina[playerid] = -1;
    if (!pHudVar[playerid])
    {
        ResetPlayerMoney(playerid);
        GivePlayerMoney(playerid, pParaKayit[playerid]);
        HudOlustur(playerid);
        Arac_Yukle(playerid);
        new ad[MAX_PLAYER_NAME], s[100];
        RpAd(playerid, ad);
        format(s, sizeof s, "Hos geldin %s. Iyi roller!", ad);
        SendClientMessage(playerid, C_YESIL, s);
        if (!pPasaport[playerid]) SendClientMessage(playerid, C_SARI, "Pasaportun yok. Belediye'den pasaport alabilirsin.");
    }
    SetPlayerSkin(playerid, pDuty[playerid] ? ADMIN_SKIN : pSkin[playerid]);
    RenkAyarla(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    HesapKaydet(playerid);
    Arac_Kaldir(playerid);
    Galeri_Disconnect(playerid);
    pOtoAdmin[playerid] = false;
    pIcMulk[playerid] = -1;
    if (pDuty[playerid])
    {
        Delete3DTextLabel(pAdminLabel[playerid]);
        pDuty[playerid] = false;
    }
    if (pArac[playerid] > 0)
    {
        DestroyVehicle(pArac[playerid]);
        pArac[playerid] = 0;
    }
#if defined SESI_AKTIF
    if (pLStream[playerid])
    {
        SvDeleteStream(pLStream[playerid]);
        pLStream[playerid] = SV_NULL;
    }
#endif
    pAsama[playerid] = 0;
    pHudVar[playerid] = false;
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    Galeri_Death(playerid);
    return 1;
}

public OnPlayerPickUpPickup(playerid, pickupid)
{
    if (pAsama[playerid] != 5) return 1;
    if (GetTickCount() - pSonTP[playerid] < 1500) return 1;
    for (new i = 0; i < MAX_BINA; i++)
    {
        if (!bVar[i]) continue;
        if (pickupid == bPkEnt[i]) { BinaGir(playerid, i); return 1; }
        if (pickupid == bPkExit[i]) { BinaCik(playerid, i); return 1; }
        if (pickupid == bPkWard[i]) { GardropAc(playerid, i); return 1; }
        if (pickupid == bPkApp[i]) { AlimAc(playerid, i); return 1; }
    }
    Mulk_Pickup(playerid, pickupid);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    if (pAsama[playerid] != 5) return 0;
    new ad[MAX_PLAYER_NAME], t[100], s[160];
    RpAd(playerid, ad);
    strmid(t, text, 0, 90, sizeof t);
    format(s, sizeof s, "%s diyor ki: %s", ad, t);
    YakinMesaj(playerid, C_BEYAZ, s, 20.0);
    return 0;
}

// ============================================================
//                          DIALOGLAR
// ============================================================

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    switch (dialogid)
    {
        case D_KAYIT:
        {
            if (!response)
            {
                SetTimerEx("KickGec", 300, false, "i", playerid);
                return 1;
            }
            new len = strlen(inputtext);
            if (len < 4 || len > 24)
            {
                SendClientMessage(playerid, C_KIRMIZI, "Sifre 4-24 karakter olmali.");
                GirisDialog(playerid);
                return 1;
            }
            new nick[MAX_PLAYER_NAME], en[64], h[40], q[400], f[16];
            GetPlayerName(playerid, nick, sizeof nick);
            Esc(nick, en);
            new tuz = 1 + random(99999999);
            SifreHash(inputtext, tuz, h);
            format(q, sizeof q, "INSERT INTO hesaplar (nick,rpadi,tuz,hash,skin,para,admin,dep,rutbe,pasaport,cins) VALUES ('%s','','%d','%s',0,%d,0,0,0,0,0)",
                en, tuz, h, BASLANGIC_PARA);
            Sorgu(q);
            new DBResult:r = db_query(gDb, "SELECT last_insert_rowid()");
            if (_:r != 0)
            {
                db_get_field(r, 0, f, sizeof f);
                pDbId[playerid] = strval(f);
                db_free_result(r);
            }
            pAsama[playerid] = 2;
            CinsiyetDialog(playerid);
            return 1;
        }
        case D_GIRIS:
        {
            if (!response)
            {
                SetTimerEx("KickGec", 300, false, "i", playerid);
                return 1;
            }
            new h[40];
            SifreHash(inputtext, pTuz[playerid], h);
            if (strcmp(h, pHash[playerid]) != 0 || !strlen(inputtext))
            {
                pHata[playerid]++;
                if (pHata[playerid] >= 3)
                {
                    SendClientMessage(playerid, C_KIRMIZI, "3 kez yanlis sifre girdin, atildin.");
                    SetTimerEx("KickGec", 300, false, "i", playerid);
                    return 1;
                }
                SendClientMessage(playerid, C_KIRMIZI, "Yanlis sifre!");
                GirisDialog(playerid);
                return 1;
            }
            if (!HesapYukle(playerid))
            {
                SendClientMessage(playerid, C_KIRMIZI, "Hesap yuklenemedi.");
                SetTimerEx("KickGec", 300, false, "i", playerid);
                return 1;
            }
            // Karakter olusturma yarim kalmis
            if (!strlen(pRpAdi[playerid]))
            {
                pAsama[playerid] = 2;
                CinsiyetDialog(playerid);
                return 1;
            }
            // Rol ismini uygula
            new simdiki[MAX_PLAYER_NAME];
            GetPlayerName(playerid, simdiki, sizeof simdiki);
            if (strcmp(simdiki, pRpAdi[playerid], false) != 0) SetPlayerName(playerid, pRpAdi[playerid]);
            if (IsPlayerAdmin(playerid) && pAdmin[playerid] < 5) pAdmin[playerid] = 5;
            OtoAdminUygula(playerid);
            pAsama[playerid] = 5;
            SetSpawnInfo(playerid, 0, pSkin[playerid], SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);
            TogglePlayerSpectating(playerid, 0);
            return 1;
        }
        case D_CINSIYET:
        {
            if (!response)
            {
                CinsiyetDialog(playerid);
                return 1;
            }
            pCins[playerid] = listitem;
            pSkinIdx[playerid] = 0;
            pAsama[playerid] = 3;
            SetSpawnInfo(playerid, 0, CinsSkin(listitem, 0), SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);
            TogglePlayerSpectating(playerid, 0);
            return 1;
        }
        case D_SKIN:
        {
            if (response)
            {
                pSkin[playerid] = CinsSkin(pCins[playerid], pSkinIdx[playerid]);
                pAsama[playerid] = 4;
                IsimDialog(playerid);
            }
            else
            {
                pSkinIdx[playerid] = (pSkinIdx[playerid] + 1) % CINS_SKIN_SAYI;
                SetPlayerSkin(playerid, CinsSkin(pCins[playerid], pSkinIdx[playerid]));
                SkinDialogGoster(playerid);
            }
            return 1;
        }
        case D_ISIM:
        {
            if (!response)
            {
                IsimDialog(playerid);
                return 1;
            }
            if (!RpAdGecerli(inputtext))
            {
                SendClientMessage(playerid, C_KIRMIZI, "Gecersiz isim! Ornek: Ahmet_Yilmaz (sadece harf, arada tek _).");
                IsimDialog(playerid);
                return 1;
            }
            new e[64], q[300];
            Esc(inputtext, e);
            format(q, sizeof q, "SELECT id FROM hesaplar WHERE (rpadi='%s' COLLATE NOCASE OR nick='%s' COLLATE NOCASE) AND id<>%d", e, e, pDbId[playerid]);
            new DBResult:r = db_query(gDb, q);
            new var = 0;
            if (_:r != 0)
            {
                if (db_num_rows(r) > 0) var = 1;
                db_free_result(r);
            }
            if (var)
            {
                SendClientMessage(playerid, C_KIRMIZI, "Bu isim baska bir oyuncuda kayitli, baska bir isim sec.");
                IsimDialog(playerid);
                return 1;
            }
            new sonuc = SetPlayerName(playerid, inputtext);
            if (sonuc != 1)
            {
                SendClientMessage(playerid, C_KIRMIZI, "Bu isim kullanilamiyor, baska bir isim dene.");
                IsimDialog(playerid);
                return 1;
            }
            format(pRpAdi[playerid], MAX_PLAYER_NAME, "%s", inputtext);
            KarakterTamamla(playerid);
            return 1;
        }
        case D_GARDROP:
        {
            if (!response) return 1;
            new k = pGardBina[playerid];
            if (k < 0 || k >= MAX_BINA || !bVar[k]) return 1;
            new d = bDep[k];
            if (pDep[playerid] != d) return 1;
            if (listitem < DepSkinSay[d])
            {
                SetPlayerSkin(playerid, DepSkin[d][listitem]);
                SendClientMessage(playerid, C_YESIL, "Kurum uniformani giydin.");
            }
            else
            {
                SetPlayerSkin(playerid, pSkin[playerid]);
                SendClientMessage(playerid, C_YESIL, "Sivil kiyafetlerini giydin.");
            }
            return 1;
        }
        case D_ALIM:
        {
            if (!response) return 1;
            new k = pAlimBina[playerid];
            if (k < 0 || k >= MAX_BINA || !bVar[k]) return 1;
            new d = bDep[k];
            new s[100];
            // Belediye: 0 = pasaport, 1 = calisan ol. Diger kurumlar: 0 = basvur.
            if (d == DEP_BELEDIYE && listitem == 0)
            {
                if (pPasaport[playerid])
                {
                    SendClientMessage(playerid, C_GRI, "Zaten pasaportun var.");
                    return 1;
                }
                if (GetPlayerMoney(playerid) < PASAPORT_UCRET)
                {
                    format(s, sizeof s, "Yeterli paran yok. Pasaport ucreti $%d.", PASAPORT_UCRET);
                    SendClientMessage(playerid, C_KIRMIZI, s);
                    return 1;
                }
                GivePlayerMoney(playerid, -PASAPORT_UCRET);
                pPasaport[playerid] = 1;
                HesapKaydet(playerid);
                SendClientMessage(playerid, C_YESIL, "Pasaportunu aldin! Artik kurumlara basvurabilirsin.");
                return 1;
            }
            // Kuruma katilma
            if (!pPasaport[playerid])
            {
                SendClientMessage(playerid, C_KIRMIZI, "Once Belediye'den pasaport almalisin.");
                return 1;
            }
            if (pDep[playerid] != DEP_YOK)
            {
                SendClientMessage(playerid, C_KIRMIZI, "Zaten bir kurumdasin. Once /depayril yazmalisin.");
                return 1;
            }
            pDep[playerid] = d;
            pRutbe[playerid] = 1;
            RenkAyarla(playerid);
            HesapKaydet(playerid);
            format(s, sizeof s, "%s kurumuna katildin! Gardroptan uniformani giyebilirsin.", DepAdi[d]);
            SendClientMessage(playerid, C_YESIL, s);
            return 1;
        }
        case D_APANEL:
        {
            if (!response || !AdminKontrol(playerid, 1)) return 1;
            switch (listitem)
            {
                case 0:
                {
                    new s[1000], ad[MAX_PLAYER_NAME], t[80];
                    for (new i = 0; i < MAX_PLAYERS; i++)
                    {
                        if (!IsPlayerConnected(i) || pAsama[i] != 5) continue;
                        GetPlayerName(i, ad, sizeof ad);
                        format(t, sizeof t, "[%d] %s - %s - Ping %d\n", i, ad, DepAdi[pDep[i]], GetPlayerPing(i));
                        strcat(s, t);
                    }
                    ShowPlayerDialog(playerid, D_BILGI, DIALOG_STYLE_MSGBOX, "Online Oyuncular", s, "Tamam", "");
                }
                case 1:
                {
                    if (pAdmin[playerid] < 3) return YetkiYok(playerid);
                    ShowPlayerDialog(playerid, D_AP_HAVA, DIALOG_STYLE_INPUT, "Hava Durumu", "Hava ID gir (0-45), otomatik icin 'otomatik' yaz:", "Uygula", "Kapat");
                }
                case 2:
                {
                    if (pAdmin[playerid] < 3) return YetkiYok(playerid);
                    ShowPlayerDialog(playerid, D_AP_SAAT, DIALOG_STYLE_INPUT, "Saat", "Saat gir (0-23), gercek saat icin 'gercek' yaz:", "Uygula", "Kapat");
                }
                case 3:
                {
                    ShowPlayerDialog(playerid, D_AP_DUYURU, DIALOG_STYLE_INPUT, "Duyuru", "Tum sunucuya gonderilecek mesaji yaz:", "Gonder", "Kapat");
                }
                case 4:
                {
                    ShowPlayerDialog(playerid, D_BILGI, DIALOG_STYLE_MSGBOX, "Admin Komutlari",
                        "/duty  /a  /git  /getir  /kick  /hp  /zirh  /skin\n/duyuru  /apanel\n\nLvl3: /ban  /arac  /hava  /saat\nLvl4: /para  /depkur  /depnokta  /depsil  /depliste\n      /mulkekle  /mulksil  /mulkfiyat  /mulkliste\nLvl5: /adminyap  /deplider", "Tamam", "");
                }
                case 5:
                {
                    new s[600], t[80];
                    for (new i = 0; i < MAX_BINA; i++)
                    {
                        if (!bVar[i]) continue;
                        format(t, sizeof t, "[%d] %s - X:%.1f Y:%.1f\n", i, DepAdi[bDep[i]], bGiris[i][0], bGiris[i][1]);
                        strcat(s, t);
                    }
                    if (!strlen(s)) strcat(s, "Henuz hic bina kurulmamis. /depkur kullan.");
                    ShowPlayerDialog(playerid, D_BILGI, DIALOG_STYLE_MSGBOX, "Binalar", s, "Tamam", "");
                }
            }
            return 1;
        }
        case D_AP_HAVA:
        {
            if (!response || !AdminKontrol(playerid, 3)) return 1;
            if (!strcmp(inputtext, "otomatik", true))
            {
                gHavaOto = true;
                HavaDegis();
                SendClientMessage(playerid, C_YESIL, "Hava otomatik moda alindi.");
            }
            else
            {
                gHavaOto = false;
                gHava = strval(inputtext);
                SetWeather(gHava);
                SendClientMessage(playerid, C_YESIL, "Hava durumu degistirildi.");
            }
            return 1;
        }
        case D_AP_SAAT:
        {
            if (!response || !AdminKontrol(playerid, 3)) return 1;
            if (!strcmp(inputtext, "gercek", true)) gSaat = -1;
            else gSaat = strval(inputtext) % 24;
            SendClientMessage(playerid, C_YESIL, "Saat ayarlandi.");
            return 1;
        }
        case D_AP_DUYURU:
        {
            if (!response || !AdminKontrol(playerid, 2)) return 1;
            Duyuru(inputtext);
            return 1;
        }
    }
    if (Galeri_DlgResp(playerid, dialogid, response, listitem, inputtext)) return 1;
    if (Arac_DlgResp(playerid, dialogid, response, listitem)) return 1;
    if (Mulk_DlgResp(playerid, dialogid, response)) return 1;
    return 0;
}

// ============================================================
//                          KOMUTLAR
// ============================================================

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (pAsama[playerid] != 5)
    {
        SendClientMessage(playerid, C_GRI, "Once giris yapmalisin.");
        return 1;
    }

    new cmd[24], idx = 0;
    Param(cmdtext, idx, cmd);

    // ---------------- OYUNCU KOMUTLARI ----------------
    if (!strcmp(cmd, "/yardim", true))
    {
        ShowPlayerDialog(playerid, D_BILGI, DIALOG_STYLE_MSGBOX, "Komutlar",
            "/me [eylem]   /do [durum]   /b [ooc]   /s [bagir]\n/pasaport   /depayril   /r [telsiz mesaji]\n\nKurumlara katilmak icin Belediye'den pasaport al,\nsonra kurum binasindaki 'Alim' noktasina git.\nBinalara girmek icin yesil oklarin uzerine yuru.\n\nLider: /uyeat [id]   /rutbe [id] [1-4]\n\nGaleri/Arac: /galeri   /araclarim   /kilit   /parket\nMulk: /evim   /mulkkilit   /mulksat\n(Satilik evlerin onundeki yesil ev isaretine yuru)", "Tamam", "");
        return 1;
    }
    if (!strcmp(cmd, "/me", true))
    {
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /me [eylem]"), 1;
        RpAd(playerid, ad);
        format(s, sizeof s, "* %s %s", ad, t);
        YakinMesaj(playerid, C_MAVI, s, 20.0);
        return 1;
    }
    if (!strcmp(cmd, "/do", true))
    {
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /do [durum]"), 1;
        RpAd(playerid, ad);
        format(s, sizeof s, "* %s (( %s ))", t, ad);
        YakinMesaj(playerid, C_MAVI, s, 20.0);
        return 1;
    }
    if (!strcmp(cmd, "/b", true))
    {
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /b [mesaj]"), 1;
        GetPlayerName(playerid, ad, sizeof ad);
        format(s, sizeof s, "(( %s: %s ))", ad, t);
        YakinMesaj(playerid, C_GRI, s, 20.0);
        return 1;
    }
    if (!strcmp(cmd, "/s", true))
    {
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /s [mesaj]"), 1;
        RpAd(playerid, ad);
        format(s, sizeof s, "%s bagiriyor: %s!!", ad, t);
        YakinMesaj(playerid, C_BEYAZ, s, 45.0);
        return 1;
    }
    if (!strcmp(cmd, "/pasaport", true))
    {
        if (pPasaport[playerid]) SendClientMessage(playerid, C_YESIL, "Pasaportun var.");
        else SendClientMessage(playerid, C_KIRMIZI, "Pasaportun yok. Belediye'den alabilirsin.");
        return 1;
    }
    if (!strcmp(cmd, "/depayril", true))
    {
        if (pDep[playerid] == DEP_YOK) return SendClientMessage(playerid, C_GRI, "Zaten bir kurumda degilsin."), 1;
        pDep[playerid] = DEP_YOK;
        pRutbe[playerid] = 0;
        if (!pDuty[playerid]) SetPlayerSkin(playerid, pSkin[playerid]);
        RenkAyarla(playerid);
        HesapKaydet(playerid);
        SendClientMessage(playerid, C_YESIL, "Kurumdan ayrildin.");
        return 1;
    }
    if (!strcmp(cmd, "/r", true))
    {
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        if (pDep[playerid] == DEP_YOK) return SendClientMessage(playerid, C_GRI, "Bir kurumda degilsin."), 1;
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /r [mesaj]"), 1;
        RpAd(playerid, ad);
        format(s, sizeof s, "[%s Telsiz] %s: %s", DepAdi[pDep[playerid]], ad, t);
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pAsama[i] == 5 && pDep[i] == pDep[playerid]) SendClientMessage(i, DepRenk[pDep[playerid]], s);
        }
        return 1;
    }
    if (!strcmp(cmd, "/uyeat", true))
    {
        new a1[16], s[100];
        if (pRutbe[playerid] < 5) return SendClientMessage(playerid, C_GRI, "Sadece kurum lideri kullanabilir."), 1;
        Param(cmdtext, idx, a1);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID) return SendClientMessage(playerid, C_GRI, "Kullanim: /uyeat [id/isim]"), 1;
        if (pDep[t] != pDep[playerid] || t == playerid) return SendClientMessage(playerid, C_GRI, "Bu oyuncu kurumunda degil."), 1;
        pDep[t] = DEP_YOK;
        pRutbe[t] = 0;
        if (!pDuty[t]) SetPlayerSkin(t, pSkin[t]);
        RenkAyarla(t);
        HesapKaydet(t);
        SendClientMessage(t, C_KIRMIZI, "Kurumdan atildin.");
        format(s, sizeof s, "Oyuncu kurumdan atildi.");
        SendClientMessage(playerid, C_YESIL, s);
        return 1;
    }
    if (!strcmp(cmd, "/rutbe", true))
    {
        new a1[16], a2[8];
        if (pRutbe[playerid] < 5) return SendClientMessage(playerid, C_GRI, "Sadece kurum lideri kullanabilir."), 1;
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        new rb = strval(a2);
        if (t == INVALID_PLAYER_ID || rb < 1 || rb > 4) return SendClientMessage(playerid, C_GRI, "Kullanim: /rutbe [id] [1-4]"), 1;
        if (pDep[t] != pDep[playerid] || t == playerid) return SendClientMessage(playerid, C_GRI, "Bu oyuncu kurumunda degil."), 1;
        pRutbe[t] = rb;
        HesapKaydet(t);
        SendClientMessage(t, C_YESIL, "Rutben degistirildi.");
        SendClientMessage(playerid, C_YESIL, "Rutbe ayarlandi.");
        return 1;
    }

    // ---------------- ADMIN KOMUTLARI ----------------
    if (!strcmp(cmd, "/duty", true))
    {
        if (pAdmin[playerid] < 1) return YetkiYok(playerid);
        DutyDegistir(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/a", true))
    {
        if (pAdmin[playerid] < 1) return YetkiYok(playerid);
        new t[100], s[160], ad[MAX_PLAYER_NAME];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /a [mesaj]"), 1;
        GetPlayerName(playerid, ad, sizeof ad);
        format(s, sizeof s, "[ADMIN CHAT] %s (Lvl %d): %s", ad, pAdmin[playerid], t);
        AdminMesaj(C_ADMIN, s);
        return 1;
    }
    if (!strcmp(cmd, "/apanel", true))
    {
        if (!AdminKontrol(playerid, 1)) return 1;
        ShowPlayerDialog(playerid, D_APANEL, DIALOG_STYLE_LIST, "Admin Paneli",
            "Online Oyuncular\nHava Durumu Degistir\nSaat Degistir\nDuyuru Yap\nKomut Listesi\nBinalar", "Sec", "Kapat");
        return 1;
    }
    if (!strcmp(cmd, "/git", true))
    {
        if (!AdminKontrol(playerid, 1)) return 1;
        new a1[16];
        Param(cmdtext, idx, a1);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID) return SendClientMessage(playerid, C_GRI, "Kullanim: /git [id/isim]"), 1;
        new Float:x, Float:y, Float:z;
        GetPlayerPos(t, x, y, z);
        SetPlayerInterior(playerid, GetPlayerInterior(t));
        SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(t));
        SetPlayerPos(playerid, x + 1.0, y, z);
        pIcBina[playerid] = pIcBina[t];
        pSonTP[playerid] = GetTickCount();
        return 1;
    }
    if (!strcmp(cmd, "/getir", true))
    {
        if (!AdminKontrol(playerid, 1)) return 1;
        new a1[16];
        Param(cmdtext, idx, a1);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID) return SendClientMessage(playerid, C_GRI, "Kullanim: /getir [id/isim]"), 1;
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        SetPlayerInterior(t, GetPlayerInterior(playerid));
        SetPlayerVirtualWorld(t, GetPlayerVirtualWorld(playerid));
        SetPlayerPos(t, x + 1.0, y, z);
        pIcBina[t] = pIcBina[playerid];
        pSonTP[t] = GetTickCount();
        return 1;
    }
    if (!strcmp(cmd, "/kick", true))
    {
        if (!AdminKontrol(playerid, 1)) return 1;
        new a1[16], sebep[64], s[160], ad[MAX_PLAYER_NAME], tad[MAX_PLAYER_NAME];
        Param(cmdtext, idx, a1);
        Kalan(cmdtext, idx, sebep);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID || !strlen(sebep)) return SendClientMessage(playerid, C_GRI, "Kullanim: /kick [id] [sebep]"), 1;
        GetPlayerName(playerid, ad, sizeof ad);
        GetPlayerName(t, tad, sizeof tad);
        format(s, sizeof s, "[ADMIN] %s, %s adli oyuncuyu atti. Sebep: %s", ad, tad, sebep);
        SendClientMessageToAll(C_KIRMIZI, s);
        SetTimerEx("KickGec", 300, false, "i", t);
        return 1;
    }
    if (!strcmp(cmd, "/ban", true))
    {
        if (!AdminKontrol(playerid, 3)) return 1;
        new a1[16], sebep[64], s[160], ad[MAX_PLAYER_NAME], tad[MAX_PLAYER_NAME];
        Param(cmdtext, idx, a1);
        Kalan(cmdtext, idx, sebep);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID || !strlen(sebep)) return SendClientMessage(playerid, C_GRI, "Kullanim: /ban [id] [sebep]"), 1;
        GetPlayerName(playerid, ad, sizeof ad);
        GetPlayerName(t, tad, sizeof tad);
        format(s, sizeof s, "[ADMIN] %s, %s adli oyuncuyu yasakladi. Sebep: %s", ad, tad, sebep);
        SendClientMessageToAll(C_KIRMIZI, s);
        SetTimerEx("BanGec", 300, false, "i", t);
        return 1;
    }
    if (!strcmp(cmd, "/hp", true))
    {
        if (!AdminKontrol(playerid, 2)) return 1;
        new a1[16], a2[8];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID || !strlen(a2)) return SendClientMessage(playerid, C_GRI, "Kullanim: /hp [id] [0-100]"), 1;
        SetPlayerHealth(t, float(strval(a2)));
        SendClientMessage(playerid, C_YESIL, "Can ayarlandi.");
        return 1;
    }
    if (!strcmp(cmd, "/zirh", true))
    {
        if (!AdminKontrol(playerid, 2)) return 1;
        new a1[16], a2[8];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID || !strlen(a2)) return SendClientMessage(playerid, C_GRI, "Kullanim: /zirh [id] [0-100]"), 1;
        SetPlayerArmour(t, float(strval(a2)));
        SendClientMessage(playerid, C_YESIL, "Zirh ayarlandi.");
        return 1;
    }
    if (!strcmp(cmd, "/skin", true))
    {
        if (!AdminKontrol(playerid, 2)) return 1;
        new a1[16], a2[8];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        new sk = strval(a2);
        if (t == INVALID_PLAYER_ID || sk < 0 || sk > 311) return SendClientMessage(playerid, C_GRI, "Kullanim: /skin [id] [0-311]"), 1;
        SetPlayerSkin(t, sk);
        if (!pDuty[t]) pSkin[t] = sk;
        SendClientMessage(playerid, C_YESIL, "Skin degistirildi.");
        return 1;
    }
    if (!strcmp(cmd, "/para", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new a1[16], a2[12];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        if (t == INVALID_PLAYER_ID || !strlen(a2)) return SendClientMessage(playerid, C_GRI, "Kullanim: /para [id] [miktar]"), 1;
        GivePlayerMoney(t, strval(a2));
        SendClientMessage(playerid, C_YESIL, "Para verildi.");
        return 1;
    }
    if (!strcmp(cmd, "/arac", true))
    {
        if (!AdminKontrol(playerid, 3)) return 1;
        new a1[8];
        Param(cmdtext, idx, a1);
        new model = strval(a1);
        if (model < 400 || model > 611) return SendClientMessage(playerid, C_GRI, "Kullanim: /arac [400-611]"), 1;
        if (pArac[playerid] > 0) DestroyVehicle(pArac[playerid]);
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        pArac[playerid] = CreateVehicle(model, x + 2.0, y, z + 0.5, a, 0, 0, -1);
        LinkVehicleToInterior(pArac[playerid], GetPlayerInterior(playerid));
        SetVehicleVirtualWorld(pArac[playerid], GetPlayerVirtualWorld(playerid));
        PutPlayerInVehicle(playerid, pArac[playerid], 0);
        return 1;
    }
    if (!strcmp(cmd, "/adminyap", true))
    {
        if (!IsPlayerAdmin(playerid) && pAdmin[playerid] < 5) return YetkiYok(playerid);
        new a1[16], a2[4];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        new lv = strval(a2);
        if (t == INVALID_PLAYER_ID || lv < 0 || lv > 5) return SendClientMessage(playerid, C_GRI, "Kullanim: /adminyap [id] [0-5]"), 1;
        pAdmin[t] = lv;
        HesapKaydet(t);
        SendClientMessage(t, C_YESIL, "Admin seviyen degistirildi. /duty ile goreve baslayabilirsin.");
        SendClientMessage(playerid, C_YESIL, "Admin seviyesi ayarlandi.");
        return 1;
    }
    if (!strcmp(cmd, "/duyuru", true))
    {
        if (!AdminKontrol(playerid, 2)) return 1;
        new t[110];
        Kalan(cmdtext, idx, t);
        if (!strlen(t)) return SendClientMessage(playerid, C_GRI, "Kullanim: /duyuru [mesaj]"), 1;
        Duyuru(t);
        return 1;
    }
    if (!strcmp(cmd, "/hava", true))
    {
        if (!AdminKontrol(playerid, 3)) return 1;
        new a1[12];
        Param(cmdtext, idx, a1);
        if (!strlen(a1)) return SendClientMessage(playerid, C_GRI, "Kullanim: /hava [0-45] veya /hava otomatik"), 1;
        if (!strcmp(a1, "otomatik", true))
        {
            gHavaOto = true;
            HavaDegis();
            SendClientMessage(playerid, C_YESIL, "Hava otomatik moda alindi.");
        }
        else
        {
            gHavaOto = false;
            gHava = strval(a1);
            SetWeather(gHava);
            SendClientMessage(playerid, C_YESIL, "Hava degistirildi.");
        }
        return 1;
    }
    if (!strcmp(cmd, "/saat", true))
    {
        if (!AdminKontrol(playerid, 3)) return 1;
        new a1[12];
        Param(cmdtext, idx, a1);
        if (!strlen(a1)) return SendClientMessage(playerid, C_GRI, "Kullanim: /saat [0-23] veya /saat gercek"), 1;
        if (!strcmp(a1, "gercek", true)) gSaat = -1;
        else gSaat = strval(a1) % 24;
        SendClientMessage(playerid, C_YESIL, "Saat ayarlandi.");
        return 1;
    }

    // ---------------- BINA (DEPARTMAN) KOMUTLARI ----------------
    if (!strcmp(cmd, "/depkur", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new a1[4];
        Param(cmdtext, idx, a1);
        new d = strval(a1);
        if (d < 1 || d > 6)
        {
            SendClientMessage(playerid, C_GRI, "Kullanim: /depkur [1-6]");
            SendClientMessage(playerid, C_GRI, "1 Belediye, 2 Hastane, 3 Medya, 4 Ordu, 5 FBI, 6 Polis");
            return 1;
        }
        if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
        {
            SendClientMessage(playerid, C_GRI, "Bina girisi sadece disarida (interior 0) kurulabilir.");
            return 1;
        }
        new k = -1;
        for (new i = 0; i < MAX_BINA; i++)
        {
            if (!bVar[i]) { k = i; break; }
        }
        if (k == -1) return SendClientMessage(playerid, C_KIRMIZI, "Bina limiti doldu."), 1;

        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        new p = DepPreset[d];
        bVar[k] = true;
        bDep[k] = d;
        bPreset[k] = p;
        bGiris[k][0] = x; bGiris[k][1] = y; bGiris[k][2] = z;
        bGard[k][0] = PresetKonum[p][0] + 2.0; bGard[k][1] = PresetKonum[p][1]; bGard[k][2] = PresetKonum[p][2];
        bAlim[k][0] = PresetKonum[p][0]; bAlim[k][1] = PresetKonum[p][1] + 2.0; bAlim[k][2] = PresetKonum[p][2];

        new q[400], f[16];
        format(q, sizeof q, "INSERT INTO binalar (dep,preset,ex,ey,ez,wx,wy,wz,ax,ay,az) VALUES (%d,%d,%f,%f,%f,%f,%f,%f,%f,%f,%f)",
            d, p, x, y, z, bGard[k][0], bGard[k][1], bGard[k][2], bAlim[k][0], bAlim[k][1], bAlim[k][2]);
        Sorgu(q);
        new DBResult:r = db_query(gDb, "SELECT last_insert_rowid()");
        if (_:r != 0)
        {
            db_get_field(r, 0, f, sizeof f);
            bDb[k] = strval(f);
            db_free_result(r);
        }
        BinaKur(k);
        new s[100];
        format(s, sizeof s, "%s binasi kuruldu (No: %d). Iceri girip /depnokta ile noktalari ayarlayabilirsin.", DepAdi[d], k);
        SendClientMessage(playerid, C_YESIL, s);
        return 1;
    }
    if (!strcmp(cmd, "/depnokta", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new a1[12];
        Param(cmdtext, idx, a1);
        new k = pIcBina[playerid];
        if (k < 0 || !bVar[k]) return SendClientMessage(playerid, C_GRI, "Bu komut icin bir kurum binasinin icinde olmalisin."), 1;
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        if (!strcmp(a1, "giyinme", true))
        {
            bGard[k][0] = x; bGard[k][1] = y; bGard[k][2] = z;
        }
        else if (!strcmp(a1, "alim", true))
        {
            bAlim[k][0] = x; bAlim[k][1] = y; bAlim[k][2] = z;
        }
        else return SendClientMessage(playerid, C_GRI, "Kullanim: /depnokta [giyinme/alim]"), 1;
        BinaKaldir(k);
        BinaKur(k);
        BinaKaydet(k);
        SendClientMessage(playerid, C_YESIL, "Nokta bulundugun yere tasindi.");
        return 1;
    }
    if (!strcmp(cmd, "/depsil", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new k = pIcBina[playerid];
        if (k < 0)
        {
            for (new i = 0; i < MAX_BINA; i++)
            {
                if (bVar[i] && IsPlayerInRangeOfPoint(playerid, 3.0, bGiris[i][0], bGiris[i][1], bGiris[i][2])) { k = i; break; }
            }
        }
        if (k < 0 || !bVar[k]) return SendClientMessage(playerid, C_GRI, "Silinecek binanin girisine yakin ol veya binanin icinde ol."), 1;
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pIcBina[i] == k) BinaCik(i, k);
        }
        new q[80];
        format(q, sizeof q, "DELETE FROM binalar WHERE id=%d", bDb[k]);
        Sorgu(q);
        BinaKaldir(k);
        bVar[k] = false;
        SendClientMessage(playerid, C_YESIL, "Bina silindi.");
        return 1;
    }
    if (!strcmp(cmd, "/depliste", true))
    {
        if (!AdminKontrol(playerid, 4)) return 1;
        new s[100], say = 0;
        for (new i = 0; i < MAX_BINA; i++)
        {
            if (!bVar[i]) continue;
            format(s, sizeof s, "[%d] %s - X:%.1f Y:%.1f Z:%.1f", i, DepAdi[bDep[i]], bGiris[i][0], bGiris[i][1], bGiris[i][2]);
            SendClientMessage(playerid, C_BEYAZ, s);
            say++;
        }
        if (!say) SendClientMessage(playerid, C_GRI, "Henuz hic bina yok.");
        return 1;
    }
    if (!strcmp(cmd, "/deplider", true))
    {
        if (!AdminKontrol(playerid, 5)) return 1;
        new a1[16], a2[4];
        Param(cmdtext, idx, a1);
        Param(cmdtext, idx, a2);
        new t = HedefBul(a1);
        new d = strval(a2);
        if (t == INVALID_PLAYER_ID || d < 1 || d > 6) return SendClientMessage(playerid, C_GRI, "Kullanim: /deplider [id] [1-6]"), 1;
        pDep[t] = d;
        pRutbe[t] = 5;
        if (!pDuty[t]) RenkAyarla(t);
        HesapKaydet(t);
        new s[100];
        format(s, sizeof s, "%s kurumunun lideri yapildin.", DepAdi[d]);
        SendClientMessage(t, C_YESIL, s);
        SendClientMessage(playerid, C_YESIL, "Lider atandi.");
        return 1;
    }

    if (Galeri_Komut(playerid, cmdtext)) return 1;
    if (Arac_Komut(playerid, cmd)) return 1;
    if (Mulk_Komut(playerid, cmd, cmdtext, idx)) return 1;

    SendClientMessage(playerid, C_GRI, "Bilinmeyen komut. /yardim yazabilirsin.");
    return 1;
}

public OnPlayerStateChange(playerid, newstate, oldstate)
{
    if (pAsama[playerid] != 5) return 1;
    Arac_Durum(playerid, newstate);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    DisablePlayerCheckpoint(playerid);
    return 1;
}
