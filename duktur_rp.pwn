// ===================================================
//  DUKTUR RP - TURKIYE ROLEPLAY (SA-MP 0.3.7)
//  Derleme: Pawno ile bu dosyayi ac ve "Compile" de.
//  Cikan duktur_rp.amx dosyasini gamemodes klasorunde birak.
// ===================================================
#define MAX_PLAYERS 100
#include <a_samp>

// ===================================================
//  DUKTUR RP - AYARLAR VE GLOBAL DEGISKENLER
//  Koordinatlari buradan degistirebilirsin.
//  Oyun icinde /konum yazip bulundugun yerin koordinatini al.
// ===================================================

#define COL_BEYAZ   0xFFFFFFFF
#define COL_KIRMIZI 0xFF4444FF
#define COL_YESIL   0x33CC33FF
#define COL_SARI    0xFFFF00FF
#define COL_MAVI    0x3399FFFF
#define COL_MOR     0xC2A2DAFF
#define COL_TURUNCU 0xFFA500FF
#define COL_GRI     0xAAAAAAFF

// Dogus noktasi (Los Santos - Idlewood) = "Istanbul"
#define SPAWN_X 1958.33
#define SPAWN_Y -1743.0
#define SPAWN_Z 13.5

// Hastane (olunce burada uyanirsin)
#define HASTANE_X 1177.7
#define HASTANE_Y -1323.9
#define HASTANE_Z 14.1

// Arac galerisi (Grotti, Los Santos)
#define GAL_X 542.3
#define GAL_Y -1291.7
#define GAL_Z 17.2

// Pazar yeri (ticaret)
#define PAZAR_X 2495.0
#define PAZAR_Y -1687.0
#define PAZAR_Z 13.6

// Departmanlar
#define MAX_DEP      7
#define DEP_SIVIL    0
#define DEP_POLIS    1
#define DEP_FBI      2
#define DEP_ORDU     3
#define DEP_BELEDIYE 4
#define DEP_MEDYA    5
#define DEP_HASTANE  6

new DepAdi[][] = {"Sivil", "Polis", "FBI", "Ordu", "Belediye", "Medya", "Hastane"};
new RutbeAdi[][] = {"-", "Stajyer", "Personel", "Uzman", "Yonetici", "Lider"};
new DepRenk[] = {0xFFFFFFFF, 0x3366FFFF, 0x1E1E8CFF, 0x4B5320FF, 0xFFA500FF, 0xCC66FFFF, 0xFF6666FF};
new DepSkin[] = {0, 280, 286, 287, 240, 20, 274};

// Departman yerleri: oyunda admin seviye 5 /depkur ile belirler
new bool:DepAktif[MAX_DEP];
new Float:DepKonum[MAX_DEP][3];
new Float:DepAlim[MAX_DEP][3];
new DepPickup[MAX_DEP], DepAlimPickup[MAX_DEP];
new Text3D:DepYazi[MAX_DEP], Text3D:DepAlimYazi[MAX_DEP];

// Dialog ID'leri
enum
{
    DLG_NONE,
    DLG_APANEL,
    DLG_AP_HAVA,
    DLG_AP_SAAT,
    DLG_AP_DUYURU,
    DLG_AP_ARAC,
    DLG_AP_PARA,
    DLG_AP_CAN,
    DLG_AP_KICK,
    DLG_GIRIS,
    DLG_KAYIT,
    DLG_KSEC,
    DLG_KAD,
    DLG_KCINS,
    DLG_EV_MENU,
    DLG_EV_AL,
    DLG_EV_SAT,
    DLG_KATIL,
    DLG_KIYAFET,
    DLG_MARKET
};

// Oyuncu verileri
new pAdmin[MAX_PLAYERS];
new pDep[MAX_PLAYERS];
new pRutbe[MAX_PLAYERS];
new bool:pGorevde[MAX_PLAYERS];
new pSivilSkin[MAX_PLAYERS];
new pFrekans[MAX_PLAYERS];
new bool:pHapis[MAX_PLAYERS];
new bool:pRuhsat[MAX_PLAYERS];
new bool:pOldu[MAX_PLAYERS];
new bool:pIlkSpawn[MAX_PLAYERS];

// Hava / saat
new gHava = 10;
new gSaat = 12;
#define HAVA_YAGMUR 16
new Text:gSisTD;
new bool:gHavaElle = false;
#define DUTY_SKIN 165
new bool:pDuty[MAX_PLAYERS];
new pDutySkin[MAX_PLAYERS];
new Text3D:pDutyYazi[MAX_PLAYERS];
new bool:pSpec[MAX_PLAYERS];
new bool:pSpecDon[MAX_PLAYERS];
new Float:pSpecPos[MAX_PLAYERS][3];
new pSpecInt[MAX_PLAYERS], pSpecVW[MAX_PLAYERS], pSpecSkin[MAX_PLAYERS], pSpecEv[MAX_PLAYERS];
new bool:pSus[MAX_PLAYERS];
new pUyari[MAX_PLAYERS];

// Ev / mulk verileri
#define MAX_EV 200
enum eEvBilgi
{
    bool:eAktif,
    Float:eX,
    Float:eY,
    Float:eZ,
    eFiyat,
    eTip,
    eSahip[MAX_PLAYER_NAME],
    bool:eKilitli,
    ePickup,
    Text3D:eLabel
};
new Ev[MAX_EV][eEvBilgi];
new pEvIcinde[MAX_PLAYERS] = {-1, ...};

#define OTO_ADMIN_HESAP "Lebron123"
#define DEP_VW 2000
new bool:pPasaport[MAX_PLAYERS];
new pDepSkin[MAX_PLAYERS];
new DepKiyafetler[MAX_DEP][3] = {
    {0, 0, 0}, {280, 281, 284}, {286, 165, 163}, {287, 191, 179},
    {240, 147, 17}, {20, 188, 59}, {274, 275, 276}
};

// Satin alinan araclarin sahipleri
new gAracSahip[MAX_VEHICLES] = {-1, ...};

// ===================================================
//  DUKTUR RP - YARDIMCI FONKSIYONLAR
// ===================================================

stock Mesaj(playerid, color, const text[])
{
    return SendClientMessage(playerid, color, text);
}

stock IsAdmin(playerid, seviye = 1)
{
    return (pAdmin[playerid] >= seviye || IsPlayerAdmin(playerid));
}

stock YerelMesaj(playerid, Float:menzil, color, const text[])
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && IsPlayerInRangeOfPoint(i, menzil, x, y, z))
            SendClientMessage(i, color, text);
    }
    return 1;
}

stock Yakin(playerid, hedef, Float:menzil)
{
    if (!IsPlayerConnected(hedef)) return 0;
    new Float:x, Float:y, Float:z;
    GetPlayerPos(hedef, x, y, z);
    return IsPlayerInRangeOfPoint(playerid, menzil, x, y, z);
}

// "12 kalan yazi" -> a = 12, rest = "kalan yazi"
stock Ayristir(const s[], &a, rest[], restsize)
{
    new i = 0, len = strlen(s), bool:neg = false;
    a = 0;
    rest[0] = 0;
    while (i < len && s[i] == ' ') i++;
    if (i >= len) return 0;
    if (s[i] == '-')
    {
        neg = true;
        i++;
    }
    if (i >= len || s[i] < '0' || s[i] > '9') return 0;
    while (i < len && s[i] >= '0' && s[i] <= '9')
    {
        a = a * 10 + (s[i] - '0');
        i++;
    }
    if (neg) a = -a;
    while (i < len && s[i] == ' ') i++;
    strmid(rest, s, i, len, restsize);
    return 1;
}

// 450000 -> "450.000 TL"
stock ParaYaz(deger, out[], size)
{
    new tmp[16], n, i, j = 0;
    valstr(tmp, deger);
    n = strlen(tmp);
    out[0] = 0;
    for (i = 0; i < n && j < size - 6; i++)
    {
        if (i > 0 && (n - i) % 3 == 0)
        {
            out[j] = '.';
            j++;
        }
        out[j] = tmp[i];
        j++;
    }
    out[j] = ' ';
    j++;
    out[j] = 'T';
    j++;
    out[j] = 'L';
    j++;
    out[j] = 0;
    return 1;
}

// yagmurda hafif karanlik sis perdesi
stock SisGuncelle(playerid)
{
    if (gHava == HAVA_YAGMUR) TextDrawShowForPlayer(playerid, gSisTD);
    else TextDrawHideForPlayer(playerid, gSisTD);
    return 1;
}

stock HavaUygula(weather, hour)
{
    gHava = weather;
    gSaat = hour;
    SetWeather(weather);
    SetWorldTime(hour);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i))
        {
            SetPlayerWeather(i, weather);
            SetPlayerTime(i, hour, 0);
            SisGuncelle(i);
        }
    }
    return 1;
}

// ===================================================
//  DUKTUR RP - HESAP / GIRIS / KAYIT / KARAKTER SISTEMI
//  - Hesap = oyuna girdigin SA-MP takma adi (nick)
//  - Her hesapta 3 karakter slotu var (Ad_Soyad formatinda)
//  - Veriler scriptfiles/hesaplar ve scriptfiles/karakterler icine kaydedilir
// ===================================================

#define SKIN_ERKEK 7
#define SKIN_KADIN 13

new bool:pKarHazir[MAX_PLAYERS];
new bool:pDlgGosterildi[MAX_PLAYERS];
new pHesap[MAX_PLAYERS][MAX_PLAYER_NAME];
new pSifreHash[MAX_PLAYERS][20];
new pKar[MAX_PLAYERS][3][MAX_PLAYER_NAME];
new pKarSlot[MAX_PLAYERS];
new pKarAd[MAX_PLAYERS][MAX_PLAYER_NAME];
new pYeniAd[MAX_PLAYERS][MAX_PLAYER_NAME];
new pDeneme[MAX_PLAYERS];
new pYuklePara[MAX_PLAYERS];
new pKarSkin[MAX_PLAYERS];
new Float:pKarPos[MAX_PLAYERS][4];

// ---------- Dosya yardimcilari ----------
stock GuvenliAd(const ad[], out[], size)
{
    new i;
    for (i = 0; ad[i] != 0 && i < size - 1; i++)
    {
        new c = ad[i];
        if ((c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_') out[i] = c;
        else out[i] = '_';
    }
    out[i] = 0;
    return 1;
}

stock HesapYol(const nick[], out[], size)
{
    new g[MAX_PLAYER_NAME];
    GuvenliAd(nick, g, sizeof(g));
    format(out, size, "hesaplar/%s.ini", g);
    return 1;
}

// dosyadan "anahtar=deger" satirini okur
stock DosyaAnahtar(const dosya[], const anahtar[], out[], size)
{
    out[0] = 0;
    new File:f = fopen(dosya, io_read);
    if (!f) return 0;
    new line[128], klen = strlen(anahtar), bulundu = 0;
    while (fread(f, line))
    {
        if (!strcmp(line, anahtar, false, klen) && line[klen] == '=')
        {
            strmid(out, line, klen + 1, strlen(line), size);
            new l = strlen(out);
            while (l > 0 && (out[l - 1] == '\n' || out[l - 1] == '\r'))
            {
                out[l - 1] = 0;
                l--;
            }
            bulundu = 1;
            break;
        }
    }
    fclose(f);
    return bulundu;
}

stock DosyaInt(const dosya[], const anahtar[], def)
{
    new v[32];
    if (!DosyaAnahtar(dosya, anahtar, v, sizeof(v))) return def;
    return strval(v);
}

stock Float:DosyaFloat(const dosya[], const anahtar[], Float:def)
{
    new v[32];
    if (!DosyaAnahtar(dosya, anahtar, v, sizeof(v))) return def;
    return floatstr(v);
}

// Basit tuzlu hash (not: guclu bir hash degildir, ileride plugin ile degistir)
stock SifreHash(const sifre[], out[], size)
{
    new tuz[128], h1 = 5381, h2 = 52711;
    format(tuz, sizeof(tuz), "DukturRP#Tuz2026:%s:%d", sifre, strlen(sifre));
    for (new r = 0; r < 3; r++)
    {
        for (new i = 0; tuz[i] != 0; i++)
        {
            h1 = ((h1 << 5) + h1) ^ tuz[i];
            h2 = ((h2 << 7) - h2 + tuz[i]) ^ (h1 >> 5);
        }
    }
    format(out, size, "%08x%08x", h1, h2);
    return 1;
}

// Ad_Soyad kontrolu: tek alt cizgi, her parca buyuk harfle baslar, sadece harf
stock AdGecerli(const ad[])
{
    new len = strlen(ad), alt = -1;
    if (len < 5 || len > 22) return 0;
    for (new i = 0; i < len; i++)
    {
        new c = ad[i];
        if (c == '_')
        {
            if (alt != -1 || i == 0 || i == len - 1) return 0;
            alt = i;
        }
        else if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))) return 0;
    }
    if (alt < 2 || len - alt - 1 < 2) return 0;
    if (ad[0] < 'A' || ad[0] > 'Z' || ad[alt + 1] < 'A' || ad[alt + 1] > 'Z') return 0;
    for (new i = 0; i < len; i++)
    {
        if (i == 0 || i == alt || i == alt + 1) continue;
        if (ad[i] < 'a' || ad[i] > 'z') return 0;
    }
    return 1;
}

// ---------- Hesap ----------
stock HesapVarMi(playerid)
{
    new yol[64];
    HesapYol(pHesap[playerid], yol, sizeof(yol));
    return fexist(yol);
}

stock HesapYukle(playerid)
{
    new yol[64], key[8];
    HesapYol(pHesap[playerid], yol, sizeof(yol));
    DosyaAnahtar(yol, "sifre", pSifreHash[playerid], 20);
    pAdmin[playerid] = DosyaInt(yol, "admin", 0);
    for (new i = 0; i < 3; i++)
    {
        format(key, sizeof(key), "k%d", i + 1);
        if (!DosyaAnahtar(yol, key, pKar[playerid][i], MAX_PLAYER_NAME) || !strlen(pKar[playerid][i]))
            format(pKar[playerid][i], MAX_PLAYER_NAME, "-");
    }
    return 1;
}

stock HesapKaydet(playerid)
{
    if (!strlen(pSifreHash[playerid])) return 0;
    new yol[64], line[96];
    HesapYol(pHesap[playerid], yol, sizeof(yol));
    new File:f = fopen(yol, io_write);
    if (!f) return 0;
    format(line, sizeof(line), "sifre=%s\n", pSifreHash[playerid]);
    fwrite(f, line);
    format(line, sizeof(line), "admin=%d\n", pAdmin[playerid]);
    fwrite(f, line);
    for (new i = 0; i < 3; i++)
    {
        format(line, sizeof(line), "k%d=%s\n", i + 1, pKar[playerid][i]);
        fwrite(f, line);
    }
    fclose(f);
    return 1;
}

stock OtoAdmin(playerid)
{
    if (strcmp(pHesap[playerid], OTO_ADMIN_HESAP, true) != 0) return 0;
    pAdmin[playerid] = 5;
    HesapKaydet(playerid);
    Mesaj(playerid, COL_YESIL, "En ust admin yetkisi (5) verildi. Panel: /apanel");
    return 1;
}

// ---------- Karakter ----------
stock KarakterYukle(playerid, const ad[])
{
    new yol[64], sahip[MAX_PLAYER_NAME];
    format(yol, sizeof(yol), "karakterler/%s.ini", ad);
    if (!fexist(yol)) return 0;
    DosyaAnahtar(yol, "hesap", sahip, sizeof(sahip));
    if (strcmp(sahip, pHesap[playerid], false) != 0) return 0;
    format(pKarAd[playerid], MAX_PLAYER_NAME, "%s", ad);
    pYuklePara[playerid] = DosyaInt(yol, "para", 50000);
    pDep[playerid] = DosyaInt(yol, "dep", 0);
    if (DosyaInt(yol, "depv", 1) < 2)
    {
        if (pDep[playerid] == 4) pDep[playerid] = DEP_HASTANE;
        else if (pDep[playerid] > 4) pDep[playerid]--;
    }
    if (pDep[playerid] < 0 || pDep[playerid] >= MAX_DEP) pDep[playerid] = 0;
    pRutbe[playerid] = DosyaInt(yol, "rutbe", 0);
    pKarSkin[playerid] = DosyaInt(yol, "skin", SKIN_ERKEK);
    pRuhsat[playerid] = (DosyaInt(yol, "ruhsat", 0) == 1);
    pPasaport[playerid] = (DosyaInt(yol, "pasaport", 0) == 1);
    pDepSkin[playerid] = DosyaInt(yol, "depskin", 0);
    pKarPos[playerid][0] = DosyaFloat(yol, "x", SPAWN_X);
    pKarPos[playerid][1] = DosyaFloat(yol, "y", SPAWN_Y);
    pKarPos[playerid][2] = DosyaFloat(yol, "z", SPAWN_Z);
    pKarPos[playerid][3] = DosyaFloat(yol, "a", 0.0);
    return 1;
}

stock KarakterKaydet(playerid)
{
    if (!pKarHazir[playerid] || !pIlkSpawn[playerid]) return 0;
    new yol[64], line[96], Float:x, Float:y, Float:z, Float:a, skin, r = 0;
    format(yol, sizeof(yol), "karakterler/%s.ini", pKarAd[playerid]);
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);
    new ev = pEvIcinde[playerid];
    if (ev != -1 && !pHapis[playerid])
    {
        // evdeyken cikarsa kapinin onunde dogar
        x = Ev[ev][eX];
        y = Ev[ev][eY];
        z = Ev[ev][eZ];
    }
    else if (!pHapis[playerid] && GetPlayerVirtualWorld(playerid) > DEP_VW && GetPlayerVirtualWorld(playerid) < DEP_VW + MAX_DEP)
    {
        new d = GetPlayerVirtualWorld(playerid) - DEP_VW;
        if (DepAktif[d])
        {
            x = DepKonum[d][0];
            y = DepKonum[d][1];
            z = DepKonum[d][2];
        }
        else
        {
            x = SPAWN_X;
            y = SPAWN_Y;
            z = SPAWN_Z;
        }
    }
    else if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || pHapis[playerid])
    {
        x = SPAWN_X;
        y = SPAWN_Y;
        z = SPAWN_Z;
        a = 0.0;
    }
    if (pSpec[playerid] || pSpecDon[playerid])
    {
        x = pSpecPos[playerid][0];
        y = pSpecPos[playerid][1];
        z = pSpecPos[playerid][2];
        if (pSpecInt[playerid] != 0 || pSpecVW[playerid] != 0)
        {
            x = SPAWN_X;
            y = SPAWN_Y;
            z = SPAWN_Z;
        }
    }
    if (pDuty[playerid]) skin = pDutySkin[playerid];
    else if (pSpec[playerid] || pSpecDon[playerid]) skin = pGorevde[playerid] ? pSivilSkin[playerid] : pSpecSkin[playerid];
    else if (pGorevde[playerid]) skin = pSivilSkin[playerid];
    else skin = GetPlayerSkin(playerid);
    if (pRuhsat[playerid]) r = 1;
    new File:f = fopen(yol, io_write);
    if (!f) return 0;
    format(line, sizeof(line), "hesap=%s\n", pHesap[playerid]);
    fwrite(f, line);
    format(line, sizeof(line), "para=%d\n", GetPlayerMoney(playerid));
    fwrite(f, line);
    format(line, sizeof(line), "dep=%d\n", pDep[playerid]);
    fwrite(f, line);
    format(line, sizeof(line), "rutbe=%d\n", pRutbe[playerid]);
    fwrite(f, line);
    format(line, sizeof(line), "skin=%d\n", skin);
    fwrite(f, line);
    format(line, sizeof(line), "ruhsat=%d\n", r);
    fwrite(f, line);
    format(line, sizeof(line), "x=%.3f\ny=%.3f\nz=%.3f\na=%.1f\n", x, y, z, a);
    fwrite(f, line);
    fwrite(f, "depv=2\n");
    format(line, sizeof(line), "pasaport=%d\ndepskin=%d\n", pPasaport[playerid] ? 1 : 0, pDepSkin[playerid]);
    fwrite(f, line);
    fclose(f);
    return 1;
}

stock KarakterBaslat(playerid)
{
    new msg[96];
    pKarHazir[playerid] = true;
    pIlkSpawn[playerid] = false;
    SetSpawnInfo(playerid, 0, pKarSkin[playerid], pKarPos[playerid][0], pKarPos[playerid][1], pKarPos[playerid][2], pKarPos[playerid][3], 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    format(msg, sizeof(msg), "%s oyuna katildi.", pKarAd[playerid]);
    SendClientMessageToAll(COL_SARI, msg);
    return 1;
}

stock KarakterOlustur(playerid, skin)
{
    new yol[64];
    format(yol, sizeof(yol), "karakterler/%s.ini", pYeniAd[playerid]);
    if (fexist(yol)) return 0;
    format(pKarAd[playerid], MAX_PLAYER_NAME, "%s", pYeniAd[playerid]);
    format(pKar[playerid][pKarSlot[playerid]], MAX_PLAYER_NAME, "%s", pYeniAd[playerid]);
    pYuklePara[playerid] = 50000;
    pDep[playerid] = DEP_SIVIL;
    pRutbe[playerid] = 0;
    pRuhsat[playerid] = false;
    pPasaport[playerid] = false;
    pDepSkin[playerid] = 0;
    pKarSkin[playerid] = skin;
    pKarPos[playerid][0] = SPAWN_X;
    pKarPos[playerid][1] = SPAWN_Y;
    pKarPos[playerid][2] = SPAWN_Z;
    pKarPos[playerid][3] = 0.0;
    // ilk kayit: dosyayi olustur
    new File:f = fopen(yol, io_write);
    if (!f) return 0;
    new line[96];
    fwrite(f, "depv=2\n");
    format(line, sizeof(line), "hesap=%s\npara=50000\ndep=0\nrutbe=0\nskin=%d\nruhsat=0\n", pHesap[playerid], skin);
    fwrite(f, line);
    format(line, sizeof(line), "x=%.3f\ny=%.3f\nz=%.3f\na=0.0\n", SPAWN_X, SPAWN_Y, SPAWN_Z);
    fwrite(f, line);
    fclose(f);
    HesapKaydet(playerid);
    return 1;
}

// ---------- Dialoglar ----------
stock GirisDialog(playerid, const hata[])
{
    new msg[200];
    format(msg, sizeof(msg), "Hesap: %s\n%s\nSifreni gir:", pHesap[playerid], hata);
    ShowPlayerDialog(playerid, DLG_GIRIS, DIALOG_STYLE_PASSWORD, "Duktur RP - Giris", msg, "Giris", "Cikis");
    return 1;
}

stock KayitDialog(playerid, const hata[])
{
    new msg[240];
    format(msg, sizeof(msg), "Duktur RP'ye hos geldin!\nHesap: %s\n%s\nYeni bir sifre belirle (en az 4 karakter):", pHesap[playerid], hata);
    ShowPlayerDialog(playerid, DLG_KAYIT, DIALOG_STYLE_PASSWORD, "Duktur RP - Kayit", msg, "Kayit Ol", "Cikis");
    return 1;
}

stock KarakterMenu(playerid)
{
    new str[256], line[64];
    str[0] = 0;
    for (new i = 0; i < 3; i++)
    {
        if (strcmp(pKar[playerid][i], "-") != 0) format(line, sizeof(line), "[%d] %s\n", i + 1, pKar[playerid][i]);
        else format(line, sizeof(line), "[%d] Bos slot - Yeni karakter olustur\n", i + 1);
        strcat(str, line);
    }
    ShowPlayerDialog(playerid, DLG_KSEC, DIALOG_STYLE_LIST, "Duktur RP - Karakter Sec", str, "Sec", "Cikis");
    return 1;
}

stock AdDialog(playerid, const hata[])
{
    new msg[300];
    format(msg, sizeof(msg), "Karakter adini gir. Format: Ad_Soyad (ornek: Ahmet_Yilmaz)\nTurkce karakter (s, g, i...) kullanma, harf ve tek alt cizgi.\n%s", hata);
    ShowPlayerDialog(playerid, DLG_KAD, DIALOG_STYLE_INPUT, "Duktur RP - Karakter Adi", msg, "Devam", "Geri");
    return 1;
}

stock HesapBasla(playerid)
{
    GetPlayerName(playerid, pHesap[playerid], MAX_PLAYER_NAME);
    pDeneme[playerid] = 0;
    pSifreHash[playerid][0] = 0;
    if (HesapVarMi(playerid))
    {
        HesapYukle(playerid);
        GirisDialog(playerid, "");
    }
    else KayitDialog(playerid, "");
    return 1;
}

stock HesapSifirla(playerid)
{
    pKarHazir[playerid] = false;
    pDlgGosterildi[playerid] = false;
    pSifreHash[playerid][0] = 0;
    pKarAd[playerid][0] = 0;
    pYuklePara[playerid] = 50000;
    return 1;
}

stock HesapDialog(playerid, dialogid, response, listitem, const inputtext[])
{
    switch (dialogid)
    {
        case DLG_GIRIS:
        {
            if (!response)
            {
                Kick(playerid);
                return 1;
            }
            new h[20];
            SifreHash(inputtext, h, sizeof(h));
            if (!strcmp(h, pSifreHash[playerid]) && strlen(pSifreHash[playerid]) > 0)
            {
                Mesaj(playerid, COL_YESIL, "Giris basarili.");
                OtoAdmin(playerid);
                KarakterMenu(playerid);
            }
            else
            {
                pDeneme[playerid]++;
                if (pDeneme[playerid] >= 3)
                {
                    Mesaj(playerid, COL_KIRMIZI, "3 yanlis deneme. Sunucudan atildin.");
                    Kick(playerid);
                }
                else GirisDialog(playerid, "Yanlis sifre!");
            }
            return 1;
        }
        case DLG_KAYIT:
        {
            if (!response)
            {
                Kick(playerid);
                return 1;
            }
            if (strlen(inputtext) < 4 || strlen(inputtext) > 30)
            {
                KayitDialog(playerid, "Sifre 4-30 karakter olmali!");
                return 1;
            }
            SifreHash(inputtext, pSifreHash[playerid], 20);
            for (new i = 0; i < 3; i++) format(pKar[playerid][i], MAX_PLAYER_NAME, "-");
            pAdmin[playerid] = 0;
            HesapKaydet(playerid);
            Mesaj(playerid, COL_YESIL, "Hesabin olusturuldu. Sifreni unutma!");
            OtoAdmin(playerid);
            KarakterMenu(playerid);
            return 1;
        }
        case DLG_KSEC:
        {
            if (!response)
            {
                Kick(playerid);
                return 1;
            }
            pKarSlot[playerid] = listitem;
            if (strcmp(pKar[playerid][listitem], "-") != 0)
            {
                new ad[MAX_PLAYER_NAME];
                format(ad, sizeof(ad), "%s", pKar[playerid][listitem]);
                if (SetPlayerName(playerid, ad) < 0)
                {
                    Mesaj(playerid, COL_KIRMIZI, "Bu karakter su an oyunda.");
                    KarakterMenu(playerid);
                    return 1;
                }
                if (!KarakterYukle(playerid, ad))
                {
                    Mesaj(playerid, COL_KIRMIZI, "Karakter yuklenemedi.");
                    KarakterMenu(playerid);
                    return 1;
                }
                KarakterBaslat(playerid);
            }
            else AdDialog(playerid, "");
            return 1;
        }
        case DLG_KAD:
        {
            if (!response)
            {
                KarakterMenu(playerid);
                return 1;
            }
            if (!AdGecerli(inputtext))
            {
                AdDialog(playerid, "GECERSIZ AD! Ornek: Ahmet_Yilmaz");
                return 1;
            }
            new yol[64];
            format(yol, sizeof(yol), "karakterler/%s.ini", inputtext);
            if (fexist(yol))
            {
                AdDialog(playerid, "Bu isim zaten alinmis!");
                return 1;
            }
            format(pYeniAd[playerid], MAX_PLAYER_NAME, "%s", inputtext);
            ShowPlayerDialog(playerid, DLG_KCINS, DIALOG_STYLE_LIST, "Duktur RP - Cinsiyet", "Erkek\nKadin", "Olustur", "Geri");
            return 1;
        }
        case DLG_KCINS:
        {
            if (!response)
            {
                AdDialog(playerid, "");
                return 1;
            }
            new skin = SKIN_ERKEK;
            if (listitem == 1) skin = SKIN_KADIN;
            if (SetPlayerName(playerid, pYeniAd[playerid]) < 0)
            {
                AdDialog(playerid, "Bu isim su an kullanimda!");
                return 1;
            }
            if (!KarakterOlustur(playerid, skin))
            {
                Mesaj(playerid, COL_KIRMIZI, "Karakter olusturulamadi (scriptfiles/karakterler klasoru var mi?).");
                KarakterMenu(playerid);
                return 1;
            }
            KarakterBaslat(playerid);
            return 1;
        }
    }
    return 0;
}

// ===================================================
//  DUKTUR RP - DEPARTMANLAR
//  Polis, FBI, Ordu, Belediye, Medya
//  Gorev sistemi, telsiz, kelepce, hapis, maas...
// ===================================================

forward HapisBitir(playerid);
forward MaasVer();

stock DepDosya(d, out[], size)
{
    format(out, size, "dep_%d.ini", d);
    return 1;
}

stock DepGorselSil(d)
{
    if (!DepAktif[d]) return 0;
    DestroyPickup(DepPickup[d]);
    DestroyPickup(DepAlimPickup[d]);
    Delete3DTextLabel(DepYazi[d]);
    Delete3DTextLabel(DepAlimYazi[d]);
    return 1;
}

stock DepGorselYap(d)
{
    new t[96];
    DepPickup[d] = CreatePickup(1239, 1, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2], 0);
    format(t, sizeof(t), "%s Binasi\nIceri girmek icin /gir", DepAdi[d]);
    DepYazi[d] = Create3DTextLabel(t, DepRenk[d], DepKonum[d][0], DepKonum[d][1], DepKonum[d][2] + 0.8, 25.0, 0, 0);
    DepAlimPickup[d] = CreatePickup(1210, 1, DepAlim[d][0], DepAlim[d][1], DepAlim[d][2], 0);
    format(t, sizeof(t), "%s ALIM NOKTASI\nPasaport gerekli\n/katil", DepAdi[d]);
    DepAlimYazi[d] = Create3DTextLabel(t, COL_SARI, DepAlim[d][0], DepAlim[d][1], DepAlim[d][2] + 0.6, 20.0, 0, 0);
    return 1;
}

stock DepKaydet(d)
{
    new yol[24], line[128];
    DepDosya(d, yol, sizeof(yol));
    new File:f = fopen(yol, io_write);
    if (!f) return 0;
    format(line, sizeof(line), "x=%.3f\ny=%.3f\nz=%.3f\n", DepKonum[d][0], DepKonum[d][1], DepKonum[d][2]);
    fwrite(f, line);
    format(line, sizeof(line), "ax=%.3f\nay=%.3f\naz=%.3f\n", DepAlim[d][0], DepAlim[d][1], DepAlim[d][2]);
    fwrite(f, line);
    fclose(f);
    return 1;
}

stock DepKurulum()
{
    new yol[24];
    for (new d = 1; d < MAX_DEP; d++)
    {
        DepAktif[d] = false;
        DepDosya(d, yol, sizeof(yol));
        if (!fexist(yol)) continue;
        DepKonum[d][0] = DosyaFloat(yol, "x", 0.0);
        DepKonum[d][1] = DosyaFloat(yol, "y", 0.0);
        DepKonum[d][2] = DosyaFloat(yol, "z", 0.0);
        DepAlim[d][0] = DosyaFloat(yol, "ax", DepKonum[d][0] + 2.0);
        DepAlim[d][1] = DosyaFloat(yol, "ay", DepKonum[d][1]);
        DepAlim[d][2] = DosyaFloat(yol, "az", DepKonum[d][2]);
        DepGorselYap(d);
        DepAktif[d] = true;
    }
    return 1;
}

stock GorevdeKanun(playerid)
{
    return (pGorevde[playerid] && (pDep[playerid] == DEP_POLIS || pDep[playerid] == DEP_FBI || pDep[playerid] == DEP_ORDU));
}

stock GorevdeDep(playerid, dep)
{
    return (pGorevde[playerid] && pDep[playerid] == dep);
}

stock DepMesajGonder(dep, color, const text[])
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && pDep[i] == dep && pGorevde[i])
            SendClientMessage(i, color, text);
    }
    return 1;
}

stock GorevSilah(playerid)
{
    ResetPlayerWeapons(playerid);
    switch (pDep[playerid])
    {
        case DEP_POLIS:
        {
            GivePlayerWeapon(playerid, 3, 1);
            GivePlayerWeapon(playerid, 24, 100);
            GivePlayerWeapon(playerid, 25, 60);
            SetPlayerArmour(playerid, 100.0);
        }
        case DEP_FBI:
        {
            GivePlayerWeapon(playerid, 24, 150);
            GivePlayerWeapon(playerid, 29, 300);
            GivePlayerWeapon(playerid, 31, 300);
            SetPlayerArmour(playerid, 100.0);
        }
        case DEP_ORDU:
        {
            GivePlayerWeapon(playerid, 24, 100);
            GivePlayerWeapon(playerid, 30, 500);
            GivePlayerWeapon(playerid, 31, 500);
            GivePlayerWeapon(playerid, 16, 5);
            SetPlayerArmour(playerid, 100.0);
        }
        case DEP_HASTANE:
        {
            SetPlayerHealth(playerid, 100.0);
        }
        case DEP_MEDYA:
        {
            GivePlayerWeapon(playerid, 43, 100);
        }
    }
    return 1;
}

stock DepKiyafet(playerid)
{
    new d = pDep[playerid];
    for (new i = 0; i < 3; i++)
    {
        if (pDepSkin[playerid] == DepKiyafetler[d][i] && d != DEP_SIVIL) return pDepSkin[playerid];
    }
    return DepSkin[d];
}

stock GorevToggle(playerid)
{
    new msg[96];
    if (pDuty[playerid]) return Mesaj(playerid, COL_KIRMIZI, "Once admin gorevinden cik: /duty");
    if (pDep[playerid] == DEP_SIVIL)
    {
        Mesaj(playerid, COL_KIRMIZI, "Bir departmana uye degilsin.");
        return 1;
    }
    if (!pGorevde[playerid])
    {
        pGorevde[playerid] = true;
        pSivilSkin[playerid] = GetPlayerSkin(playerid);
        SetPlayerSkin(playerid, DepKiyafet(playerid));
        SetPlayerColor(playerid, DepRenk[pDep[playerid]]);
        GorevSilah(playerid);
        format(msg, sizeof(msg), "%s mesaisi basladi. Rutben: %s", DepAdi[pDep[playerid]], RutbeAdi[pRutbe[playerid]]);
        Mesaj(playerid, DepRenk[pDep[playerid]], msg);
    }
    else
    {
        pGorevde[playerid] = false;
        SetPlayerSkin(playerid, pSivilSkin[playerid]);
        SetPlayerColor(playerid, COL_BEYAZ);
        ResetPlayerWeapons(playerid);
        SetPlayerArmour(playerid, 0.0);
        Mesaj(playerid, COL_GRI, "Mesai bitti. Iyi dinlenmeler.");
    }
    return 1;
}

public HapisBitir(playerid)
{
    if (!IsPlayerConnected(playerid) || !pHapis[playerid]) return 0;
    pHapis[playerid] = false;
    SetPlayerInterior(playerid, 0);
    if (DepAktif[DEP_POLIS]) SetPlayerPos(playerid, DepKonum[DEP_POLIS][0], DepKonum[DEP_POLIS][1], DepKonum[DEP_POLIS][2]);
    else SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
    SetPlayerVirtualWorld(playerid, 0);
    Mesaj(playerid, COL_YESIL, "Cezan bitti, serbest birakildin.");
    return 1;
}

public MaasVer()
{
    new msg[96], tutar;
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i)) continue;
        if (pGorevde[i])
        {
            tutar = 1500 + pRutbe[i] * 1000;
            format(msg, sizeof(msg), "MAAS: %s maasin yatti: %d TL", DepAdi[pDep[i]], tutar);
        }
        else
        {
            tutar = 500;
            format(msg, sizeof(msg), "Belediye sosyal yardimi yatti: %d TL", tutar);
        }
        GivePlayerMoney(i, tutar);
        Mesaj(i, COL_YESIL, msg);
    }
    return 1;
}

stock DepKomut(playerid, const cmd[], const param[])
{
    new name[MAX_PLAYER_NAME], msg[144], hedef, rest[96];
    GetPlayerName(playerid, name, sizeof(name));

    if (!strcmp(cmd, "/gorev", true))
    {
        GorevToggle(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/dep", true))
    {
        format(msg, sizeof(msg), "Departman: %s | Rutbe: %s", DepAdi[pDep[playerid]], RutbeAdi[pRutbe[playerid]]);
        Mesaj(playerid, COL_MAVI, msg);
        return 1;
    }
    if (!strcmp(cmd, "/deptata", true))
    {
        if (!IsAdmin(playerid, 2))
        {
            Mesaj(playerid, COL_KIRMIZI, "Yetkin yok.");
            return 1;
        }
        new dep, rt, rest2[16];
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !IsPlayerConnected(hedef) || !Ayristir(rest, dep, rest2, sizeof(rest2)))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /deptata [id] [dep 0-6] [rutbe 1-5]");
            Mesaj(playerid, COL_GRI, "0 Sivil 1 Polis 2 FBI 3 Ordu 4 Belediye 5 Medya 6 Hastane");
            return 1;
        }
        rt = strval(rest2);
        if (rt < 1) rt = 1;
        if (dep < 0 || dep >= MAX_DEP || rt > 5)
        {
            Mesaj(playerid, COL_KIRMIZI, "Gecersiz departman veya rutbe.");
            return 1;
        }
        pDep[hedef] = dep;
        pRutbe[hedef] = rt;
        if (dep == DEP_SIVIL && pGorevde[hedef]) GorevToggle(hedef);
        format(msg, sizeof(msg), "%s artik %s - %s.", "Oyuncu", DepAdi[dep], RutbeAdi[rt]);
        Mesaj(playerid, COL_YESIL, msg);
        format(msg, sizeof(msg), "Yeni departmanin: %s | Rutben: %s. /gorev ile mesai baslat.", DepAdi[dep], RutbeAdi[rt]);
        Mesaj(hedef, COL_YESIL, msg);
        return 1;
    }

    // ---------- TELSIZ ----------
    if (!strcmp(cmd, "/r", true))
    {
        if (!pGorevde[playerid])
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde degilsin. /gorev");
            return 1;
        }
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /r [mesaj]");
            return 1;
        }
        format(msg, sizeof(msg), "[TELSIZ] %s %s: %s", RutbeAdi[pRutbe[playerid]], name, param);
        DepMesajGonder(pDep[playerid], DepRenk[pDep[playerid]], msg);
        return 1;
    }
    if (!strcmp(cmd, "/d", true))
    {
        if (!pGorevde[playerid])
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde degilsin. /gorev");
            return 1;
        }
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /d [mesaj]");
            return 1;
        }
        format(msg, sizeof(msg), "[DEVLET] %s %s: %s", DepAdi[pDep[playerid]], name, param);
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pGorevde[i]) SendClientMessage(i, 0xFF9900FF, msg);
        }
        return 1;
    }
    if (!strcmp(cmd, "/frekans", true))
    {
        new f = strval(param);
        if (f < 0 || f > 999)
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /frekans [0-999] (0 = telsizi kapat)");
            return 1;
        }
        pFrekans[playerid] = f;
        if (f == 0) Mesaj(playerid, COL_GRI, "Telsiz kapatildi.");
        else
        {
            format(msg, sizeof(msg), "Telsiz frekansi: %d. Konusmak icin /t [mesaj]", f);
            Mesaj(playerid, COL_MAVI, msg);
        }
        return 1;
    }
    if (!strcmp(cmd, "/t", true))
    {
        if (pFrekans[playerid] == 0)
        {
            Mesaj(playerid, COL_KIRMIZI, "Telsizin kapali. /frekans [no]");
            return 1;
        }
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /t [mesaj]");
            return 1;
        }
        format(msg, sizeof(msg), "[FRK %d] %s: %s", pFrekans[playerid], name, param);
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i) && pFrekans[i] == pFrekans[playerid]) SendClientMessage(i, 0x66CCFFFF, msg);
        }
        return 1;
    }

    // ---------- KANUN KUVVETLERI (Polis / FBI / Ordu) ----------
    if (!strcmp(cmd, "/kelepce", true) || !strcmp(cmd, "/kelepcecoz", true))
    {
        if (!GorevdeKanun(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Bu komut icin gorevde Polis/FBI/Ordu olmalisin.");
            return 1;
        }
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Yakin(playerid, hedef, 4.0) || hedef == playerid)
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /kelepce [id] veya /kelepcecoz [id] (yakinda olmali)");
            return 1;
        }
        if (!strcmp(cmd, "/kelepce", true))
        {
            SetPlayerSpecialAction(hedef, SPECIAL_ACTION_CUFFED);
            Mesaj(hedef, COL_KIRMIZI, "Kelepcelendin!");
            Mesaj(playerid, COL_YESIL, "Oyuncu kelepcelendi.");
        }
        else
        {
            SetPlayerSpecialAction(hedef, SPECIAL_ACTION_NONE);
            Mesaj(hedef, COL_YESIL, "Kelepcen cozuldu.");
            Mesaj(playerid, COL_YESIL, "Kelepce cozuldu.");
        }
        return 1;
    }
    if (!strcmp(cmd, "/hapis", true))
    {
        if (!GorevdeKanun(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Bu komut icin gorevde Polis/FBI/Ordu olmalisin.");
            return 1;
        }
        new dk;
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Yakin(playerid, hedef, 6.0) || hedef == playerid)
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /hapis [id] [dakika 1-30] (yakinda olmali)");
            return 1;
        }
        dk = strval(rest);
        if (dk < 1 || dk > 30)
        {
            Mesaj(playerid, COL_KIRMIZI, "Sure 1-30 dakika arasi olmali.");
            return 1;
        }
        pHapis[hedef] = true;
        SetPlayerSpecialAction(hedef, SPECIAL_ACTION_NONE);
        pEvIcinde[hedef] = -1;
        SetPlayerVirtualWorld(hedef, 0);
        SetPlayerInterior(hedef, 6);
        SetPlayerPos(hedef, 264.6, 77.5, 1001.0);
        SetTimerEx("HapisBitir", dk * 60000, false, "i", hedef);
        format(msg, sizeof(msg), "%d dakika hapse atildin.", dk);
        Mesaj(hedef, COL_KIRMIZI, msg);
        Mesaj(playerid, COL_YESIL, "Oyuncu hapse atildi.");
        return 1;
    }
    if (!strcmp(cmd, "/ara", true))
    {
        if (!GorevdeKanun(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Bu komut icin gorevde Polis/FBI/Ordu olmalisin.");
            return 1;
        }
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Yakin(playerid, hedef, 4.0))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /ara [id] (yakinda olmali)");
            return 1;
        }
        Mesaj(playerid, COL_MAVI, "--- ARAMA SONUCU ---");
        new w, ammo, wn[32], say = 0;
        for (new s = 0; s < 13; s++)
        {
            GetPlayerWeaponData(hedef, s, w, ammo);
            if (w > 0 && ammo > 0)
            {
                GetWeaponName(w, wn, sizeof(wn));
                format(msg, sizeof(msg), "- %s (%d mermi)", wn, ammo);
                Mesaj(playerid, COL_BEYAZ, msg);
                say++;
            }
        }
        if (say == 0) Mesaj(playerid, COL_BEYAZ, "Silah bulunamadi.");
        return 1;
    }
    if (!strcmp(cmd, "/techizat", true))
    {
        if (!GorevdeKanun(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde Polis/FBI/Ordu olmalisin.");
            return 1;
        }
        GorevSilah(playerid);
        Mesaj(playerid, COL_YESIL, "Techizat yenilendi.");
        return 1;
    }

    // ---------- HASTANE ----------
    if (!strcmp(cmd, "/tedavi", true))
    {
        if (!GorevdeDep(playerid, DEP_HASTANE))
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde hastane personeli olmalisin.");
            return 1;
        }
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Yakin(playerid, hedef, 4.0))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /tedavi [id] (yakinda olmali)");
            return 1;
        }
        SetPlayerHealth(hedef, 100.0);
        GivePlayerMoney(playerid, 300);
        Mesaj(hedef, COL_YESIL, "Tedavi edildin.");
        Mesaj(playerid, COL_YESIL, "Hasta tedavi edildi. +300 TL");
        return 1;
    }

    // ---------- BELEDIYE ----------
    if (!strcmp(cmd, "/ruhsat", true))
    {
        if (!GorevdeDep(playerid, DEP_BELEDIYE))
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde belediye personeli olmalisin.");
            return 1;
        }
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Yakin(playerid, hedef, 4.0))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /ruhsat [id] (yakinda olmali)");
            return 1;
        }
        pRuhsat[hedef] = true;
        Mesaj(hedef, COL_YESIL, "Surucu belgen (ehliyet) verildi.");
        Mesaj(playerid, COL_YESIL, "Ehliyet verildi.");
        return 1;
    }
    if (!strcmp(cmd, "/ehliyet", true))
    {
        if (pRuhsat[playerid])
        {
            Mesaj(playerid, COL_MAVI, "Zaten ehliyetin var.");
            return 1;
        }
        if (GetPlayerVirtualWorld(playerid) != DEP_VW + DEP_BELEDIYE
            && !(DepAktif[DEP_BELEDIYE] && IsPlayerInRangeOfPoint(playerid, 40.0, DepKonum[DEP_BELEDIYE][0], DepKonum[DEP_BELEDIYE][1], DepKonum[DEP_BELEDIYE][2])))
        {
            Mesaj(playerid, COL_KIRMIZI, "Belediye binasinin yaninda olmalisin.");
            return 1;
        }
        if (GetPlayerMoney(playerid) < 5000)
        {
            Mesaj(playerid, COL_KIRMIZI, "Ehliyet 5.000 TL. Paran yetmiyor.");
            return 1;
        }
        GivePlayerMoney(playerid, -5000);
        pRuhsat[playerid] = true;
        Mesaj(playerid, COL_YESIL, "Ehliyet aldin! (-5.000 TL)");
        return 1;
    }
    if (!strcmp(cmd, "/duyuru", true))
    {
        if (!GorevdeDep(playerid, DEP_BELEDIYE) || pRutbe[playerid] < 3)
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde belediye (rutbe 3+) olmalisin.");
            return 1;
        }
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /duyuru [mesaj]");
            return 1;
        }
        format(msg, sizeof(msg), "[BELEDIYE DUYURU] %s", param);
        SendClientMessageToAll(COL_TURUNCU, msg);
        return 1;
    }

    // ---------- MEDYA ----------
    if (!strcmp(cmd, "/haber", true))
    {
        if (!GorevdeDep(playerid, DEP_MEDYA))
        {
            Mesaj(playerid, COL_KIRMIZI, "Gorevde medya personeli olmalisin.");
            return 1;
        }
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /haber [metin]");
            return 1;
        }
        format(msg, sizeof(msg), "[DUKTUR HABER] %s: %s", name, param);
        SendClientMessageToAll(0xCC66FFFF, msg);
        return 1;
    }
    return 0;
}

// ===================================================
//  DUKTUR RP - TICARET SISTEMI
//  /sat  /kabul  /red  /paraver
// ===================================================

new tSatici[MAX_PLAYERS];
new tSilah[MAX_PLAYERS];
new tFiyat[MAX_PLAYERS];

stock TicaretSifirla(playerid)
{
    tSatici[playerid] = INVALID_PLAYER_ID;
    tSilah[playerid] = 0;
    tFiyat[playerid] = 0;
    return 1;
}

stock TicaretKurulum()
{
    CreatePickup(1239, 1, PAZAR_X, PAZAR_Y, PAZAR_Z, 0);
    Create3DTextLabel("PAZAR YERI\nOyuncu ticareti: /sat /paraver", 0x66FF66FF, PAZAR_X, PAZAR_Y, PAZAR_Z + 0.8, 25.0, 0, 0);
    return 1;
}

stock SilahMermi(playerid, silah)
{
    new w, a;
    for (new s = 0; s < 13; s++)
    {
        GetPlayerWeaponData(playerid, s, w, a);
        if (w == silah && a > 0) return a;
    }
    return 0;
}

stock SilahSil(playerid, silah)
{
    new w[13], a[13];
    for (new s = 0; s < 13; s++) GetPlayerWeaponData(playerid, s, w[s], a[s]);
    ResetPlayerWeapons(playerid);
    for (new s = 0; s < 13; s++)
    {
        if (w[s] > 0 && w[s] != silah && a[s] > 0) GivePlayerWeapon(playerid, w[s], a[s]);
    }
    return 1;
}

stock TicaretKomut(playerid, const cmd[], const param[])
{
    new hedef, rest[96], msg[144], wn[32];

    if (!strcmp(cmd, "/sat", true))
    {
        new silah, rest2[32], fiyat;
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !Ayristir(rest, silah, rest2, sizeof(rest2)))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /sat [oyuncu id] [silah id] [fiyat TL]");
            return 1;
        }
        fiyat = strval(rest2);
        if (!Yakin(playerid, hedef, 5.0) || hedef == playerid)
        {
            Mesaj(playerid, COL_KIRMIZI, "Alici yakinda olmali.");
            return 1;
        }
        if (SilahMermi(playerid, silah) == 0)
        {
            Mesaj(playerid, COL_KIRMIZI, "Bu silah sende yok.");
            return 1;
        }
        if (fiyat < 1 || fiyat > 10000000)
        {
            Mesaj(playerid, COL_KIRMIZI, "Fiyat 1 - 10.000.000 TL arasi olmali.");
            return 1;
        }
        tSatici[hedef] = playerid;
        tSilah[hedef] = silah;
        tFiyat[hedef] = fiyat;
        GetWeaponName(silah, wn, sizeof(wn));
        format(msg, sizeof(msg), "Sana %s teklifi: %d TL. /kabul veya /red", wn, fiyat);
        Mesaj(hedef, COL_SARI, msg);
        Mesaj(playerid, COL_YESIL, "Teklif gonderildi.");
        return 1;
    }
    if (!strcmp(cmd, "/kabul", true))
    {
        new satici = tSatici[playerid];
        if (satici == INVALID_PLAYER_ID || !IsPlayerConnected(satici))
        {
            Mesaj(playerid, COL_KIRMIZI, "Bekleyen teklif yok.");
            return 1;
        }
        new mermi = SilahMermi(satici, tSilah[playerid]);
        if (!Yakin(playerid, satici, 8.0) || mermi == 0)
        {
            Mesaj(playerid, COL_KIRMIZI, "Satici uzakta veya silah artik onda degil.");
            TicaretSifirla(playerid);
            return 1;
        }
        if (GetPlayerMoney(playerid) < tFiyat[playerid])
        {
            Mesaj(playerid, COL_KIRMIZI, "Yeterli paran yok.");
            return 1;
        }
        GivePlayerMoney(playerid, -tFiyat[playerid]);
        GivePlayerMoney(satici, tFiyat[playerid]);
        SilahSil(satici, tSilah[playerid]);
        GivePlayerWeapon(playerid, tSilah[playerid], mermi);
        Mesaj(playerid, COL_YESIL, "Alisveris tamamlandi.");
        Mesaj(satici, COL_YESIL, "Satis tamamlandi.");
        TicaretSifirla(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/red", true))
    {
        if (tSatici[playerid] == INVALID_PLAYER_ID)
        {
            Mesaj(playerid, COL_KIRMIZI, "Bekleyen teklif yok.");
            return 1;
        }
        if (IsPlayerConnected(tSatici[playerid])) Mesaj(tSatici[playerid], COL_KIRMIZI, "Teklifin reddedildi.");
        TicaretSifirla(playerid);
        Mesaj(playerid, COL_GRI, "Teklif reddedildi.");
        return 1;
    }
    if (!strcmp(cmd, "/paraver", true))
    {
        if (!Ayristir(param, hedef, rest, sizeof(rest)))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /paraver [id] [miktar]");
            return 1;
        }
        new miktar = strval(rest);
        if (!Yakin(playerid, hedef, 5.0) || hedef == playerid)
        {
            Mesaj(playerid, COL_KIRMIZI, "Oyuncu yakinda olmali.");
            return 1;
        }
        if (miktar < 1 || GetPlayerMoney(playerid) < miktar)
        {
            Mesaj(playerid, COL_KIRMIZI, "Gecersiz miktar veya yeterli paran yok.");
            return 1;
        }
        GivePlayerMoney(playerid, -miktar);
        GivePlayerMoney(hedef, miktar);
        format(msg, sizeof(msg), "%d TL gonderdin.", miktar);
        Mesaj(playerid, COL_YESIL, msg);
        format(msg, sizeof(msg), "%d TL aldin.", miktar);
        Mesaj(hedef, COL_YESIL, msg);
        return 1;
    }
    return 0;
}

// ===================================================
//  DUKTUR RP - ADMIN PANELI
//  /apanel ile dialog menusu acilir.
//  Admin vermek icin RCON girisi: /rcon login [sifre]  sonra /adminver [id] [seviye 1-5]
// ===================================================

stock ApanelAc(playerid)
{
    ShowPlayerDialog(playerid, DLG_APANEL, DIALOG_STYLE_LIST, "Duktur RP - Admin Paneli",
        "Oyuncu Listesi\nHava Durumu\nSaat Ayarla\nDuyuru Yap\nArac Olustur\nPara Ver (Sev.3)\nCan ve Zirh Doldur\nKick At (Sev.2)\nAraci Tamir Et",
        "Sec", "Kapat");
    return 1;
}

stock OyuncuListesi(playerid)
{
    new str[900], line[64], name[MAX_PLAYER_NAME];
    str[0] = 0;
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i)) continue;
        GetPlayerName(i, name, sizeof(name));
        format(line, sizeof(line), "[%d] %s - %s\n", i, name, DepAdi[pDep[i]]);
        if (strlen(str) + strlen(line) < sizeof(str) - 2) strcat(str, line);
    }
    ShowPlayerDialog(playerid, DLG_NONE, DIALOG_STYLE_MSGBOX, "Oyuncu Listesi", str, "Tamam", "");
    return 1;
}

stock AdminDialog(playerid, dialogid, response, listitem, const inputtext[])
{
    new hedef, rest[64];
    switch (dialogid)
    {
        case DLG_APANEL:
        {
            if (!response || !IsAdmin(playerid)) return 1;
            switch (listitem)
            {
                case 0:
                {
                    OyuncuListesi(playerid);
                }
                case 1:
                {
                    ShowPlayerDialog(playerid, DLG_AP_HAVA, DIALOG_STYLE_LIST, "Hava Durumu",
                        "Normal\nYaz (Sicak)\nKis (Sisli)\nYagmur\nKum Firtinasi", "Uygula", "Geri");
                }
                case 2:
                {
                    ShowPlayerDialog(playerid, DLG_AP_SAAT, DIALOG_STYLE_INPUT, "Saat", "Saat gir (0-23):", "Uygula", "Geri");
                }
                case 3:
                {
                    ShowPlayerDialog(playerid, DLG_AP_DUYURU, DIALOG_STYLE_INPUT, "Duyuru", "Duyuru metni:", "Yayinla", "Geri");
                }
                case 4:
                {
                    ShowPlayerDialog(playerid, DLG_AP_ARAC, DIALOG_STYLE_INPUT, "Arac Olustur", "Model ID (400-611):", "Olustur", "Geri");
                }
                case 5:
                {
                    if (!IsAdmin(playerid, 3)) return Mesaj(playerid, COL_KIRMIZI, "Seviye 3 gerekli.");
                    ShowPlayerDialog(playerid, DLG_AP_PARA, DIALOG_STYLE_INPUT, "Para Ver", "Format: [oyuncu id] [miktar]", "Ver", "Geri");
                }
                case 6:
                {
                    ShowPlayerDialog(playerid, DLG_AP_CAN, DIALOG_STYLE_INPUT, "Can ve Zirh", "Oyuncu ID (kendin icin senin id):", "Doldur", "Geri");
                }
                case 7:
                {
                    if (!IsAdmin(playerid, 2)) return Mesaj(playerid, COL_KIRMIZI, "Seviye 2 gerekli.");
                    ShowPlayerDialog(playerid, DLG_AP_KICK, DIALOG_STYLE_INPUT, "Kick", "Oyuncu ID:", "At", "Geri");
                }
                case 8:
                {
                    if (!IsPlayerInAnyVehicle(playerid)) return Mesaj(playerid, COL_KIRMIZI, "Arabada degilsin.");
                    RepairVehicle(GetPlayerVehicleID(playerid));
                    Mesaj(playerid, COL_YESIL, "Arac tamir edildi.");
                }
            }
            return 1;
        }
        case DLG_AP_HAVA:
        {
            if (!response) return ApanelAc(playerid);
            switch (listitem)
            {
                case 0: { HavaUygula(10, 12); }
                case 1: { HavaUygula(11, 14); }
                case 2: { HavaUygula(9, 9); }
                case 3: { HavaUygula(HAVA_YAGMUR, 12); }
                case 4: { HavaUygula(19, 15); }
            }
            gHavaElle = (listitem != 0);
            SendClientMessageToAll(COL_SARI, "Hava durumu degisti!");
            return 1;
        }
        case DLG_AP_SAAT:
        {
            if (!response) return ApanelAc(playerid);
            new s = strval(inputtext);
            if (s < 0 || s > 23) return Mesaj(playerid, COL_KIRMIZI, "Saat 0-23 arasi olmali.");
            HavaUygula(gHava, s);
            return 1;
        }
        case DLG_AP_DUYURU:
        {
            if (!response) return ApanelAc(playerid);
            if (!strlen(inputtext)) return 1;
            new msg[144];
            format(msg, sizeof(msg), "[ADMIN DUYURU] %s", inputtext);
            SendClientMessageToAll(COL_KIRMIZI, msg);
            return 1;
        }
        case DLG_AP_ARAC:
        {
            if (!response) return ApanelAc(playerid);
            new model = strval(inputtext);
            if (model < 400 || model > 611) return Mesaj(playerid, COL_KIRMIZI, "Model 400-611 arasi olmali.");
            new Float:x, Float:y, Float:z, Float:a;
            GetPlayerPos(playerid, x, y, z);
            GetPlayerFacingAngle(playerid, a);
            new v = CreateVehicle(model, x + 3.0, y, z + 0.5, a, -1, -1, -1);
            PutPlayerInVehicle(playerid, v, 0);
            return 1;
        }
        case DLG_AP_PARA:
        {
            if (!response) return ApanelAc(playerid);
            if (!IsAdmin(playerid, 3)) return 1;
            if (!Ayristir(inputtext, hedef, rest, sizeof(rest)) || !IsPlayerConnected(hedef))
                return Mesaj(playerid, COL_KIRMIZI, "Format: [id] [miktar]");
            GivePlayerMoney(hedef, strval(rest));
            Mesaj(playerid, COL_YESIL, "Para verildi.");
            return 1;
        }
        case DLG_AP_CAN:
        {
            if (!response) return ApanelAc(playerid);
            hedef = strval(inputtext);
            if (!IsPlayerConnected(hedef)) return Mesaj(playerid, COL_KIRMIZI, "Oyuncu yok.");
            SetPlayerHealth(hedef, 100.0);
            SetPlayerArmour(hedef, 100.0);
            Mesaj(playerid, COL_YESIL, "Can ve zirh dolduruldu.");
            return 1;
        }
        case DLG_AP_KICK:
        {
            if (!response) return ApanelAc(playerid);
            if (!IsAdmin(playerid, 2)) return 1;
            hedef = strval(inputtext);
            if (!IsPlayerConnected(hedef)) return Mesaj(playerid, COL_KIRMIZI, "Oyuncu yok.");
            Kick(hedef);
            return 1;
        }
    }
    return 0;
}

stock AdminKomut(playerid, const cmd[], const param[])
{
    new hedef, rest[32], msg[144];

    if (!strcmp(cmd, "/apanel", true))
    {
        if (!IsAdmin(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Yetkin yok.");
            return 1;
        }
        ApanelAc(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/adminver", true))
    {
        if (!IsPlayerAdmin(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Sadece RCON admini kullanabilir (/rcon login sifre).");
            return 1;
        }
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !IsPlayerConnected(hedef))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /adminver [id] [seviye 1-5]");
            return 1;
        }
        new sev = strval(rest);
        if (sev < 1) sev = 1;
        if (sev > 5) sev = 5;
        pAdmin[hedef] = sev;
        HesapKaydet(hedef);
        format(msg, sizeof(msg), "Admin seviyen: %d. /apanel ile paneli ac.", sev);
        Mesaj(hedef, COL_YESIL, msg);
        Mesaj(playerid, COL_YESIL, "Admin verildi.");
        return 1;
    }
    if (!strcmp(cmd, "/konum", true))
    {
        if (!IsAdmin(playerid)) return 0;
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        format(msg, sizeof(msg), "X: %.2f  Y: %.2f  Z: %.2f  Aci: %.1f  Interior: %d", x, y, z, a, GetPlayerInterior(playerid));
        Mesaj(playerid, COL_MAVI, msg);
        return 1;
    }
    if (!strcmp(cmd, "/tp", true) || !strcmp(cmd, "/getir", true))
    {
        if (!IsAdmin(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Yetkin yok.");
            return 1;
        }
        hedef = strval(param);
        if (!IsPlayerConnected(hedef))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /tp [id] veya /getir [id]");
            return 1;
        }
        new Float:x, Float:y, Float:z;
        if (!strcmp(cmd, "/tp", true))
        {
            GetPlayerPos(hedef, x, y, z);
            pEvIcinde[playerid] = pEvIcinde[hedef];
            SetPlayerInterior(playerid, GetPlayerInterior(hedef));
            SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(hedef));
            SetPlayerPos(playerid, x + 1.0, y, z);
        }
        else
        {
            GetPlayerPos(playerid, x, y, z);
            pEvIcinde[hedef] = pEvIcinde[playerid];
            SetPlayerInterior(hedef, GetPlayerInterior(playerid));
            SetPlayerVirtualWorld(hedef, GetPlayerVirtualWorld(playerid));
            SetPlayerPos(hedef, x + 1.0, y, z);
        }
        return 1;
    }
    return 0;
}

// ===================================================
//  DUKTUR RP - ARAC GALERISI (dokunmatik arayuz)
//  Kucuk arayuz boyutu: GAL_YAZI_X / GAL_YAZI_Y degerlerinden ayarlanir.
//  Tum tuslar ekranda gorunur: kategoriler, arac kartlari, kamera,
//  renk, geri don, favori, filtre, test surusu, satin al, karsilastir.
// ===================================================

#define MAX_KATALOG 80
#define GAL_YAZI_X  0.15
#define GAL_YAZI_Y  0.80
#define GAL_KATEGORI 12
#define GAL_FAVORI   11
#define GAL_KART     5

forward GalZaman(playerid);
forward TestBitir(playerid);

enum E_KAT { kModel, kFiyat, kKat, kAd[14] }

new Katalog[][E_KAT] = {
    // 0 SPOR
    {560, 450000, 0, "Sultan"},
    {562, 500000, 0, "Elegy"},
    {559, 480000, 0, "Jester"},
    {565, 420000, 0, "Flash"},
    {558, 430000, 0, "Uranus"},
    {587, 440000, 0, "Euros"},
    {589, 250000, 0, "Club"},
    // 1 SUPER
    {411, 1500000, 1, "Infernus"},
    {415, 1200000, 1, "Cheetah"},
    {451, 1400000, 1, "Turismo"},
    {541, 1100000, 1, "Bullet"},
    {429, 750000, 1, "Banshee"},
    {480, 600000, 1, "Comet"},
    {506, 900000, 1, "Super GT"},
    // 2 KASLI
    {402, 650000, 2, "Buffalo"},
    {475, 380000, 2, "Sabre"},
    {603, 400000, 2, "Phoenix"},
    {434, 550000, 2, "Hotknife"},
    {439, 250000, 2, "Stallion"},
    {545, 300000, 2, "Hustler"},
    // 3 SEDAN
    {426, 150000, 3, "Premier"},
    {405, 180000, 3, "Sentinel"},
    {421, 200000, 3, "Washington"},
    {546, 140000, 3, "Intruder"},
    {547, 130000, 3, "Primo"},
    {566, 160000, 3, "Tahoma"},
    {551, 190000, 3, "Merit"},
    // 4 SUV
    {579, 420000, 4, "Huntley"},
    {400, 300000, 4, "Landstalker"},
    {489, 250000, 4, "Rancher"},
    {500, 240000, 4, "Mesa"},
    // 5 OFF-ROAD
    {495, 500000, 5, "Sandking"},
    {424, 200000, 5, "BF Injection"},
    {471, 100000, 5, "Quad"},
    {568, 220000, 5, "Bandito"},
    // 6 MOTOSIKLET
    {522, 600000, 6, "NRG-500"},
    {521, 350000, 6, "FCR-900"},
    {461, 250000, 6, "PCJ-600"},
    {468, 200000, 6, "Sanchez"},
    {463, 220000, 6, "Freeway"},
    {586, 180000, 6, "Wayfarer"},
    // 7 KLASIK
    {580, 250000, 7, "Stafford"},
    {527, 90000, 7, "Cadrona"},
    {419, 100000, 7, "Esperanto"},
    {410, 70000, 7, "Manana"},
    {436, 80000, 7, "Previon"},
    {529, 110000, 7, "Willard"},
    {466, 130000, 7, "Glendale"},
    // 8 LOWRIDER
    {536, 180000, 8, "Blade"},
    {567, 190000, 8, "Savanna"},
    {535, 200000, 8, "Slamvan"},
    {576, 170000, 8, "Tornado"},
    {534, 190000, 8, "Remington"},
    {412, 175000, 8, "Voodoo"},
    // 9 VIP
    {409, 800000, 9, "Stretch"},
    {445, 350000, 9, "Admiral"},
    {507, 280000, 9, "Elegant"},
    {533, 300000, 9, "Feltzer"},
    {555, 380000, 9, "Windsor"},
    {602, 420000, 9, "Alpha"},
    // 10 TURK ARACLARI (GTA modellerine Turk isimleri)
    {579, 1450000, 10, "Togg T10X"},
    {405, 1350000, 10, "Togg T10F"},
    {492, 180000, 10, "Tofas Sahin"},
    {529, 200000, 10, "Tofas Dogan"},
    {458, 170000, 10, "Tofas Kartal"},
    {419, 120000, 10, "Murat 131"},
    {436, 90000, 10, "Anadol A1"},
    {466, 110000, 10, "Renault Toros"}
};

new GalKatAd[][] = {
    " SPOR ARABALAR", " SUPER ARABALAR", " KASLI ARABALAR", " SEDANLAR", " SUVLAR", " OFF-ROAD",
    " MOTOSIKLETLER", " KLASIK ARABALAR", " LOWRIDER", " VIP ARACLAR", " TURK ARACLARI", " FAVORILER"
};
new GalYonAd[][] = {" YAKIN", " UZAK", " 360", " ON", " ARKA", " YAN"};
new GalAksAd[][] = {" KAPAT", " FAVORI", " SIRALA", " TEST", " SATIN AL", " KIYASLA"};
new GalRenkId[6] = {0, 1, 3, 79, 86, 6};
new GalRenkBox[6] = {0x111111FF, 0xFFFFFFFF, 0xCC2222FF, 0x2255DDFF, 0x22AA44FF, 0xF5C400FF};

// Oyuncu durumu
new bool:pGalAcik[MAX_PLAYERS];
new pGalKat[MAX_PLAYERS];
new pGalSayfa[MAX_PLAYERS];
new pGalSecili[MAX_PLAYERS];
new pGalArac[MAX_PLAYERS];
new pGalRenk[MAX_PLAYERS];
new pGalYon[MAX_PLAYERS];
new pGalMes[MAX_PLAYERS];
new pGalAci[MAX_PLAYERS];
new pGalSirala[MAX_PLAYERS];
new pGalKarsi[MAX_PLAYERS];
new pGalTimer[MAX_PLAYERS];
new pTestArac[MAX_PLAYERS];
new pGalListe[MAX_PLAYERS][MAX_KATALOG];
new pGalListeN[MAX_PLAYERS];
new pFav[MAX_PLAYERS][MAX_KATALOG];
new Float:pGalPos[MAX_PLAYERS][4];
new Float:pGalSahne[MAX_PLAYERS][4];

// Textdraw'lar
new PlayerText:tdBaslik[MAX_PLAYERS];
new PlayerText:tdBilgi[MAX_PLAYERS];
new PlayerText:tdSol[MAX_PLAYERS];
new PlayerText:tdSag[MAX_PLAYERS];
new PlayerText:tdRenkYazi[MAX_PLAYERS];
new PlayerText:tdKat[MAX_PLAYERS][3];
new PlayerText:tdKart[MAX_PLAYERS][GAL_KART];
new PlayerText:tdKartAd[MAX_PLAYERS][GAL_KART];
new PlayerText:tdYon[MAX_PLAYERS][6];
new PlayerText:tdRenk[MAX_PLAYERS][6];
new PlayerText:tdAks[MAX_PLAYERS][6];

// ---------- Oyuncu verisini sifirla (baglaninca) ----------
stock GalSifirla(playerid)
{
    pGalAcik[playerid] = false;
    pGalArac[playerid] = 0;
    pTestArac[playerid] = 0;
    pGalKarsi[playerid] = -1;
    for (new i = 0; i < MAX_KATALOG; i++) pFav[playerid][i] = 0;
    return 1;
}

// ---------- Istatistikler (fiyata gore tahmini degerler) ----------
stock GalHiz(i)
{
    new v = 45 + Katalog[i][kFiyat] / 25000;
    if (v > 99) v = 99;
    return v;
}
stock GalIvme(i)
{
    new v = 40 + Katalog[i][kFiyat] / 22000;
    if (v > 98) v = 98;
    return v;
}
stock GalFren(i)
{
    new v = 50 + Katalog[i][kFiyat] / 45000;
    if (v > 95) v = 95;
    return v;
}
stock GalYol(i)
{
    new v = 45 + Katalog[i][kFiyat] / 28000;
    if (v > 97) v = 97;
    return v;
}

// ---------- Textdraw yardimcilari ----------
stock PlayerText:GalYazi(playerid, Float:x, Float:y, const text[], color = 0xFFCC00FF)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, text);
    PlayerTextDrawFont(playerid, t, 1);
    PlayerTextDrawLetterSize(playerid, t, GAL_YAZI_X, GAL_YAZI_Y);
    PlayerTextDrawColor(playerid, t, color);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 1);
    PlayerTextDrawBackgroundColor(playerid, t, 0x000000FF);
    PlayerTextDrawSetProportional(playerid, t, 1);
    PlayerTextDrawShow(playerid, t);
    return t;
}

stock PlayerText:GalBtn(playerid, Float:x, Float:y, Float:w, const text[], bcolor)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, text);
    PlayerTextDrawFont(playerid, t, 1);
    PlayerTextDrawLetterSize(playerid, t, GAL_YAZI_X, GAL_YAZI_Y);
    PlayerTextDrawColor(playerid, t, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 0);
    PlayerTextDrawSetProportional(playerid, t, 1);
    PlayerTextDrawUseBox(playerid, t, 1);
    PlayerTextDrawBoxColor(playerid, t, bcolor);
    PlayerTextDrawTextSize(playerid, t, x + w, 10.0);
    PlayerTextDrawBackgroundColor(playerid, t, 0x000000FF);
    PlayerTextDrawSetSelectable(playerid, t, true);
    PlayerTextDrawShow(playerid, t);
    return t;
}

stock PlayerText:GalResim(playerid, Float:x, Float:y)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, "_");
    PlayerTextDrawFont(playerid, t, 5);
    PlayerTextDrawLetterSize(playerid, t, 0.0, 0.0);
    PlayerTextDrawTextSize(playerid, t, 52.0, 40.0);
    PlayerTextDrawColor(playerid, t, 0xFFFFFFFF);
    PlayerTextDrawBackgroundColor(playerid, t, 0x222222DD);
    PlayerTextDrawSetPreviewModel(playerid, t, 560);
    PlayerTextDrawSetPreviewRot(playerid, t, -12.0, 0.0, -35.0, 0.85);
    PlayerTextDrawSetSelectable(playerid, t, true);
    return t;
}

// Kucuk panel: ekranin alt orta kismi
stock GalArayuzOlustur(playerid)
{
    tdKat[playerid][0] = GalBtn(playerid, 180.0, 272.0, 24.0, " <<", 0x333333EE);
    tdKat[playerid][1] = GalBtn(playerid, 210.0, 272.0, 220.0, "KATEGORI", 0xC9A100EE);
    tdKat[playerid][2] = GalBtn(playerid, 436.0, 272.0, 24.0, " >>", 0x333333EE);

    tdSol[playerid] = GalBtn(playerid, 164.0, 305.0, 12.0, " <", 0x333333EE);
    for (new i = 0; i < GAL_KART; i++)
    {
        tdKart[playerid][i] = GalResim(playerid, 180.0 + float(i) * 57.0, 288.0);
        tdKartAd[playerid][i] = GalBtn(playerid, 181.0 + float(i) * 57.0, 332.0, 50.0, "-", 0x1A1A1AEE);
        PlayerTextDrawLetterSize(playerid, tdKartAd[playerid][i], 0.12, 0.7);
        PlayerTextDrawShow(playerid, tdKartAd[playerid][i]);
    }
    tdSag[playerid] = GalBtn(playerid, 466.0, 305.0, 12.0, " >", 0x333333EE);

    tdBilgi[playerid] = GalYazi(playerid, 182.0, 347.0, "_", 0xFFFFFFFF);

    for (new i = 0; i < 6; i++)
        tdYon[playerid][i] = GalBtn(playerid, 180.0 + float(i) * 47.0, 372.0, 43.0, GalYonAd[i], 0x1A1A1AEE);

    tdRenkYazi[playerid] = GalYazi(playerid, 182.0, 388.0, "RENK:", 0xFFFFFFFF);
    for (new i = 0; i < 6; i++)
        tdRenk[playerid][i] = GalBtn(playerid, 214.0 + float(i) * 24.0, 388.0, 18.0, "_", GalRenkBox[i]);

    for (new i = 0; i < 6; i++)
        tdAks[playerid][i] = GalBtn(playerid, 180.0 + float(i) * 47.0, 404.0, 43.0, GalAksAd[i], i == 4 ? 0xC9A100EE : 0x1A1A1AEE);
    return 1;
}

stock GalArayuzYoket(playerid)
{
    PlayerTextDrawDestroy(playerid, tdBilgi[playerid]);
    PlayerTextDrawDestroy(playerid, tdSol[playerid]);
    PlayerTextDrawDestroy(playerid, tdSag[playerid]);
    PlayerTextDrawDestroy(playerid, tdRenkYazi[playerid]);
    for (new i = 0; i < 3; i++) PlayerTextDrawDestroy(playerid, tdKat[playerid][i]);
    for (new i = 0; i < GAL_KART; i++)
    {
        PlayerTextDrawDestroy(playerid, tdKart[playerid][i]);
        PlayerTextDrawDestroy(playerid, tdKartAd[playerid][i]);
    }
    for (new i = 0; i < 6; i++)
    {
        PlayerTextDrawDestroy(playerid, tdYon[playerid][i]);
        PlayerTextDrawDestroy(playerid, tdRenk[playerid][i]);
        PlayerTextDrawDestroy(playerid, tdAks[playerid][i]);
    }
    return 1;
}

// ---------- Liste ----------
stock GalListeYap(playerid)
{
    new n = 0;
    for (new i = 0; i < sizeof(Katalog); i++)
    {
        if (pGalKat[playerid] == GAL_FAVORI)
        {
            if (!pFav[playerid][i]) continue;
        }
        else if (Katalog[i][kKat] != pGalKat[playerid]) continue;
        pGalListe[playerid][n] = i;
        n++;
    }
    pGalListeN[playerid] = n;
    if (pGalSirala[playerid])
    {
        for (new a = 0; a < n - 1; a++)
        {
            for (new b = 0; b < n - 1 - a; b++)
            {
                if (Katalog[pGalListe[playerid][b]][kFiyat] > Katalog[pGalListe[playerid][b + 1]][kFiyat])
                {
                    new tmp = pGalListe[playerid][b];
                    pGalListe[playerid][b] = pGalListe[playerid][b + 1];
                    pGalListe[playerid][b + 1] = tmp;
                }
            }
        }
    }
    return n;
}

stock GalKatRenk(playerid)
{
    PlayerTextDrawSetString(playerid, tdKat[playerid][1], GalKatAd[pGalKat[playerid]]);
    return 1;
}

stock GalKartGuncelle(playerid)
{
    new k, idx, renk = GalRenkId[pGalRenk[playerid]];
    for (new i = 0; i < GAL_KART; i++)
    {
        idx = pGalSayfa[playerid] * GAL_KART + i;
        if (idx < pGalListeN[playerid])
        {
            k = pGalListe[playerid][idx];
            PlayerTextDrawSetPreviewModel(playerid, tdKart[playerid][i], Katalog[k][kModel]);
            PlayerTextDrawSetPreviewVehCol(playerid, tdKart[playerid][i], renk, renk);
            PlayerTextDrawBackgroundColor(playerid, tdKart[playerid][i], k == pGalSecili[playerid] ? 0x8A7400EE : 0x222222DD);
            PlayerTextDrawShow(playerid, tdKart[playerid][i]);
            PlayerTextDrawSetString(playerid, tdKartAd[playerid][i], Katalog[k][kAd]);
        }
        else
        {
            PlayerTextDrawHide(playerid, tdKart[playerid][i]);
            PlayerTextDrawSetString(playerid, tdKartAd[playerid][i], "-");
        }
    }
    return 1;
}

stock GalBilgi(playerid)
{
    new s = pGalSecili[playerid];
    new fy[24], msg[200];
    ParaYaz(Katalog[s][kFiyat], fy, sizeof(fy));
    format(msg, sizeof(msg), "~y~%s   ~g~%s~n~~w~Hiz %d   Ivme %d   Fren %d   Yol %d",
        Katalog[s][kAd], fy, GalHiz(s), GalIvme(s), GalFren(s), GalYol(s));
    PlayerTextDrawSetString(playerid, tdBilgi[playerid], msg);
    return 1;
}

// ---------- Kamera ----------
stock GalKamera(playerid)
{
    if (!pGalAcik[playerid] || pGalArac[playerid] == 0) return 0;
    new Float:cx = pGalSahne[playerid][0];
    new Float:cy = pGalSahne[playerid][1];
    new Float:cz = pGalSahne[playerid][2];
    new Float:ca = pGalSahne[playerid][3];
    new Float:ang, Float:r, Float:h;
    switch (pGalYon[playerid])
    {
        case 0: ang = ca;
        case 1: ang = ca + 180.0;
        case 2: ang = ca + 90.0;
        default: ang = float(pGalAci[playerid]);
    }
    if (pGalMes[playerid] == 0)
    {
        r = 5.0;
        h = 1.2;
    }
    else
    {
        r = 10.0;
        h = 2.8;
    }
    new Float:px = cx - r * floatsin(ang, degrees);
    new Float:py = cy + r * floatcos(ang, degrees);
    SetPlayerCameraPos(playerid, px, py, cz + h);
    SetPlayerCameraLookAt(playerid, cx, cy, cz - 0.8);
    return 1;
}

public GalZaman(playerid)
{
    if (!IsPlayerConnected(playerid) || !pGalAcik[playerid]) return 0;
    if (pGalYon[playerid] == 3)
    {
        pGalAci[playerid] = (pGalAci[playerid] + 3) % 360;
        GalKamera(playerid);
    }
    return 1;
}

// ---------- Onizleme araci ----------
stock GalAracGoster(playerid, k)
{
    if (pGalArac[playerid] != 0) DestroyVehicle(pGalArac[playerid]);
    pGalSecili[playerid] = k;
    pGalArac[playerid] = CreateVehicle(Katalog[k][kModel], pGalSahne[playerid][0], pGalSahne[playerid][1], pGalSahne[playerid][2], pGalSahne[playerid][3], GalRenkId[pGalRenk[playerid]], GalRenkId[pGalRenk[playerid]], -1);
    SetVehicleVirtualWorld(pGalArac[playerid], playerid + 1);
    GalKamera(playerid);
    GalBilgi(playerid);
    GalKartGuncelle(playerid);
    return 1;
}

stock GalListeYenile(playerid)
{
    GalListeYap(playerid);
    GalKatRenk(playerid);
    pGalSayfa[playerid] = 0;
    if (pGalListeN[playerid] > 0) GalAracGoster(playerid, pGalListe[playerid][0]);
    else
    {
        PlayerTextDrawSetString(playerid, tdBilgi[playerid], "~y~Bu listede arac yok.~n~~w~Arac secip FAVORI tusuna bas.");
        GalKartGuncelle(playerid);
    }
    return 1;
}

// ---------- Ac / Kapat ----------
stock GalAc(playerid)
{
    if (pGalAcik[playerid]) return 1;
    if (IsPlayerInAnyVehicle(playerid))
    {
        Mesaj(playerid, COL_KIRMIZI, "Once aractan in.");
        return 1;
    }
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || pHapis[playerid])
    {
        Mesaj(playerid, COL_KIRMIZI, "Galeriyi acmak icin disarida olmalisin.");
        return 1;
    }
    GetPlayerPos(playerid, pGalPos[playerid][0], pGalPos[playerid][1], pGalPos[playerid][2]);
    GetPlayerFacingAngle(playerid, pGalPos[playerid][3]);
    new Float:a = pGalPos[playerid][3];
    pGalSahne[playerid][0] = pGalPos[playerid][0] - 7.0 * floatsin(a, degrees);
    pGalSahne[playerid][1] = pGalPos[playerid][1] + 7.0 * floatcos(a, degrees);
    pGalSahne[playerid][2] = pGalPos[playerid][2] + 0.5;
    pGalSahne[playerid][3] = a + 90.0;

    pGalAcik[playerid] = true;
    pGalKat[playerid] = 0;
    pGalSayfa[playerid] = 0;
    pGalRenk[playerid] = 0;
    pGalYon[playerid] = 0;
    pGalMes[playerid] = 0;
    pGalAci[playerid] = 0;
    pGalSirala[playerid] = 0;
    pGalKarsi[playerid] = -1;
    pGalArac[playerid] = 0;

    SetPlayerVirtualWorld(playerid, playerid + 1);
    TogglePlayerControllable(playerid, false);
    GalArayuzOlustur(playerid);
    GalListeYenile(playerid);
    SelectTextDraw(playerid, 0xFFCC00FF);
    pGalTimer[playerid] = SetTimerEx("GalZaman", 80, true, "i", playerid);
    return 1;
}

stock GalKapat(playerid)
{
    if (!pGalAcik[playerid]) return 0;
    pGalAcik[playerid] = false;
    KillTimer(pGalTimer[playerid]);
    if (pGalArac[playerid] != 0)
    {
        DestroyVehicle(pGalArac[playerid]);
        pGalArac[playerid] = 0;
    }
    GalArayuzYoket(playerid);
    CancelSelectTextDraw(playerid);
    SetCameraBehindPlayer(playerid);
    SetPlayerVirtualWorld(playerid, 0);
    TogglePlayerControllable(playerid, true);
    return 1;
}

// ---------- Eylemler ----------
stock GalSatinAl(playerid)
{
    if (pGalArac[playerid] == 0) return 1;
    new k = pGalSecili[playerid];
    if (!pRuhsat[playerid] && !IsAdmin(playerid))
    {
        Mesaj(playerid, COL_KIRMIZI, "Ehliyetin yok! Belediyeden /ehliyet al.");
        return 1;
    }
    if (GetPlayerMoney(playerid) < Katalog[k][kFiyat])
    {
        Mesaj(playerid, COL_KIRMIZI, "Yeterli paran yok!");
        return 1;
    }
    new model = Katalog[k][kModel];
    new renk = GalRenkId[pGalRenk[playerid]];
    new Float:x = pGalPos[playerid][0];
    new Float:y = pGalPos[playerid][1];
    new Float:z = pGalPos[playerid][2];
    new Float:a = pGalPos[playerid][3];
    new fiyat = Katalog[k][kFiyat];
    new plaka[16], msg[96];
    GalKapat(playerid);
    GivePlayerMoney(playerid, -fiyat);
    new v = CreateVehicle(model, x + 3.0, y, z + 0.4, a, renk, renk, -1);
    format(plaka, sizeof(plaka), "34 DKT %03d", random(1000));
    SetVehicleNumberPlate(v, plaka);
    SetVehicleToRespawn(v);
    gAracSahip[v] = playerid;
    PutPlayerInVehicle(playerid, v, 0);
    format(msg, sizeof(msg), "Tebrikler! %s aldin. Plaka: %s (/kilit ile kilitle)", Katalog[k][kAd], plaka);
    Mesaj(playerid, COL_YESIL, msg);
    return 1;
}

stock GalTest(playerid)
{
    if (pGalArac[playerid] == 0) return 1;
    new k = pGalSecili[playerid];
    new model = Katalog[k][kModel];
    new renk = GalRenkId[pGalRenk[playerid]];
    new Float:x = pGalPos[playerid][0];
    new Float:y = pGalPos[playerid][1];
    new Float:z = pGalPos[playerid][2];
    new Float:a = pGalPos[playerid][3];
    GalKapat(playerid);
    new v = CreateVehicle(model, x + 3.0, y, z + 0.4, a, renk, renk, -1);
    PutPlayerInVehicle(playerid, v, 0);
    pTestArac[playerid] = v;
    SetTimerEx("TestBitir", 60000, false, "i", playerid);
    Mesaj(playerid, COL_SARI, "Test surusu basladi: 60 saniyen var.");
    return 1;
}

public TestBitir(playerid)
{
    if (!IsPlayerConnected(playerid) || pTestArac[playerid] == 0) return 0;
    DestroyVehicle(pTestArac[playerid]);
    pTestArac[playerid] = 0;
    SetPlayerPos(playerid, pGalPos[playerid][0], pGalPos[playerid][1], pGalPos[playerid][2] + 0.5);
    Mesaj(playerid, COL_SARI, "Test surusu bitti.");
    return 1;
}

stock GalKarsilastir(playerid)
{
    if (pGalArac[playerid] == 0) return 1;
    new b = pGalSecili[playerid], a = pGalKarsi[playerid], msg[144];
    if (a < 0 || a == b)
    {
        pGalKarsi[playerid] = b;
        Mesaj(playerid, COL_SARI, "Karsilastirma icin simdi ikinci bir arac sec ve tekrar KARSILASTIR'a bas.");
        return 1;
    }
    format(msg, sizeof(msg), "%s / %s -> Hiz: %d / %d | Ivme: %d / %d", Katalog[a][kAd], Katalog[b][kAd], GalHiz(a), GalHiz(b), GalIvme(a), GalIvme(b));
    Mesaj(playerid, COL_MAVI, msg);
    format(msg, sizeof(msg), "Fren: %d / %d | Yol tutus: %d / %d | Fiyat farki: %d TL", GalFren(a), GalFren(b), GalYol(a), GalYol(b), Katalog[b][kFiyat] - Katalog[a][kFiyat]);
    Mesaj(playerid, COL_MAVI, msg);
    pGalKarsi[playerid] = -1;
    return 1;
}

// ---------- Tiklama ----------
stock GalTikla(playerid, PlayerText:td)
{
    if (!pGalAcik[playerid]) return 0;

    if (td == tdKat[playerid][0] || td == tdKat[playerid][1] || td == tdKat[playerid][2])
    {
        new adim = (td == tdKat[playerid][0]) ? (GAL_KATEGORI - 1) : 1;
        pGalKat[playerid] = (pGalKat[playerid] + adim) % GAL_KATEGORI;
        GalListeYenile(playerid);
        return 1;
    }
    for (new i = 0; i < GAL_KART; i++)
    {
        if (td == tdKart[playerid][i] || td == tdKartAd[playerid][i])
        {
            new idx = pGalSayfa[playerid] * GAL_KART + i;
            if (idx < pGalListeN[playerid]) GalAracGoster(playerid, pGalListe[playerid][idx]);
            return 1;
        }
    }
    if (td == tdSol[playerid])
    {
        if (pGalSayfa[playerid] > 0)
        {
            pGalSayfa[playerid]--;
            GalKartGuncelle(playerid);
        }
        return 1;
    }
    if (td == tdSag[playerid])
    {
        if ((pGalSayfa[playerid] + 1) * GAL_KART < pGalListeN[playerid])
        {
            pGalSayfa[playerid]++;
            GalKartGuncelle(playerid);
        }
        return 1;
    }
    for (new i = 0; i < 6; i++)
    {
        if (td == tdYon[playerid][i])
        {
            switch (i)
            {
                case 0: pGalMes[playerid] = 0;
                case 1: pGalMes[playerid] = 1;
                case 2: pGalYon[playerid] = 3;
                case 3: pGalYon[playerid] = 0;
                case 4: pGalYon[playerid] = 1;
                case 5: pGalYon[playerid] = 2;
            }
            GalKamera(playerid);
            return 1;
        }
    }
    for (new i = 0; i < 6; i++)
    {
        if (td == tdRenk[playerid][i])
        {
            pGalRenk[playerid] = i;
            if (pGalArac[playerid] != 0) ChangeVehicleColor(pGalArac[playerid], GalRenkId[i], GalRenkId[i]);
            GalKartGuncelle(playerid);
            return 1;
        }
    }
    for (new i = 0; i < 6; i++)
    {
        if (td == tdAks[playerid][i])
        {
            switch (i)
            {
                case 0:
                {
                    GalKapat(playerid);
                }
                case 1:
                {
                    if (pGalArac[playerid] != 0)
                    {
                        new k = pGalSecili[playerid];
                        pFav[playerid][k] = !pFav[playerid][k];
                        if (pFav[playerid][k]) Mesaj(playerid, COL_YESIL, "Favorilere eklendi.");
                        else Mesaj(playerid, COL_GRI, "Favorilerden cikarildi.");
                        if (pGalKat[playerid] == GAL_FAVORI) GalListeYenile(playerid);
                    }
                }
                case 2:
                {
                    pGalSirala[playerid] = !pGalSirala[playerid];
                    if (pGalSirala[playerid]) Mesaj(playerid, COL_SARI, "Liste fiyata gore (ucuzdan pahaliya) siralandi.");
                    else Mesaj(playerid, COL_SARI, "Siralama kapatildi.");
                    GalListeYap(playerid);
                    pGalSayfa[playerid] = 0;
                    GalKartGuncelle(playerid);
                }
                case 3:
                {
                    GalTest(playerid);
                }
                case 4:
                {
                    GalSatinAl(playerid);
                }
                case 5:
                {
                    GalKarsilastir(playerid);
                }
            }
            return 1;
        }
    }
    return 1;
}

// ---------- Komutlar ----------
stock KilitKomut(playerid)
{
    new v = 0, Float:x, Float:y, Float:z;
    for (new i = 1; i < MAX_VEHICLES; i++)
    {
        if (gAracSahip[i] != playerid) continue;
        GetVehiclePos(i, x, y, z);
        if (IsPlayerInRangeOfPoint(playerid, 6.0, x, y, z))
        {
            v = i;
            break;
        }
    }
    if (v == 0)
    {
        Mesaj(playerid, COL_KIRMIZI, "Yakininda sana ait arac yok.");
        return 1;
    }
    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(v, engine, lights, alarm, doors, bonnet, boot, objective);
    if (doors == VEHICLE_PARAMS_ON)
    {
        SetVehicleParamsEx(v, engine, lights, alarm, VEHICLE_PARAMS_OFF, bonnet, boot, objective);
        Mesaj(playerid, COL_YESIL, "Arac kilidi acildi.");
    }
    else
    {
        SetVehicleParamsEx(v, engine, lights, alarm, VEHICLE_PARAMS_ON, bonnet, boot, objective);
        Mesaj(playerid, COL_YESIL, "Arac kilitlendi.");
    }
    return 1;
}

stock GalKomut(playerid, const cmd[], const param[])
{
    #pragma unused param
    if (!strcmp(cmd, "/galeri", true))
    {
        GalAc(playerid);
        return 1;
    }
    if (!strcmp(cmd, "/kilit", true))
    {
        KilitKomut(playerid);
        return 1;
    }
    return 0;
}

// Galeri konumu: varsayilan Belediye yani, /galerikur ile degisir
new Float:gGalX = 1455.0, Float:gGalY = -1747.0, Float:gGalZ = 13.55;
new gGalPickup, Text3D:gGalYazi;

stock GalNoktaYap()
{
    gGalPickup = CreatePickup(1239, 1, gGalX, gGalY, gGalZ, 0);
    gGalYazi = Create3DTextLabel("DUKTUR OTOMOTIV GALERI\n/galeri yaz", 0xFFCC00FF, gGalX, gGalY, gGalZ + 0.8, 25.0, 0, 0);
    return 1;
}

stock GalKurulum()
{
    if (fexist("galeri.ini"))
    {
        gGalX = DosyaFloat("galeri.ini", "x", gGalX);
        gGalY = DosyaFloat("galeri.ini", "y", gGalY);
        gGalZ = DosyaFloat("galeri.ini", "z", gGalZ);
    }
    GalNoktaYap();
    return 1;
}

stock GalTasi(playerid)
{
    new line[96];
    GetPlayerPos(playerid, gGalX, gGalY, gGalZ);
    DestroyPickup(gGalPickup);
    Delete3DTextLabel(gGalYazi);
    GalNoktaYap();
    new File:f = fopen("galeri.ini", io_write);
    if (f)
    {
        format(line, sizeof(line), "x=%.3f\ny=%.3f\nz=%.3f\n", gGalX, gGalY, gGalZ);
        fwrite(f, line);
        fclose(f);
    }
    return Mesaj(playerid, COL_YESIL, "Galeri buraya tasindi. Haritada gormek icin /harita");
}

// ===================================================
//  DUKTUR RP - EV / MULK SISTEMI
//  Veriler: scriptfiles/ev_ID.ini (otomatik olusur)
// ===================================================

#define EV_ADMIN        4       // /mulkekle icin gereken admin seviyesi
#define EV_LIMIT        2       // bir karakterin alabilecegi ev sayisi
#define EV_IADE_YUZDE   70      // devlete satista geri odenen yuzde
#define EV_VW           1000    // ev ici sanal dunya baslangici
#define MAX_EV_TIP      4

new EvTipAdi[MAX_EV_TIP][] = {"Kucuk Daire", "Orta Ev", "Genis Ev", "Villa"};
new EvTipInt[MAX_EV_TIP] = {1, 10, 8, 5};
new Float:EvTipPos[MAX_EV_TIP][3] = {
    {223.20, 1287.08, 1082.14},
    {2270.39, -1210.45, 1047.56},
    {2365.31, -1135.00, 1050.88},
    {140.17, 1366.07, 1083.86}
};

new evTeklifEden[MAX_PLAYERS];
new evTeklifEv[MAX_PLAYERS];
new evTeklifFiyat[MAX_PLAYERS];
new evSecili[MAX_PLAYERS];

forward EvCoz(playerid);

public EvCoz(playerid)
{
    if (IsPlayerConnected(playerid)) TogglePlayerControllable(playerid, 1);
    return 1;
}

stock EvDosya(id, out[], size)
{
    format(out, size, "ev_%d.ini", id);
    return 1;
}

stock EvSahipli(id)
{
    return (strcmp(Ev[id][eSahip], "-", false) != 0);
}

stock EvSahibiMi(playerid, id)
{
    if (!pKarHazir[playerid] || !EvSahipli(id)) return 0;
    return (strcmp(Ev[id][eSahip], pKarAd[playerid], false) == 0);
}

stock EvSayisi(playerid)
{
    new n = 0;
    for (new i = 0; i < MAX_EV; i++)
    {
        if (Ev[i][eAktif] && EvSahibiMi(playerid, i)) n++;
    }
    return n;
}

stock EvKaydet(id)
{
    new yol[32], line[96], kilit = 0;
    EvDosya(id, yol, sizeof(yol));
    new File:f = fopen(yol, io_write);
    if (!f)
    {
        printf("[EV] %s yazilamadi!", yol);
        return 0;
    }
    if (Ev[id][eKilitli]) kilit = 1;
    format(line, sizeof(line), "x=%.3f\ny=%.3f\nz=%.3f\n", Ev[id][eX], Ev[id][eY], Ev[id][eZ]);
    fwrite(f, line);
    format(line, sizeof(line), "fiyat=%d\ntip=%d\n", Ev[id][eFiyat], Ev[id][eTip]);
    fwrite(f, line);
    format(line, sizeof(line), "sahip=%s\nkilit=%d\n", Ev[id][eSahip], kilit);
    fwrite(f, line);
    fclose(f);
    return 1;
}

stock EvGorselSil(id)
{
    DestroyPickup(Ev[id][ePickup]);
    Delete3DTextLabel(Ev[id][eLabel]);
    return 1;
}

stock EvGorselYap(id)
{
    new yazi[180], para[24], durum[12] = "Acik", model, renk;
    if (Ev[id][eKilitli]) durum = "Kilitli";
    ParaYaz(Ev[id][eFiyat], para, sizeof(para));
    if (EvSahipli(id))
    {
        model = 1272;
        renk = COL_MAVI;
        format(yazi, sizeof(yazi), "Ev #%d - %s\nSahibi: %s\n%s\n/evgir  /ev",
            id, EvTipAdi[Ev[id][eTip]], Ev[id][eSahip], durum);
    }
    else
    {
        model = 1273;
        renk = COL_YESIL;
        format(yazi, sizeof(yazi), "SATILIK EV #%d\n%s\nFiyat: %s\n/evsatinal", id, EvTipAdi[Ev[id][eTip]], para);
    }
    Ev[id][ePickup] = CreatePickup(model, 1, Ev[id][eX], Ev[id][eY], Ev[id][eZ], 0);
    Ev[id][eLabel] = Create3DTextLabel(yazi, renk, Ev[id][eX], Ev[id][eY], Ev[id][eZ] + 0.7, 20.0, 0, 0);
    return 1;
}

stock EvGuncelle(id)
{
    EvGorselSil(id);
    EvGorselYap(id);
    EvKaydet(id);
    return 1;
}

stock EvKurulum()
{
    new yol[32], adet = 0;
    for (new i = 0; i < MAX_EV; i++)
    {
        Ev[i][eAktif] = false;
        EvDosya(i, yol, sizeof(yol));
        if (!fexist(yol)) continue;
        Ev[i][eX] = DosyaFloat(yol, "x", 0.0);
        Ev[i][eY] = DosyaFloat(yol, "y", 0.0);
        Ev[i][eZ] = DosyaFloat(yol, "z", 0.0);
        Ev[i][eFiyat] = DosyaInt(yol, "fiyat", 100000);
        Ev[i][eTip] = DosyaInt(yol, "tip", 0);
        if (Ev[i][eTip] < 0 || Ev[i][eTip] >= MAX_EV_TIP) Ev[i][eTip] = 0;
        if (!DosyaAnahtar(yol, "sahip", Ev[i][eSahip], MAX_PLAYER_NAME) || !strlen(Ev[i][eSahip]))
            format(Ev[i][eSahip], MAX_PLAYER_NAME, "-");
        Ev[i][eKilitli] = (DosyaInt(yol, "kilit", 1) == 1);
        Ev[i][eAktif] = true;
        EvGorselYap(i);
        adet++;
    }
    printf("[EV] %d mulk yuklendi.", adet);
    return 1;
}

stock EvSifirla(playerid)
{
    pEvIcinde[playerid] = -1;
    evTeklifEden[playerid] = INVALID_PLAYER_ID;
    evSecili[playerid] = -1;
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (evTeklifEden[i] == playerid) evTeklifEden[i] = INVALID_PLAYER_ID;
    }
    return 1;
}

// Kapinin yanindaki evi bulur, yoksa -1
stock EvYakin(playerid)
{
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return -1;
    for (new i = 0; i < MAX_EV; i++)
    {
        if (Ev[i][eAktif] && IsPlayerInRangeOfPoint(playerid, 2.5, Ev[i][eX], Ev[i][eY], Ev[i][eZ])) return i;
    }
    return -1;
}

// Icindeysen o evi, degilsen kapisindaki evi verir
stock EvBulundugu(playerid)
{
    if (pEvIcinde[playerid] != -1) return pEvIcinde[playerid];
    return EvYakin(playerid);
}

stock EvGir(playerid)
{
    new id = EvYakin(playerid);
    if (id == -1) return Mesaj(playerid, COL_KIRMIZI, "Bir ev kapisinda degilsin.");
    if (IsPlayerInAnyVehicle(playerid)) return Mesaj(playerid, COL_KIRMIZI, "Aractan in.");
    if (!EvSahipli(id)) return Mesaj(playerid, COL_KIRMIZI, "Bu ev satilik. Once /evsatinal");
    if (Ev[id][eKilitli] && !EvSahibiMi(playerid, id)) return Mesaj(playerid, COL_KIRMIZI, "Kapi kilitli.");
    new t = Ev[id][eTip];
    pEvIcinde[playerid] = id;
    TogglePlayerControllable(playerid, 0);
    SetPlayerInterior(playerid, EvTipInt[t]);
    SetPlayerVirtualWorld(playerid, EV_VW + id);
    SetPlayerPos(playerid, EvTipPos[t][0], EvTipPos[t][1], EvTipPos[t][2]);
    SetCameraBehindPlayer(playerid);
    SetTimerEx("EvCoz", 2000, false, "i", playerid);
    Mesaj(playerid, COL_YESIL, "Eve girdin. Cikmak icin /evcik");
    return 1;
}

stock EvDisariAt(playerid)
{
    new id = pEvIcinde[playerid];
    if (id == -1) return 0;
    pEvIcinde[playerid] = -1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, Ev[id][eX], Ev[id][eY], Ev[id][eZ]);
    return 1;
}

stock EvCik(playerid)
{
    new id = pEvIcinde[playerid];
    if (id == -1) return Mesaj(playerid, COL_KIRMIZI, "Bir evin icinde degilsin.");
    new t = Ev[id][eTip];
    if (!IsPlayerInRangeOfPoint(playerid, 4.0, EvTipPos[t][0], EvTipPos[t][1], EvTipPos[t][2]))
        return Mesaj(playerid, COL_KIRMIZI, "Cikis kapisina git (iceri girdigin yer).");
    EvDisariAt(playerid);
    return 1;
}

stock EvAlOnay(playerid)
{
    new id = EvYakin(playerid), msg[160], para[24];
    if (id == -1) return Mesaj(playerid, COL_KIRMIZI, "Satilik bir evin kapisinda degilsin.");
    if (EvSahipli(id)) return Mesaj(playerid, COL_KIRMIZI, "Bu ev satilik degil.");
    evSecili[playerid] = id;
    ParaYaz(Ev[id][eFiyat], para, sizeof(para));
    format(msg, sizeof(msg), "Ev #%d - %s\nFiyat: %s\nSatin almak istiyor musun?", id, EvTipAdi[Ev[id][eTip]], para);
    ShowPlayerDialog(playerid, DLG_EV_AL, DIALOG_STYLE_MSGBOX, "Ev Satin Al", msg, "Satin Al", "Vazgec");
    return 1;
}

stock EvSatinAl(playerid, id)
{
    if (id < 0 || id >= MAX_EV || !Ev[id][eAktif] || EvYakin(playerid) != id)
        return Mesaj(playerid, COL_KIRMIZI, "Evin kapisinda olmalisin.");
    if (EvSahipli(id)) return Mesaj(playerid, COL_KIRMIZI, "Bu ev az once satildi.");
    if (EvSayisi(playerid) >= EV_LIMIT) return Mesaj(playerid, COL_KIRMIZI, "En fazla 2 evin olabilir.");
    if (GetPlayerMoney(playerid) < Ev[id][eFiyat]) return Mesaj(playerid, COL_KIRMIZI, "Yeterli paran yok.");
    GivePlayerMoney(playerid, -Ev[id][eFiyat]);
    format(Ev[id][eSahip], MAX_PLAYER_NAME, "%s", pKarAd[playerid]);
    Ev[id][eKilitli] = true;
    EvGuncelle(id);
    KarakterKaydet(playerid);
    Mesaj(playerid, COL_YESIL, "Tebrikler, ev senin! /evgir ile gir, /ev ile yonet.");
    return 1;
}

stock EvSatOnay(playerid)
{
    new id = EvBulundugu(playerid), msg[160], para[24];
    if (id == -1 || !EvSahibiMi(playerid, id)) return Mesaj(playerid, COL_KIRMIZI, "Kendi evinin kapisinda veya icinde olmalisin.");
    evSecili[playerid] = id;
    ParaYaz(Ev[id][eFiyat] / 100 * EV_IADE_YUZDE, para, sizeof(para));
    format(msg, sizeof(msg), "Ev #%d devlete satilacak.\nAlacagin para: %s\nEmin misin?", id, para);
    ShowPlayerDialog(playerid, DLG_EV_SAT, DIALOG_STYLE_MSGBOX, "Ev Sat", msg, "Sat", "Vazgec");
    return 1;
}

// Evin icindeki herkesi disari cikarir
stock EvBosalt(id)
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && pEvIcinde[i] == id) EvDisariAt(i);
    }
    return 1;
}

stock EvDevleteSat(playerid, id)
{
    if (id < 0 || id >= MAX_EV || !Ev[id][eAktif] || EvBulundugu(playerid) != id || !EvSahibiMi(playerid, id))
        return Mesaj(playerid, COL_KIRMIZI, "Satis yapilamadi.");
    GivePlayerMoney(playerid, Ev[id][eFiyat] / 100 * EV_IADE_YUZDE);
    EvBosalt(id);
    format(Ev[id][eSahip], MAX_PLAYER_NAME, "-");
    Ev[id][eKilitli] = true;
    EvGuncelle(id);
    KarakterKaydet(playerid);
    Mesaj(playerid, COL_YESIL, "Evini sattin.");
    return 1;
}

stock EvKilitle(playerid)
{
    new id = EvBulundugu(playerid);
    if (id == -1 || !EvSahibiMi(playerid, id)) return Mesaj(playerid, COL_KIRMIZI, "Kendi evinin kapisinda veya icinde olmalisin.");
    Ev[id][eKilitli] = !Ev[id][eKilitli];
    EvGuncelle(id);
    if (Ev[id][eKilitli]) Mesaj(playerid, COL_SARI, "Evin kilitlendi.");
    else Mesaj(playerid, COL_YESIL, "Evinin kilidi acildi.");
    return 1;
}

stock EvListem(playerid)
{
    new str[256], line[80], n = 0;
    str[0] = 0;
    for (new i = 0; i < MAX_EV; i++)
    {
        if (!Ev[i][eAktif] || !EvSahibiMi(playerid, i)) continue;
        format(line, sizeof(line), "Ev #%d - %s - %d TL\n", i, EvTipAdi[Ev[i][eTip]], Ev[i][eFiyat]);
        strcat(str, line);
        n++;
    }
    if (!n) return Mesaj(playerid, COL_GRI, "Hic evin yok.");
    ShowPlayerDialog(playerid, DLG_NONE, DIALOG_STYLE_MSGBOX, "Evlerim", str, "Tamam", "");
    return 1;
}

stock EvMenu(playerid)
{
    ShowPlayerDialog(playerid, DLG_EV_MENU, DIALOG_STYLE_LIST, "Ev Menusu",
        "Eve Gir\nEvden Cik\nEv Satin Al\nEvi Devlete Sat\nKilit Ac / Kapat\nEvlerim", "Sec", "Kapat");
    return 1;
}

stock EvDialog(playerid, dialogid, response, listitem)
{
    switch (dialogid)
    {
        case DLG_EV_MENU:
        {
            if (!response) return 1;
            switch (listitem)
            {
                case 0: { EvGir(playerid); }
                case 1: { EvCik(playerid); }
                case 2: { EvAlOnay(playerid); }
                case 3: { EvSatOnay(playerid); }
                case 4: { EvKilitle(playerid); }
                case 5: { EvListem(playerid); }
            }
            return 1;
        }
        case DLG_EV_AL:
        {
            if (response) EvSatinAl(playerid, evSecili[playerid]);
            return 1;
        }
        case DLG_EV_SAT:
        {
            if (response) EvDevleteSat(playerid, evSecili[playerid]);
            return 1;
        }
    }
    return 0;
}

// ---------- Admin ----------
stock MulkEkle(playerid, const param[])
{
    new fiyat, tip, rest[32], msg[144], id = -1;
    if (!Ayristir(param, fiyat, rest, sizeof(rest)) || !strlen(rest))
    {
        Mesaj(playerid, COL_KIRMIZI, "Kullanim: /mulkekle [fiyat] [tip 1-4]");
        return Mesaj(playerid, COL_GRI, "1 Kucuk Daire, 2 Orta Ev, 3 Genis Ev, 4 Villa");
    }
    tip = strval(rest);
    if (fiyat < 1000 || fiyat > 100000000) return Mesaj(playerid, COL_KIRMIZI, "Fiyat 1.000 - 100.000.000 olmali.");
    if (tip < 1 || tip > MAX_EV_TIP) return Mesaj(playerid, COL_KIRMIZI, "Tip 1-4 arasi olmali.");
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || IsPlayerInAnyVehicle(playerid))
        return Mesaj(playerid, COL_KIRMIZI, "Disarida ve yaya olmalisin.");
    if (EvYakin(playerid) != -1) return Mesaj(playerid, COL_KIRMIZI, "Burada zaten bir mulk var.");
    for (new i = 0; i < MAX_EV; i++)
    {
        if (!Ev[i][eAktif])
        {
            id = i;
            break;
        }
    }
    if (id == -1) return Mesaj(playerid, COL_KIRMIZI, "Mulk siniri doldu.");
    GetPlayerPos(playerid, Ev[id][eX], Ev[id][eY], Ev[id][eZ]);
    Ev[id][eFiyat] = fiyat;
    Ev[id][eTip] = tip - 1;
    Ev[id][eKilitli] = true;
    Ev[id][eAktif] = true;
    format(Ev[id][eSahip], MAX_PLAYER_NAME, "-");
    EvGorselYap(id);
    if (!EvKaydet(id)) return Mesaj(playerid, COL_KIRMIZI, "Mulk eklendi ama dosyaya yazilamadi!");
    format(msg, sizeof(msg), "Mulk #%d eklendi. Fiyat: %d TL, Tip: %s", id, fiyat, EvTipAdi[tip - 1]);
    return Mesaj(playerid, COL_YESIL, msg);
}

stock EvIdGecerli(id)
{
    return (id >= 0 && id < MAX_EV && Ev[id][eAktif]);
}

stock EvAdminKomut(playerid, const cmd[], const param[])
{
    if (strcmp(cmd, "/mulk", true, 5) != 0) return 0;
    if (!IsAdmin(playerid, EV_ADMIN))
    {
        Mesaj(playerid, COL_KIRMIZI, "Bunun icin admin seviye 4 gerekli.");
        return 1;
    }
    new id, rest[32], msg[144];
    if (!strcmp(cmd, "/mulkekle", true))
    {
        MulkEkle(playerid, param);
        return 1;
    }
    if (!strcmp(cmd, "/mulkler", true))
    {
        new str[1500], line[80];
        str[0] = 0;
        for (new i = 0; i < MAX_EV; i++)
        {
            if (!Ev[i][eAktif]) continue;
            format(line, sizeof(line), "#%d  %d TL  %s\n", i, Ev[i][eFiyat], Ev[i][eSahip]);
            if (strlen(str) + strlen(line) < sizeof(str) - 2) strcat(str, line);
        }
        if (!strlen(str)) Mesaj(playerid, COL_GRI, "Hic mulk yok.");
        else ShowPlayerDialog(playerid, DLG_NONE, DIALOG_STYLE_MSGBOX, "Mulkler (sahip - ise satilik)", str, "Tamam", "");
        return 1;
    }
    if (!Ayristir(param, id, rest, sizeof(rest)) || !EvIdGecerli(id))
    {
        Mesaj(playerid, COL_KIRMIZI, "Gecerli bir mulk ID yaz. Liste: /mulkler");
        return 1;
    }
    if (!strcmp(cmd, "/mulksil", true))
    {
        new yol[32];
        EvBosalt(id);
        EvGorselSil(id);
        Ev[id][eAktif] = false;
        EvDosya(id, yol, sizeof(yol));
        fremove(yol);
        Mesaj(playerid, COL_YESIL, "Mulk silindi.");
        return 1;
    }
    if (!strcmp(cmd, "/mulkfiyat", true))
    {
        new fiyat = strval(rest);
        if (fiyat < 1000 || fiyat > 100000000)
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /mulkfiyat [id] [fiyat]");
            return 1;
        }
        Ev[id][eFiyat] = fiyat;
        EvGuncelle(id);
        Mesaj(playerid, COL_YESIL, "Fiyat degistirildi.");
        return 1;
    }
    if (!strcmp(cmd, "/mulkbosalt", true))
    {
        EvBosalt(id);
        format(Ev[id][eSahip], MAX_PLAYER_NAME, "-");
        Ev[id][eKilitli] = true;
        EvGuncelle(id);
        Mesaj(playerid, COL_YESIL, "Mulk tekrar satiliga cikarildi (para iadesi yok).");
        return 1;
    }
    if (!strcmp(cmd, "/mulkgit", true))
    {
        pEvIcinde[playerid] = -1;
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, Ev[id][eX], Ev[id][eY], Ev[id][eZ]);
        format(msg, sizeof(msg), "Mulk #%d konumuna isinlandin.", id);
        Mesaj(playerid, COL_YESIL, msg);
        return 1;
    }
    Mesaj(playerid, COL_GRI, "/mulkekle /mulksil /mulkfiyat /mulkbosalt /mulkgit /mulkler");
    return 1;
}

// ---------- Oyuncu komutlari ----------
stock EvKomut(playerid, const cmd[], const param[])
{
    if (EvAdminKomut(playerid, cmd, param)) return 1;
    if (!strcmp(cmd, "/ev", true)) { EvMenu(playerid); return 1; }
    if (!strcmp(cmd, "/evgir", true)) { EvGir(playerid); return 1; }
    if (!strcmp(cmd, "/evcik", true)) { EvCik(playerid); return 1; }
    if (!strcmp(cmd, "/evsatinal", true)) { EvAlOnay(playerid); return 1; }
    if (!strcmp(cmd, "/evsat", true)) { EvSatOnay(playerid); return 1; }
    if (!strcmp(cmd, "/evkilit", true)) { EvKilitle(playerid); return 1; }
    if (!strcmp(cmd, "/evlerim", true)) { EvListem(playerid); return 1; }

    new hedef, rest[32], msg[144];
    if (!strcmp(cmd, "/evdevret", true))
    {
        new id = EvBulundugu(playerid), fiyat;
        if (!Ayristir(param, hedef, rest, sizeof(rest)) || !strlen(rest))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /evdevret [oyuncu id] [fiyat]");
            return 1;
        }
        fiyat = strval(rest);
        if (id == -1 || !EvSahibiMi(playerid, id))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kendi evinin kapisinda veya icinde olmalisin.");
            return 1;
        }
        if (hedef == playerid || !Yakin(playerid, hedef, 5.0) || !pKarHazir[hedef]
            || GetPlayerVirtualWorld(hedef) != GetPlayerVirtualWorld(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Alici yaninda olmali.");
            return 1;
        }
        if (fiyat < 0 || fiyat > 100000000)
        {
            Mesaj(playerid, COL_KIRMIZI, "Gecersiz fiyat.");
            return 1;
        }
        evTeklifEden[hedef] = playerid;
        evTeklifEv[hedef] = id;
        evTeklifFiyat[hedef] = fiyat;
        format(msg, sizeof(msg), "%s sana Ev #%d teklif etti: %d TL. /evkabul veya /evred", pKarAd[playerid], id, fiyat);
        Mesaj(hedef, COL_SARI, msg);
        Mesaj(playerid, COL_YESIL, "Teklif gonderildi.");
        return 1;
    }
    if (!strcmp(cmd, "/evkabul", true))
    {
        new satici = evTeklifEden[playerid];
        if (satici == INVALID_PLAYER_ID || !IsPlayerConnected(satici))
        {
            Mesaj(playerid, COL_KIRMIZI, "Bekleyen ev teklifi yok.");
            return 1;
        }
        new id = evTeklifEv[playerid], fiyat = evTeklifFiyat[playerid];
        evTeklifEden[playerid] = INVALID_PLAYER_ID;
        if (!EvIdGecerli(id) || !EvSahibiMi(satici, id) || !Yakin(playerid, satici, 8.0)
            || GetPlayerVirtualWorld(satici) != GetPlayerVirtualWorld(playerid))
        {
            Mesaj(playerid, COL_KIRMIZI, "Teklif artik gecerli degil.");
            return 1;
        }
        if (EvSayisi(playerid) >= EV_LIMIT || GetPlayerMoney(playerid) < fiyat)
        {
            Mesaj(playerid, COL_KIRMIZI, "Paran yetmiyor veya ev sinirina ulastin.");
            return 1;
        }
        GivePlayerMoney(playerid, -fiyat);
        GivePlayerMoney(satici, fiyat);
        format(Ev[id][eSahip], MAX_PLAYER_NAME, "%s", pKarAd[playerid]);
        EvGuncelle(id);
        KarakterKaydet(playerid);
        KarakterKaydet(satici);
        Mesaj(playerid, COL_YESIL, "Ev artik senin.");
        Mesaj(satici, COL_YESIL, "Evini devrettin.");
        return 1;
    }
    if (!strcmp(cmd, "/evred", true))
    {
        new satici = evTeklifEden[playerid];
        if (satici != INVALID_PLAYER_ID && IsPlayerConnected(satici)) Mesaj(satici, COL_KIRMIZI, "Ev teklifin reddedildi.");
        evTeklifEden[playerid] = INVALID_PLAYER_ID;
        Mesaj(playerid, COL_GRI, "Teklif reddedildi.");
        return 1;
    }
    return 0;
}


// ===================================================
//  DUKTUR RP - BINALAR, PASAPORT, KATILIM, MARKET, HARITA
// ===================================================
#define PASAPORT_UCRET 1000

// Departman ic mekanlari: interior, x, y, z
new DepInt[MAX_DEP] = {0, 6, 10, 3, 3, 3, 3};
new Float:DepIc[MAX_DEP][3] = {
    {0.0, 0.0, 0.0},
    {246.8, 63.9, 1003.64},
    {246.4, 108.0, 1003.22},
    {238.7, 140.5, 1003.02},
    {390.76, 173.8, 1008.38},
    {390.76, 173.8, 1008.38},
    {390.76, 173.8, 1008.38}
};

#define MAX_MARKET 4
new MarketAd[MAX_MARKET][] = {"BIM", "A101", "SOK Market", "Migros"};
new Float:MarketKonum[MAX_MARKET][3] = {
    {1833.0, -1842.4, 13.58},
    {1315.5, -898.7, 39.58},
    {1352.4, -1759.1, 13.51},
    {1928.6, -1776.3, 13.55}
};

stock DunyaKurulum()
{
    new t[96];
    for (new d = 1; d < MAX_DEP; d++)
    {
        // ic mekan
        format(t, sizeof(t), "%s\nCikis: /cik\nKiyafet odasi: /kiyafet", DepAdi[d]);
        Create3DTextLabel(t, DepRenk[d], DepIc[d][0], DepIc[d][1], DepIc[d][2] + 0.5, 15.0, DEP_VW + d, 0);
        CreatePickup(1275, 1, DepIc[d][0] + 1.5, DepIc[d][1] + 1.0, DepIc[d][2], DEP_VW + d);
    }
    Create3DTextLabel("NUFUS MUDURLUGU\nPasaport: 1.000 TL\n/pasaport", COL_YESIL,
        DepIc[DEP_BELEDIYE][0] - 3.0, DepIc[DEP_BELEDIYE][1], DepIc[DEP_BELEDIYE][2] + 0.3, 15.0, DEP_VW + DEP_BELEDIYE, 0);
    for (new m = 0; m < MAX_MARKET; m++)
    {
        CreatePickup(1274, 1, MarketKonum[m][0], MarketKonum[m][1], MarketKonum[m][2], 0);
        format(t, sizeof(t), "%s\nAlisveris: /market", MarketAd[m]);
        Create3DTextLabel(t, COL_TURUNCU, MarketKonum[m][0], MarketKonum[m][1], MarketKonum[m][2] + 0.7, 30.0, 0, 0);
    }
    Create3DTextLabel("ISTANBUL\nSultanahmet Meydani", COL_KIRMIZI, SPAWN_X, SPAWN_Y, SPAWN_Z + 1.2, 30.0, 0, 0);
    Create3DTextLabel("DEVLET HASTANESI", COL_BEYAZ, HASTANE_X, HASTANE_Y, HASTANE_Z + 1.8, 40.0, 0, 0);
    return 1;
}

stock HaritaIsaretle(playerid)
{
    // 30 polis, 22 hastane, 55 galeri, 17 restoran, 19 isaret, 18 silah, 31/32 ev
    new ikon[MAX_DEP] = {0, 30, 30, 18, 19, 48, 22};
    for (new i = 0; i < 100; i++) RemovePlayerMapIcon(playerid, i);
    for (new d = 1; d < MAX_DEP; d++)
        if (DepAktif[d]) SetPlayerMapIcon(playerid, d, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2], ikon[d], 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 7, gGalX, gGalY, gGalZ, 55, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 8, PAZAR_X, PAZAR_Y, PAZAR_Z, 52, 0, MAPICON_GLOBAL);
    for (new m = 0; m < MAX_MARKET; m++)
        SetPlayerMapIcon(playerid, 10 + m, MarketKonum[m][0], MarketKonum[m][1], MarketKonum[m][2], 17, 0, MAPICON_GLOBAL);
    new n = 20;
    for (new e = 0; e < MAX_EV && n < 100; e++)
    {
        if (!Ev[e][eAktif]) continue;
        SetPlayerMapIcon(playerid, n, Ev[e][eX], Ev[e][eY], Ev[e][eZ], EvSahipli(e) ? 32 : 31, 0, MAPICON_GLOBAL);
        n++;
    }
    return 1;
}

stock IcindekiDep(playerid)
{
    new d = GetPlayerVirtualWorld(playerid) - DEP_VW;
    if (d > 0 && d < MAX_DEP) return d;
    return 0;
}

stock KapiDep(playerid, bool:alim, Float:menzil)
{
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return 0;
    for (new d = 1; d < MAX_DEP; d++)
    {
        if (!DepAktif[d]) continue;
        if (alim)
        {
            if (IsPlayerInRangeOfPoint(playerid, menzil, DepAlim[d][0], DepAlim[d][1], DepAlim[d][2])) return d;
        }
        else if (IsPlayerInRangeOfPoint(playerid, menzil, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2])) return d;
    }
    return 0;
}

stock HaritaHerkes()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && pKarHazir[i]) HaritaIsaretle(i);
    }
    return 1;
}

// /depkur /depalim /depsil /depgit /depler  (admin seviye 5)
stock DepAdminKomut(playerid, const cmd[], const param[])
{
    new msg[144];
    if (strcmp(cmd, "/depkur", true) && strcmp(cmd, "/depalim", true) && strcmp(cmd, "/depsil", true)
        && strcmp(cmd, "/depgit", true) && strcmp(cmd, "/depler", true)) return 0;
    if (!strlen(cmd)) return 0;
    if (!IsAdmin(playerid, 5)) return Mesaj(playerid, COL_KIRMIZI, "Bunun icin admin seviye 5 gerekli.");
    if (!strcmp(cmd, "/depler", true))
    {
        new durum[16];
        for (new i = 1; i < MAX_DEP; i++)
        {
            durum = "Kurulmadi";
            if (DepAktif[i]) durum = "Kurulu";
            format(msg, sizeof(msg), "%d - %s: %s", i, DepAdi[i], durum);
            Mesaj(playerid, COL_SARI, msg);
        }
        return 1;
    }
    new d = strval(param);
    if (d < 1 || d >= MAX_DEP)
    {
        format(msg, sizeof(msg), "Kullanim: %s [1-6]", cmd);
        Mesaj(playerid, COL_KIRMIZI, msg);
        return Mesaj(playerid, COL_GRI, "1 Polis, 2 FBI, 3 Ordu, 4 Belediye, 5 Medya, 6 Hastane");
    }
    if (!strcmp(cmd, "/depsil", true))
    {
        new yol[24];
        if (!DepAktif[d]) return Mesaj(playerid, COL_KIRMIZI, "Bu departman zaten kurulu degil.");
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (!IsPlayerConnected(i) || GetPlayerVirtualWorld(i) != DEP_VW + d) continue;
            SetPlayerInterior(i, 0);
            SetPlayerVirtualWorld(i, 0);
            SetPlayerPos(i, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2]);
        }
        DepGorselSil(d);
        DepAktif[d] = false;
        DepDosya(d, yol, sizeof(yol));
        fremove(yol);
        HaritaHerkes();
        return Mesaj(playerid, COL_YESIL, "Departman yeri silindi.");
    }
    if (!strcmp(cmd, "/depgit", true))
    {
        if (!DepAktif[d]) return Mesaj(playerid, COL_KIRMIZI, "Bu departman kurulu degil.");
        pEvIcinde[playerid] = -1;
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        return SetPlayerPos(playerid, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2]);
    }
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0 || IsPlayerInAnyVehicle(playerid))
        return Mesaj(playerid, COL_KIRMIZI, "Disarida ve yaya olmalisin.");
    if (!strcmp(cmd, "/depkur", true))
    {
        new Float:a;
        DepGorselSil(d);
        GetPlayerPos(playerid, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2]);
        GetPlayerFacingAngle(playerid, a);
        // alim noktasi kapinin 3 metre sagina konur
        DepAlim[d][0] = DepKonum[d][0] + 3.0 * floatcos(a, degrees);
        DepAlim[d][1] = DepKonum[d][1] + 3.0 * floatsin(a, degrees);
        DepAlim[d][2] = DepKonum[d][2];
        format(msg, sizeof(msg), "%s buraya kuruldu. Alim noktasini tasimak icin: /depalim %d", DepAdi[d], d);
    }
    else
    {
        if (!DepAktif[d]) return Mesaj(playerid, COL_KIRMIZI, "Once /depkur ile departmani kur.");
        DepGorselSil(d);
        GetPlayerPos(playerid, DepAlim[d][0], DepAlim[d][1], DepAlim[d][2]);
        format(msg, sizeof(msg), "%s alim noktasi buraya tasindi.", DepAdi[d]);
    }
    DepGorselYap(d);
    DepAktif[d] = true;
    if (!DepKaydet(d)) Mesaj(playerid, COL_KIRMIZI, "Uyari: dosyaya yazilamadi!");
    HaritaHerkes();
    return Mesaj(playerid, COL_YESIL, msg);
}

new pKatilDep[MAX_PLAYERS];

stock DunyaKomut(playerid, const cmd[])
{
    new d, msg[200];
    if (!strcmp(cmd, "/gir", true))
    {
        d = KapiDep(playerid, false, 2.0);
        if (!d || IsPlayerInAnyVehicle(playerid)) return Mesaj(playerid, COL_KIRMIZI, "Yaya olarak bir bina kapisinda olmalisin.");
        TogglePlayerControllable(playerid, 0);
        SetPlayerInterior(playerid, DepInt[d]);
        SetPlayerVirtualWorld(playerid, DEP_VW + d);
        SetPlayerPos(playerid, DepIc[d][0], DepIc[d][1], DepIc[d][2]);
        SetCameraBehindPlayer(playerid);
        SetTimerEx("EvCoz", 2000, false, "i", playerid);
        return 1;
    }
    if (!strcmp(cmd, "/cik", true))
    {
        d = IcindekiDep(playerid);
        if (!d) return Mesaj(playerid, COL_KIRMIZI, "Bir departman binasinda degilsin. Evden cikis: /evcik");
        if (!IsPlayerInRangeOfPoint(playerid, 5.0, DepIc[d][0], DepIc[d][1], DepIc[d][2]))
            return Mesaj(playerid, COL_KIRMIZI, "Cikis kapisina git.");
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        if (DepAktif[d]) SetPlayerPos(playerid, DepKonum[d][0], DepKonum[d][1], DepKonum[d][2]);
        else SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
        return 1;
    }
    if (!strcmp(cmd, "/katil", true))
    {
        d = KapiDep(playerid, true, 2.0);
        if (!d) return Mesaj(playerid, COL_KIRMIZI, "Bir alim noktasinda degilsin.");
        if (!pPasaport[playerid]) return Mesaj(playerid, COL_KIRMIZI, "Pasaport gerekli! Belediyeye gir (/gir) ve /pasaport yaz.");
        if (pGorevde[playerid]) return Mesaj(playerid, COL_KIRMIZI, "Once /gorev ile mesaini bitir.");
        if (pDep[playerid] == d) return Mesaj(playerid, COL_MAVI, "Zaten bu departmandasin.");
        pKatilDep[playerid] = d;
        format(msg, sizeof(msg), "%s departmanina katilmak istiyor musun?", DepAdi[d]);
        ShowPlayerDialog(playerid, DLG_KATIL, DIALOG_STYLE_MSGBOX, "Departman Alimi", msg, "Katil", "Vazgec");
        return 1;
    }
    if (!strcmp(cmd, "/pasaport", true))
    {
        if (IcindekiDep(playerid) != DEP_BELEDIYE) return Mesaj(playerid, COL_KIRMIZI, "Pasaport icin Belediye binasinin icine gir (/gir).");
        if (pPasaport[playerid]) return Mesaj(playerid, COL_MAVI, "Pasaportun zaten var.");
        if (GetPlayerMoney(playerid) < PASAPORT_UCRET) return Mesaj(playerid, COL_KIRMIZI, "Pasaport 1.000 TL.");
        GivePlayerMoney(playerid, -PASAPORT_UCRET);
        pPasaport[playerid] = true;
        KarakterKaydet(playerid);
        return Mesaj(playerid, COL_YESIL, "T.C. pasaportun hazir! Artik departmanlara katilabilirsin.");
    }
    if (!strcmp(cmd, "/kiyafet", true))
    {
        d = IcindekiDep(playerid);
        if (!d || d != pDep[playerid]) return Mesaj(playerid, COL_KIRMIZI, "Kendi departman binanin icinde olmalisin.");
        format(msg, sizeof(msg), "%s - Uniforma 1\n%s - Uniforma 2\n%s - Uniforma 3\nSivil kiyafet", DepAdi[d], DepAdi[d], DepAdi[d]);
        ShowPlayerDialog(playerid, DLG_KIYAFET, DIALOG_STYLE_LIST, "Kiyafet Odasi", msg, "Giy", "Kapat");
        return 1;
    }
    if (!strcmp(cmd, "/market", true))
    {
        for (new m = 0; m < MAX_MARKET; m++)
        {
            if (GetPlayerInterior(playerid) == 0 && IsPlayerInRangeOfPoint(playerid, 4.0, MarketKonum[m][0], MarketKonum[m][1], MarketKonum[m][2]))
            {
                ShowPlayerDialog(playerid, DLG_MARKET, DIALOG_STYLE_LIST, MarketAd[m],
                    "Simit - 20 TL\nAyran - 30 TL\nTost - 75 TL\nDoner - 150 TL", "Al", "Kapat");
                return 1;
            }
        }
        return Mesaj(playerid, COL_KIRMIZI, "Bir marketin onunde degilsin. Haritadan bak.");
    }
    if (!strcmp(cmd, "/harita", true))
    {
        HaritaIsaretle(playerid);
        return Mesaj(playerid, COL_YESIL, "Harita isaretleri yenilendi.");
    }
    if (!strcmp(cmd, "/galerikur", true))
    {
        if (!IsAdmin(playerid, 4)) return Mesaj(playerid, COL_KIRMIZI, "Yetkin yok.");
        if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0) return Mesaj(playerid, COL_KIRMIZI, "Disarida olmalisin.");
        GalTasi(playerid);
        return 1;
    }
    return 0;
}

stock DunyaDialog(playerid, dialogid, response, listitem)
{
    switch (dialogid)
    {
        case DLG_KATIL:
        {
            new d = pKatilDep[playerid];
            if (!response || !pPasaport[playerid] || pGorevde[playerid] || KapiDep(playerid, true, 3.0) != d || !d) return 1;
            pDep[playerid] = d;
            pRutbe[playerid] = 1;
            pDepSkin[playerid] = DepSkin[d];
            KarakterKaydet(playerid);
            Mesaj(playerid, COL_YESIL, "Departmana katildin! Iceride /kiyafet sec, /gorev ile mesaiye basla.");
            return 1;
        }
        case DLG_KIYAFET:
        {
            new d = IcindekiDep(playerid);
            if (!response || !d || d != pDep[playerid]) return 1;
            if (listitem >= 0 && listitem < 3)
            {
                pDepSkin[playerid] = DepKiyafetler[d][listitem];
                if (!pGorevde[playerid]) GorevToggle(playerid);
                SetPlayerSkin(playerid, pDepSkin[playerid]);
            }
            else if (pGorevde[playerid]) GorevToggle(playerid);
            return 1;
        }
        case DLG_MARKET:
        {
            if (!response || listitem < 0 || listitem > 3) return 1;
            new fiyat[4] = {20, 30, 75, 150};
            new Float:can[4] = {10.0, 15.0, 30.0, 60.0};
            new Float:h;
            if (GetPlayerMoney(playerid) < fiyat[listitem]) return Mesaj(playerid, COL_KIRMIZI, "Paran yetmiyor.");
            GivePlayerMoney(playerid, -fiyat[listitem]);
            GetPlayerHealth(playerid, h);
            h += can[listitem];
            if (h > 100.0) h = 100.0;
            SetPlayerHealth(playerid, h);
            return Mesaj(playerid, COL_YESIL, "Afiyet olsun!");
        }
    }
    return 0;
}

// ===================================================
//  DUKTUR RP - ADMIN KOMUTLARI VE /duty
// ===================================================
forward AtGecikmeli(playerid);
public AtGecikmeli(playerid)
{
    Kick(playerid);
    return 1;
}

stock AdminSifirla(playerid)
{
    pDuty[playerid] = false;
    pSpec[playerid] = false;
    pSpecDon[playerid] = false;
    pSus[playerid] = false;
    pUyari[playerid] = 0;
    return 1;
}

stock BanYol(const ad[], out[], size)
{
    new g[MAX_PLAYER_NAME];
    GuvenliAd(ad, g, sizeof(g));
    format(out, size, "ban_%s.ini", g);
    return 1;
}

stock BanKontrol(playerid)
{
    new ad[MAX_PLAYER_NAME], yol[40];
    GetPlayerName(playerid, ad, sizeof(ad));
    BanYol(ad, yol, sizeof(yol));
    if (!fexist(yol)) return 0;
    Mesaj(playerid, COL_KIRMIZI, "Bu sunucudan yasaklisin.");
    SetTimerEx("AtGecikmeli", 500, false, "i", playerid);
    return 1;
}

stock AdminMesaj(color, const text[])
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && pKarHazir[i] && IsAdmin(i)) SendClientMessage(i, color, text);
    }
    return 1;
}

stock DutyAc(playerid)
{
    new yazi[64];
    if (pGorevde[playerid]) GorevToggle(playerid);
    pDutySkin[playerid] = GetPlayerSkin(playerid);
    pDuty[playerid] = true;
    SetPlayerSkin(playerid, DUTY_SKIN);
    SetPlayerColor(playerid, 0xFF0000FF);
    SetPlayerHealth(playerid, 99999.0);
    format(yazi, sizeof(yazi), "ADMIN\nSeviye %d", pAdmin[playerid]);
    pDutyYazi[playerid] = Create3DTextLabel(yazi, 0xFF0000FF, 0.0, 0.0, 0.0, 30.0, 0, 1);
    Attach3DTextLabelToPlayer(pDutyYazi[playerid], playerid, 0.0, 0.0, 0.45);
    return 1;
}

stock DutyKapat(playerid)
{
    if (!pDuty[playerid]) return 0;
    pDuty[playerid] = false;
    Delete3DTextLabel(pDutyYazi[playerid]);
    SetPlayerSkin(playerid, pDutySkin[playerid]);
    SetPlayerColor(playerid, COL_BEYAZ);
    SetPlayerHealth(playerid, 100.0);
    return 1;
}

stock SpecKapat(playerid)
{
    if (!pSpec[playerid]) return 0;
    pSpec[playerid] = false;
    pSpecDon[playerid] = true;
    TogglePlayerSpectating(playerid, 0);
    return 1;
}

// OnPlayerSpawn sonunda cagrilir
stock AdminSpawn(playerid)
{
    if (pSpecDon[playerid])
    {
        pSpecDon[playerid] = false;
        pEvIcinde[playerid] = pSpecEv[playerid];
        SetPlayerInterior(playerid, pSpecInt[playerid]);
        SetPlayerVirtualWorld(playerid, pSpecVW[playerid]);
        SetPlayerPos(playerid, pSpecPos[playerid][0], pSpecPos[playerid][1], pSpecPos[playerid][2]);
        SetPlayerSkin(playerid, pSpecSkin[playerid]);
    }
    if (pDuty[playerid])
    {
        SetPlayerSkin(playerid, DUTY_SKIN);
        SetPlayerColor(playerid, 0xFF0000FF);
        SetPlayerHealth(playerid, 99999.0);
    }
    return 1;
}

stock AdminYardim(playerid)
{
    ShowPlayerDialog(playerid, DLG_NONE, DIALOG_STYLE_MSGBOX, "Admin Komutlari",
        "{FF0000}Sev 1:{FFFFFF} /duty /ahelp /apanel /a /admins /tp /getir /konum /spec /specoff\n\
/uyar /dondur /coz /sustur /susturac /bilgi /cc\n\
{FF0000}Sev 2:{FFFFFF} /kick /slap /sethp /setzirh /skin /arac /aracsil /tamir /nitro /cevir /canlandir /deptata\n\
{FF0000}Sev 3:{FFFFFF} /ban /unban /paraekle /parasil /silahver /silahsil /ajail /unjail /ehliyetver\n\
{FF0000}Sev 4:{FFFFFF} /hava /saat /aduyuru /herkesecan /herkesepara /jetpack /git\n\
/mulkekle /mulksil /mulkfiyat /mulkbosalt /mulkgit /mulkler /galerikur\n\
{FF0000}Sev 5:{FFFFFF} /setadmin /restart\n\
/depkur /depalim /depsil /depgit /depler", "Tamam", "");
    return 1;
}

// komut adi -> gereken seviye
new AdmKomutAd[][] = {
    "/duty", "/ahelp", "/a", "/spec", "/specoff", "/uyar", "/dondur", "/coz", "/sustur", "/susturac", "/bilgi", "/cc",
    "/kick", "/slap", "/sethp", "/setzirh", "/skin", "/arac", "/aracsil", "/tamir", "/nitro", "/cevir", "/canlandir",
    "/ban", "/unban", "/paraekle", "/parasil", "/silahver", "/silahsil", "/ajail", "/unjail", "/ehliyetver",
    "/hava", "/saat", "/aduyuru", "/herkesecan", "/herkesepara", "/jetpack", "/git",
    "/setadmin", "/restart"
};
new AdmKomutSev[] = {
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    3, 3, 3, 3, 3, 3, 3, 3, 3,
    4, 4, 4, 4, 4, 4, 4,
    5, 5
};

stock AdminEkKomut(playerid, const cmd[], const param[])
{
    new msg[144], rest[96], name[MAX_PLAYER_NAME], h = INVALID_PLAYER_ID, deger = 0;
    if (!strcmp(cmd, "/admins", true))
    {
        new n = 0;
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (!IsPlayerConnected(i) || pAdmin[i] < 1) continue;
            GetPlayerName(i, name, sizeof(name));
            new durum[12];
            if (pDuty[i]) durum = "- Gorevde";
            format(msg, sizeof(msg), "%s (Sev %d) %s", name, pAdmin[i], durum);
            Mesaj(playerid, COL_SARI, msg);
            n++;
        }
        if (!n) Mesaj(playerid, COL_GRI, "Oyunda admin yok.");
        return 1;
    }
    new k = -1;
    for (new i = 0; i < sizeof(AdmKomutSev); i++)
    {
        if (!strcmp(cmd, AdmKomutAd[i], true) && strlen(cmd) > 0)
        {
            k = i;
            break;
        }
    }
    if (k == -1) return 0;
    if (!IsAdmin(playerid, AdmKomutSev[k])) return Mesaj(playerid, COL_KIRMIZI, "Bu komut icin yetkin yok.");
    GetPlayerName(playerid, name, sizeof(name));

    // ---------- hedefsiz komutlar ----------
    if (!strcmp(cmd, "/duty", true))
    {
        if (pSpec[playerid]) return Mesaj(playerid, COL_KIRMIZI, "Once /specoff");
        if (pDuty[playerid])
        {
            DutyKapat(playerid);
            format(msg, sizeof(msg), "[ADMIN] %s admin gorevinden cikti.", name);
        }
        else
        {
            DutyAc(playerid);
            format(msg, sizeof(msg), "[ADMIN] %s admin goreve basladi.", name);
        }
        SendClientMessageToAll(COL_KIRMIZI, msg);
        return 1;
    }
    if (!strcmp(cmd, "/ahelp", true)) return AdminYardim(playerid);
    if (!strcmp(cmd, "/a", true))
    {
        if (!strlen(param)) return Mesaj(playerid, COL_GRI, "Kullanim: /a [mesaj]");
        format(msg, sizeof(msg), "[A-CHAT] %s: %s", name, param);
        return AdminMesaj(COL_TURUNCU, msg);
    }
    if (!strcmp(cmd, "/specoff", true))
    {
        if (!SpecKapat(playerid)) Mesaj(playerid, COL_KIRMIZI, "Izleme modunda degilsin.");
        return 1;
    }
    if (!strcmp(cmd, "/cc", true))
    {
        for (new i = 0; i < 30; i++) SendClientMessageToAll(COL_BEYAZ, " ");
        return 1;
    }
    if (!strcmp(cmd, "/aracsil", true))
    {
        if (!IsPlayerInAnyVehicle(playerid)) return Mesaj(playerid, COL_KIRMIZI, "Aracta degilsin.");
        new v = GetPlayerVehicleID(playerid);
        gAracSahip[v] = -1;
        DestroyVehicle(v);
        return 1;
    }
    if (!strcmp(cmd, "/tamir", true) || !strcmp(cmd, "/nitro", true) || !strcmp(cmd, "/cevir", true))
    {
        if (!IsPlayerInAnyVehicle(playerid)) return Mesaj(playerid, COL_KIRMIZI, "Aracta degilsin.");
        new v = GetPlayerVehicleID(playerid), Float:a;
        if (!strcmp(cmd, "/tamir", true)) RepairVehicle(v);
        else if (!strcmp(cmd, "/nitro", true)) AddVehicleComponent(v, 1010);
        else
        {
            GetVehicleZAngle(v, a);
            SetVehicleZAngle(v, a);
        }
        return 1;
    }
    if (!strcmp(cmd, "/arac", true))
    {
        deger = strval(param);
        if (deger < 400 || deger > 611) return Mesaj(playerid, COL_GRI, "Kullanim: /arac [400-611]");
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        new v = CreateVehicle(deger, x + 2.0, y, z + 0.5, a, -1, -1, -1);
        LinkVehicleToInterior(v, GetPlayerInterior(playerid));
        SetVehicleVirtualWorld(v, GetPlayerVirtualWorld(playerid));
        PutPlayerInVehicle(playerid, v, 0);
        return 1;
    }
    if (!strcmp(cmd, "/unban", true))
    {
        new yol[40];
        if (!strlen(param)) return Mesaj(playerid, COL_GRI, "Kullanim: /unban [hesap adi]");
        BanYol(param, yol, sizeof(yol));
        if (!fexist(yol)) return Mesaj(playerid, COL_KIRMIZI, "Boyle bir yasak yok.");
        fremove(yol);
        return Mesaj(playerid, COL_YESIL, "Yasak kaldirildi.");
    }
    if (!strcmp(cmd, "/hava", true))
    {
        if (!strlen(param)) return Mesaj(playerid, COL_GRI, "Kullanim: /hava [id]  (16 = yagmur)");
        gHavaElle = true;
        return HavaUygula(strval(param), gSaat);
    }
    if (!strcmp(cmd, "/saat", true))
    {
        deger = strval(param);
        if (!strlen(param) || deger < 0 || deger > 23) return Mesaj(playerid, COL_GRI, "Kullanim: /saat [0-23]");
        return HavaUygula(gHava, deger);
    }
    if (!strcmp(cmd, "/aduyuru", true))
    {
        if (!strlen(param)) return Mesaj(playerid, COL_GRI, "Kullanim: /aduyuru [mesaj]");
        format(msg, sizeof(msg), "[ADMIN DUYURU] %s", param);
        return SendClientMessageToAll(COL_KIRMIZI, msg);
    }
    if (!strcmp(cmd, "/herkesecan", true) || !strcmp(cmd, "/herkesepara", true))
    {
        deger = strval(param);
        new bool:para = !strcmp(cmd, "/herkesepara", true);
        if (para && (deger < 1 || deger > 1000000)) return Mesaj(playerid, COL_GRI, "Kullanim: /herkesepara [1-1000000]");
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (!IsPlayerConnected(i) || !pKarHazir[i]) continue;
            if (para) GivePlayerMoney(i, deger);
            else if (!pDuty[i]) SetPlayerHealth(i, 100.0);
        }
        if (para) return SendClientMessageToAll(COL_YESIL, "Admin herkese para dagitti!");
        return SendClientMessageToAll(COL_YESIL, "Admin herkesin canini doldurdu!");
    }
    if (!strcmp(cmd, "/jetpack", true)) return SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);
    if (!strcmp(cmd, "/git", true))
    {
        new p[3][16], n = 0, j = 0;
        for (new i = 0; param[i] != 0 && n < 3; i++)
        {
            if (param[i] == ' ')
            {
                if (j > 0)
                {
                    n++;
                    j = 0;
                }
            }
            else if (j < 15) p[n][j++] = param[i];
        }
        if (j > 0) n++;
        if (n < 3) return Mesaj(playerid, COL_GRI, "Kullanim: /git [x] [y] [z]");
        pEvIcinde[playerid] = -1;
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        return SetPlayerPos(playerid, floatstr(p[0]), floatstr(p[1]), floatstr(p[2]));
    }
    if (!strcmp(cmd, "/restart", true))
    {
        for (new i = 0; i < MAX_PLAYERS; i++)
        {
            if (IsPlayerConnected(i)) KarakterKaydet(i);
        }
        SendClientMessageToAll(COL_KIRMIZI, "Sunucu yeniden baslatiliyor...");
        return SendRconCommand("gmx");
    }

    // ---------- hedefli komutlar ----------
    if (!Ayristir(param, h, rest, sizeof(rest)) || h < 0 || h >= MAX_PLAYERS || !IsPlayerConnected(h) || !pKarHazir[h])
    {
        format(msg, sizeof(msg), "Kullanim: %s [oyuncu id] [deger]", cmd);
        return Mesaj(playerid, COL_GRI, msg);
    }
    if (h != playerid && pAdmin[h] > pAdmin[playerid] && !IsPlayerAdmin(playerid))
        return Mesaj(playerid, COL_KIRMIZI, "Senden yuksek admine islem yapamazsin.");
    deger = strval(rest);
    new hname[MAX_PLAYER_NAME];
    GetPlayerName(h, hname, sizeof(hname));

    if (!strcmp(cmd, "/spec", true))
    {
        if (h == playerid || pSpec[h]) return Mesaj(playerid, COL_KIRMIZI, "Bu oyuncu izlenemez.");
        if (!pSpec[playerid])
        {
            DutyKapat(playerid);
            GetPlayerPos(playerid, pSpecPos[playerid][0], pSpecPos[playerid][1], pSpecPos[playerid][2]);
            pSpecInt[playerid] = GetPlayerInterior(playerid);
            pSpecVW[playerid] = GetPlayerVirtualWorld(playerid);
            pSpecSkin[playerid] = GetPlayerSkin(playerid);
            pSpecEv[playerid] = pEvIcinde[playerid];
            pSpec[playerid] = true;
        }
        TogglePlayerSpectating(playerid, 1);
        SetPlayerInterior(playerid, GetPlayerInterior(h));
        SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(h));
        if (IsPlayerInAnyVehicle(h)) PlayerSpectateVehicle(playerid, GetPlayerVehicleID(h));
        else PlayerSpectatePlayer(playerid, h);
        return Mesaj(playerid, COL_YESIL, "Izliyorsun. Cikmak icin /specoff");
    }
    if (!strcmp(cmd, "/uyar", true))
    {
        pUyari[h]++;
        format(msg, sizeof(msg), "%s uyarildi (%d/3). Sebep: %s", hname, pUyari[h], rest);
        SendClientMessageToAll(COL_TURUNCU, msg);
        if (pUyari[h] >= 3) SetTimerEx("AtGecikmeli", 500, false, "i", h);
        return 1;
    }
    if (!strcmp(cmd, "/dondur", true)) TogglePlayerControllable(h, 0);
    else if (!strcmp(cmd, "/coz", true)) TogglePlayerControllable(h, 1);
    else if (!strcmp(cmd, "/sustur", true)) pSus[h] = true;
    else if (!strcmp(cmd, "/susturac", true)) pSus[h] = false;
    else if (!strcmp(cmd, "/bilgi", true))
    {
        new Float:can, ip[16];
        GetPlayerHealth(h, can);
        GetPlayerIp(h, ip, sizeof(ip));
        format(msg, sizeof(msg), "%s | Can %.0f | Para %d | %s | Ping %d | IP %s", hname, can, GetPlayerMoney(h), DepAdi[pDep[h]], GetPlayerPing(h), ip);
        return Mesaj(playerid, COL_MAVI, msg);
    }
    else if (!strcmp(cmd, "/kick", true) || !strcmp(cmd, "/ban", true))
    {
        if (!strcmp(cmd, "/ban", true))
        {
            new yol[40];
            BanYol(pHesap[h], yol, sizeof(yol));
            new File:f = fopen(yol, io_write);
            if (!f) return Mesaj(playerid, COL_KIRMIZI, "Ban dosyasi yazilamadi.");
            fwrite(f, "ban=1\n");
            fclose(f);
            format(msg, sizeof(msg), "%s yasaklandi. Sebep: %s", hname, rest);
        }
        else format(msg, sizeof(msg), "%s sunucudan atildi. Sebep: %s", hname, rest);
        SendClientMessageToAll(COL_KIRMIZI, msg);
        SetTimerEx("AtGecikmeli", 500, false, "i", h);
        return 1;
    }
    else if (!strcmp(cmd, "/slap", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(h, x, y, z);
        SetPlayerPos(h, x, y, z + 5.0);
    }
    else if (!strcmp(cmd, "/sethp", true)) SetPlayerHealth(h, float(deger));
    else if (!strcmp(cmd, "/setzirh", true)) SetPlayerArmour(h, float(deger));
    else if (!strcmp(cmd, "/skin", true))
    {
        if (deger < 0 || deger > 311 || deger == 74 || pDuty[h] || pGorevde[h]) return Mesaj(playerid, COL_KIRMIZI, "Gecersiz skin veya oyuncu gorevde.");
        SetPlayerSkin(h, deger);
    }
    else if (!strcmp(cmd, "/canlandir", true))
    {
        SetPlayerHealth(h, 100.0);
        TogglePlayerControllable(h, 1);
    }
    else if (!strcmp(cmd, "/paraekle", true) || !strcmp(cmd, "/parasil", true))
    {
        if (deger < 1 || deger > 100000000) return Mesaj(playerid, COL_KIRMIZI, "Miktar 1 - 100.000.000");
        if (!strcmp(cmd, "/parasil", true)) deger = -deger;
        GivePlayerMoney(h, deger);
    }
    else if (!strcmp(cmd, "/silahver", true))
    {
        new silah, mermi[16];
        if (!Ayristir(rest, silah, mermi, sizeof(mermi)) || silah < 1 || silah > 46 || (silah > 18 && silah < 22))
            return Mesaj(playerid, COL_GRI, "Kullanim: /silahver [id] [silah 1-46] [mermi]");
        deger = strval(mermi);
        if (deger < 1) deger = 100;
        GivePlayerWeapon(h, silah, deger);
    }
    else if (!strcmp(cmd, "/silahsil", true)) ResetPlayerWeapons(h);
    else if (!strcmp(cmd, "/ajail", true))
    {
        if (deger < 1 || deger > 60) return Mesaj(playerid, COL_GRI, "Kullanim: /ajail [id] [dakika 1-60]");
        if (pHapis[h] || pSpec[h]) return Mesaj(playerid, COL_KIRMIZI, "Oyuncu zaten hapiste veya izlemede.");
        pHapis[h] = true;
        pEvIcinde[h] = -1;
        SetPlayerVirtualWorld(h, 0);
        SetPlayerInterior(h, 6);
        SetPlayerPos(h, 264.6, 77.5, 1001.0);
        SetTimerEx("HapisBitir", deger * 60000, false, "i", h);
    }
    else if (!strcmp(cmd, "/unjail", true)) HapisBitir(h);
    else if (!strcmp(cmd, "/ehliyetver", true)) pRuhsat[h] = true;
    else if (!strcmp(cmd, "/setadmin", true))
    {
        if (deger < 0 || deger > 5) return Mesaj(playerid, COL_GRI, "Kullanim: /setadmin [id] [0-5]");
        DutyKapat(h);
        pAdmin[h] = deger;
        HesapKaydet(h);
    }
    format(msg, sizeof(msg), "[ADMIN] %s -> %s (%s)", name, cmd, hname);
    return AdminMesaj(COL_GRI, msg);
}

forward HavaDegis();
forward Reklam();
forward OtoKaydet();

main() {}

public OnGameModeInit()
{
    SetGameModeText("Duktur RP | Turkiye");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    ShowPlayerMarkers(0);
    AddPlayerClass(0, SPAWN_X, SPAWN_Y, SPAWN_Z, 0.0, 0, 0, 0, 0, 0, 0);
    gSisTD = TextDrawCreate(-20.0, -10.0, "_");
    TextDrawLetterSize(gSisTD, 0.0, 52.0);
    TextDrawTextSize(gSisTD, 660.0, 0.0);
    TextDrawUseBox(gSisTD, 1);
    TextDrawBoxColor(gSisTD, 0x3C424A50);
    HavaUygula(10, 12);
    DepKurulum();
    TicaretKurulum();
    GalKurulum();
    EvKurulum();
    DunyaKurulum();
    SetTimer("HavaDegis", 900000, true);
    SetTimer("MaasVer", 600000, true);
    SetTimer("Reklam", 300000, true);
    SetTimer("OtoKaydet", 300000, true);
    print("Duktur RP basladi!");
    return 1;
}

public HavaDegis()
{
    if (gHavaElle) return 1; // admin sectiyse otomatik degisme
    new secenek[] = {1, 2, 4, 7, 10, 11, HAVA_YAGMUR};
    HavaUygula(secenek[random(sizeof(secenek))], gSaat);
    return 1;
}

public Reklam()
{
    switch (random(3))
    {
        case 0: SendClientMessageToAll(COL_MOR, "[DUKTUR RP] Komutlar icin /yardim yaz.");
        case 1: SendClientMessageToAll(COL_MOR, "[DUKTUR RP] Arac almak icin Grotti Galeri'ye git: /galeri");
        case 2: SendClientMessageToAll(COL_MOR, "[DUKTUR RP] Kurallara uy, rol yap, eglen!");
    }
    return 1;
}

public OtoKaydet()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i)) KarakterKaydet(i);
    }
    return 1;
}

public OnPlayerConnect(playerid)
{
    pAdmin[playerid] = 0;
    pDep[playerid] = DEP_SIVIL;
    pRutbe[playerid] = 0;
    pGorevde[playerid] = false;
    pSivilSkin[playerid] = 0;
    pFrekans[playerid] = 0;
    pHapis[playerid] = false;
    pRuhsat[playerid] = false;
    pPasaport[playerid] = false;
    pDepSkin[playerid] = 0;
    pKatilDep[playerid] = 0;
    pOldu[playerid] = false;
    pIlkSpawn[playerid] = false;
    TicaretSifirla(playerid);
    GalSifirla(playerid);
    EvSifirla(playerid);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (tSatici[i] == playerid) TicaretSifirla(i);
    }
    HesapSifirla(playerid);
    pAdmin[playerid] = 0;
    AdminSifirla(playerid);
    BanKontrol(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    KarakterKaydet(playerid);
    if (pDuty[playerid]) Delete3DTextLabel(pDutyYazi[playerid]);
    pDuty[playerid] = false;
    EvSifirla(playerid);
    GalKapat(playerid);
    if (pTestArac[playerid] != 0)
    {
        DestroyVehicle(pTestArac[playerid]);
        pTestArac[playerid] = 0;
    }
    for (new i = 1; i < MAX_VEHICLES; i++)
    {
        if (gAracSahip[i] == playerid)
        {
            DestroyVehicle(i);
            gAracSahip[i] = -1;
        }
    }
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    if (pKarHazir[playerid])
    {
        SpawnPlayer(playerid);
        return 1;
    }
    SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
    SetPlayerCameraPos(playerid, SPAWN_X, SPAWN_Y - 8.0, SPAWN_Z + 3.0);
    SetPlayerCameraLookAt(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
    if (!pDlgGosterildi[playerid])
    {
        pDlgGosterildi[playerid] = true;
        HesapBasla(playerid);
    }
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    if (!pKarHazir[playerid]) return 0;
    return 1;
}

public OnPlayerSpawn(playerid)
{
    pEvIcinde[playerid] = -1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerTime(playerid, gSaat, 0);
    SetPlayerWeather(playerid, gHava);
    HaritaIsaretle(playerid);
    SisGuncelle(playerid);
    if (!pIlkSpawn[playerid])
    {
        pIlkSpawn[playerid] = true;
        ResetPlayerMoney(playerid);
        GivePlayerMoney(playerid, pYuklePara[playerid]);
        Mesaj(playerid, COL_MOR, "Duktur RP'ye hos geldin! Komutlar icin /yardim");
        if (!pRuhsat[playerid]) Mesaj(playerid, COL_YESIL, "Ehliyet icin Belediye'ye git: /ehliyet");
    }
    if (pOldu[playerid])
    {
        pOldu[playerid] = false;
        SetPlayerPos(playerid, HASTANE_X, HASTANE_Y, HASTANE_Z);
        GivePlayerMoney(playerid, -500);
        Mesaj(playerid, COL_TURUNCU, "Hastanede uyandin. Tedavi ucreti: 500 TL.");
    }
    if (pGorevde[playerid])
    {
        SetPlayerSkin(playerid, DepKiyafet(playerid));
        GorevSilah(playerid);
    }
    AdminSpawn(playerid);
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    pOldu[playerid] = true;
    SendDeathMessage(killerid, playerid, reason);
    return 1;
}

// Yerel sohbet (20 metre)
public OnPlayerText(playerid, text[])
{
    if (!pKarHazir[playerid]) return 0;
    if (pSus[playerid])
    {
        Mesaj(playerid, COL_KIRMIZI, "Susturuldun.");
        return 0;
    }
    new name[MAX_PLAYER_NAME], msg[160];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "%s diyor ki: %s", name, text);
    YerelMesaj(playerid, 20.0, COL_BEYAZ, msg);
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!pKarHazir[playerid])
    {
        Mesaj(playerid, COL_KIRMIZI, "Once giris yapip karakter secmelisin.");
        return 1;
    }
    new cmd[24], param[96], len = strlen(cmdtext), i = 0;
    while (i < len && cmdtext[i] != ' ' && i < 23)
    {
        cmd[i] = cmdtext[i];
        i++;
    }
    cmd[i] = 0;
    while (i < len && cmdtext[i] == ' ') i++;
    strmid(param, cmdtext, i, len, sizeof(param));

    new name[MAX_PLAYER_NAME], msg[144];
    GetPlayerName(playerid, name, sizeof(name));

    if (DepKomut(playerid, cmd, param)) return 1;
    if (TicaretKomut(playerid, cmd, param)) return 1;
    if (AdminKomut(playerid, cmd, param)) return 1;
    if (GalKomut(playerid, cmd, param)) return 1;
    if (EvKomut(playerid, cmd, param)) return 1;
    if (DepAdminKomut(playerid, cmd, param)) return 1;
    if (DunyaKomut(playerid, cmd)) return 1;
    if (AdminEkKomut(playerid, cmd, param)) return 1;

    if (!strcmp(cmd, "/yardim", true))
    {
        Mesaj(playerid, COL_MAVI, "GENEL: /me /do /ehliyet /galeri /kilit /paraver /sat /kabul /red /hp");
        Mesaj(playerid, COL_MAVI, "DEPARTMAN: /dep /gorev /r /d /frekans /t");
        Mesaj(playerid, COL_MAVI, "KANUN: /kelepce /kelepcecoz /hapis /ara /techizat");
        Mesaj(playerid, COL_MAVI, "SEHIR: /gir /cik /pasaport /katil /kiyafet /market /harita");
        Mesaj(playerid, COL_MAVI, "MESLEK: /tedavi (hastane) /ruhsat /duyuru (belediye) /haber (medya)");
        Mesaj(playerid, COL_MAVI, "EV: /ev /evgir /evcik /evsatinal /evsat /evkilit /evlerim /evdevret /evkabul /evred");
        if (IsAdmin(playerid, 4)) Mesaj(playerid, COL_YESIL, "MULK: /mulkekle /mulksil /mulkfiyat /mulkbosalt /mulkgit /mulkler");
        if (IsAdmin(playerid)) Mesaj(playerid, COL_YESIL, "ADMIN: /ahelp /duty /apanel");
        return 1;
    }
    if (!strcmp(cmd, "/me", true))
    {
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /me [eylem]");
            return 1;
        }
        format(msg, sizeof(msg), "* %s %s", name, param);
        YerelMesaj(playerid, 25.0, COL_MOR, msg);
        return 1;
    }
    if (!strcmp(cmd, "/do", true))
    {
        if (!strlen(param))
        {
            Mesaj(playerid, COL_KIRMIZI, "Kullanim: /do [durum]");
            return 1;
        }
        format(msg, sizeof(msg), "* %s (( %s ))", param, name);
        YerelMesaj(playerid, 25.0, COL_MOR, msg);
        return 1;
    }
    if (!strcmp(cmd, "/hp", true))
    {
        new Float:h;
        GetPlayerHealth(playerid, h);
        format(msg, sizeof(msg), "Canin: %.0f", h);
        Mesaj(playerid, COL_BEYAZ, msg);
        return 1;
    }
    Mesaj(playerid, COL_KIRMIZI, "Bilinmeyen komut. /yardim yaz.");
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (HesapDialog(playerid, dialogid, response, listitem, inputtext)) return 1;
    if (AdminDialog(playerid, dialogid, response, listitem, inputtext)) return 1;
    if (EvDialog(playerid, dialogid, response, listitem)) return 1;
    if (DunyaDialog(playerid, dialogid, response, listitem)) return 1;
    return 0;
}

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if (GalTikla(playerid, playertextid)) return 1;
    return 0;
}

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    if (clickedid == Text:INVALID_TEXT_DRAW && pGalAcik[playerid])
    {
        // yanlis yere dokununca kapanmasin, KAPAT tusu kullanilir
        SelectTextDraw(playerid, 0xFFCC00FF);
        return 1;
    }
    return 0;
}
