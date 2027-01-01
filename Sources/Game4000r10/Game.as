// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Game

package 
{
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.display.Loader;
    import flash.system.ApplicationDomain;
    import it.gotoandplay.smartfoxserver.SmartFoxClient;
    import flash.net.SharedObject;
    import __AS3__.vec.Vector;
    import flash.utils.Timer;
    import flash.utils.Dictionary;
    import liteAssets.draw.bankFilters;
    import liteAssets.draw.packetlogger;
    import liteAssets.draw.cellMenu;
    import liteAssets.draw.customDrops;
    import liteAssets.draw.playerAuras;
    import liteAssets.draw.targetAuras;
    import liteAssets.draw.HudDrag;
    import liteAssets.draw.battleAnalyzer;
    import liteAssets.draw.cameraTool;
    import flash.system.LoaderContext;
    import flash.net.URLLoader;
    import it.gotoandplay.smartfoxserver.SFSEvent;
    import liteAssets.draw.LinkBadge;
    import liteAssets.draw.FavStore;
    import fl.motion.Color;
    import flash.filters.ColorMatrixFilter;
    import types.AirLoader;
    import flash.events.Event;
    import flash.events.ProgressEvent;
    import flash.events.IOErrorEvent;
    import flash.geom.Point;
    import flash.events.KeyboardEvent;
    import flash.events.TimerEvent;
    import flash.utils.ByteArray;
    import flash.net.URLRequest;
    import flash.events.ErrorEvent;
    import flash.display.DisplayObjectContainer;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.display.InteractiveObject;
    import flash.events.FocusEvent;
    import flash.net.URLVariables;
    import flash.display.LoaderInfo;
    import flash.events.UncaughtErrorEvent;
    import flash.geom.Matrix;
    import flash.display.BitmapData;
    import flash.display.Bitmap;
    import flash.text.Font;
    import flash.text.TextFormat;
    import flash.display.Sprite;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import __AS3__.vec.*;
    import liteAssets.draw.*;
    import types.*;
    import flash.media.*;
    import flash.utils.*;
    import fl.motion.*;
    import it.gotoandplay.smartfoxserver.*;
    import flash.filters.*;
    import liteAssets.handlers.*;
    import flash.external.*;

    public class Game extends MovieClip 
    {

        public static var vParam:String = "5.33";
        public static var ISWEB:Boolean = true;
        public static var root:DisplayObject;
        public static var serverName:String;
        public static var serverPort:int = 5588;
        public static var serverIP:String = "";
        public static var serverGamePath:String = "";
        public static var serverFilePath:String = "";
        public static var serverURL:String = "";
        public static var cLoginZone:String = "zone_master";
        public static var clientToken:String = "SPIDER#0001";
        public static var bPTR:Boolean = false;
        public static var loginInfo:Object = new Object();
        public static var objLogin:Object;
        public static var mcUpgradeWindow:MovieClip;
        public static var mcACWindow:MovieClip;
        public static var strToken:String;
        public static const ASSETS_LOADED:String = "main_assets_loaded";
        public static var ASSETS_READY:String = "";
        public static const FB_APP_NAME:String = "AQW";
        public static const FB_APP_URL:String = "www.aq.com";
        public static const FB_APP_ID:String = "51356733862";
        public static const FB_APP_SEC:String = "This should never be stored in the client";
        public static const BIND_ORDER:Array = ["Target Random Monster", "Travel Menu's Travel", "Camera Tool", "World Camera", "Inventory", "Bank", "Quest Log", "Friends List", "Character Panel", "Player HP Bar", "Options", "Area List", "Jump", "Rest", "Hide Monsters", "Hide Players", "Cancel Target", "Hide UI", "Battle Analyzer", "Decline All Drops", "Stats Overview", "Battle Analyzer Toggle", "Custom Drops UI", "@ Debugger - Cell Menu", "@ Debugger - Packet Logger", "Dash", "Outfits", "Friendships UI"];
        private static const PROC_SLOTS:Object = {
            "aa":"Auto Attack",
            "a1":"Skill 1",
            "a2":"Skill 2",
            "a3":"Skill 3",
            "a4":"Skill 4"
        };

        public var MsgBox:MovieClip;
        public var ctr_watermark:MovieClip;
        public var mcAccount:MovieClip;
        public var mcExtSWF:MovieClip;
        public var mcLogin:MovieClip;
        public var ui:MovieClip;
        public var loader:mcLoader;
        public var csLoader:Loader;
        public var fileUrl:String;
        public var csbLoaded:Number;
        public var csbTotal:Number;
        public var sToken:String;
        public var world:World;
        public var bagSpace:String = "interface/bagspace_2025.swf";
        public var bagBuyLabel:String = null;
        public var iMaxBagSlots:* = 400;
        public var iMaxBankSlots:* = 450;
        public var iMaxHouseSlots:* = 250;
        public var iMaxFriends:* = 225;
        public var iMaxLoadoutSlots:* = 20;
        private var swfObj:String = "AQWGame";
        public var showFB:Boolean = false;
        public var fbL:fbLinkWindow;
        public var titleDomain:ApplicationDomain;
        public var mcO:MovieClip;
        public var elmType:String;
        public var handleSessionEvent:Function;
        public var sfc:SmartFoxClient;
        public var chatF:*;
        public var mailHub:* = null;
        public var sFilePath:String = "";
        public var userPreference:SharedObject;
        public var litePreference:SharedObject;
        public var objServerInfo:Object;
        public var sfcSocial:Boolean = false;
        public var ldrMC:LoaderMC;
        public var mcConnDetail:ConnDetailMC;
        public var querystring:Object;
        public var ts_login_server:Number;
        public var ts_login_client:Number;
        public var aaaloop:int = 0;
        public var totalPingTime:Number = 0;
        public var pingCount:int = 0;
        public var arrRanks:Vector.<int>;
        public var iRankMax:int = 10;
        public var arrHP:Vector.<int>;
        private var aswc:Apop;
        public var hasPreviewed:Boolean;
        public var intLevelCap:int;
        public var PCstBase:int;
        public var PCstRatio:Number;
        public var PCstGoal:int;
        public var GstBase:int;
        public var GstRatio:Number;
        public var GstGoal:int;
        public var PChpBase1:int;
        public var PChpBase100:int;
        public var PChpGoal1:int;
        public var PChpGoal100:int;
        public var PChpDelta:int;
        public var intHPperEND:int;
        public var intAPtoDPS:int;
        public var intSPtoDPS:int;
        public var bigNumberBase:int;
        public var resistRating:Number;
        public var modRating:Number;
        public var baseDodge:Number;
        public var baseBlock:Number;
        public var baseParry:Number;
        public var baseCrit:Number;
        public var baseHit:Number;
        public var baseHaste:Number;
        public var baseMiss:Number;
        public var baseResist:Number;
        public var baseCritValue:Number;
        public var baseBlockValue:Number;
        public var baseResistValue:Number;
        public var baseEventValue:Number;
        public var PCDPSMod:Number = 0.85;
        public var curveExponent:Number = 0.66;
        public var statsExponent:Number = 1.33;
        public var stats:Vector.<String>;
        public var orderedStats:Vector.<String>;
        public var ratiosBySlot:Object;
        public var I0pct:Number = 0.8;
        public var I2pct:Number = 1.25;
        public var classCatMap:Object;
        private var coreValues:Object;
        private var travelMapData:Object;
        private var WorldMapData:worldMap;
        private var skipR2:Boolean = false;
        private var apop_:apopCore;
        public var apopTree:Object;
        public var curID:String;
        public var serialCmdMode:Boolean = false;
        public var serialCmd:Object;
        private var conn:*;
        public var confirmTime:int = 0;
        public var quests:Boolean = false;
        public var bits:Vector.<uint>;
        private var fbc:MovieClip;
        public var mcGameMenu:MovieClip;
        public var firstMenu:Boolean = true;
        public var bPassword:Boolean = true;
        public var flushPendingSelfInitData:Function;
        public var pDash:Boolean;
        internal var cancelTargetTimer:Timer;
        public var keyDict:Dictionary;
        private var travelLoaderMC:*;
        public var TRAVEL_DATA_READY:Boolean = false;
        private var mapUILoader:Loader;
        private var bLoaded:Number = 0;
        private var bTotal:Number = 0;
        private var weakPass:Array;
        private var gameMenuLoader:Loader;
        private var gameMenuURL:String;
        private var gameMenuRetried:Boolean = false;
        private var gameMenuBuildPending:Boolean = false;
        public var extCall:ExternalCalls;
        public var FBConnectCallback:Function;
        public var sBG:String = "generic2.swf";
        public var IsEU:Boolean = false;
        public var TempLoginName:* = "";
        public var TempLoginPass:* = "";
        public var mtcidNow:Number;
        public var intChatMode:int;
        public var serverPath:String;
        private var focusGuardPending:Boolean = false;
        public var playerPollData:Object;
        private var characters:SharedObject;
        public var csShowServers:Boolean = false;
        public var mcCharSelect:*;
        private var pendingAssetsFile:String = "";
        private var assetsLoader:Loader;
        internal var interfaceQueue:Array;
        internal var visualLoader:*;
        public var interfaceRef:Object;
        internal var interfaceLoaded:Number = 0;
        internal var interfaceTotal:Number = 0;
        public var BOOK_DATA_READY:* = null;
        private var bookJson:String = null;
        public var bolLoader:Loader;
        public var bolContent:MovieClip;
        private var bookLoaderMC:*;
        private var uncaughtSeen:Object;
        private var uncaughtCount:int = 0;
        public var equipPotionOnSeia:Boolean;
        public var lastPing:Number = 0;
        public var lastPingTime:uint = 0;
        public var lastPingValues:Array;
        public var bankFiltersMC:bankFilters;
        public var pLoggerUI:packetlogger;
        public var cMenuUI:cellMenu;
        public var cDropsUI:customDrops;
        public var pAurasUI:playerAuras;
        public var tAurasUI:targetAuras;
        public var partyDrag:HudDrag;
        public var bAnalyzer:battleAnalyzer;
        private var authoredFPS:Number = 0;
        public var crowdOn:Boolean = false;
        private var crowdLow:int = 0;
        private var crowdN0:int = 0;
        private var crowdCell:String = "";
        public var cameraToolMC:cameraTool;
        private var csFontName:String = null;
        private var csFontChecked:Boolean = false;
        internal var petDisable:Timer;
        public var portraitsCnt:Array;
        public var pinnedQuests:String;
        internal var disableTimer:Timer;
        public var regExLineSpace:RegExp;
        public var procInfo:Object;
        public var showServers:Boolean = false;
        public var baseClassStats:Object;
        private var statsNewClass:Boolean = false;
        private var mcStatsPanel:MovieClip;
        private var pvpQueueMins:Number = NaN;

        public var clientVersion:Number = Number(vParam);
        public var cVersion:String = vParam;
        public var failedServers:* = {};
        private var _colorCache:Dictionary = new Dictionary(true);
        private var rn:RandomNumber = new RandomNumber();
        public var assetsDomain:ApplicationDomain = new ApplicationDomain();
        public var assetsContext:LoaderContext = new LoaderContext(false, assetsDomain);
        public const EMAIL_REGEX:RegExp = /^[A-Z0-9._%+-]+@(?:[A-Z0-9-]+\.)+[A-Z]{2,4}$/i;
        public var mixer:SoundFX = new SoundFX(assetsDomain);
        public var params:Object = {};
        public var uoPref:Object = {};
        public var litePref:Array = [];
        public var loginLoader:URLLoader = new URLLoader();

        {
            MovieClip.prototype.removeAllChildren = function ():void
            {
                var _local_1:* = (this.numChildren - 1);
                while (_local_1 >= 0)
                {
                    this.removeChildAt(_local_1);
                    _local_1--;
                };
            };
        }


        /**
         * Remove every child from a MovieClip.
         * Kept compatible with the Aera client API used by mcTitles.
         */
        public function onRemoveChildrens(param1:MovieClip):void
        {
            if (param1 == null)
            {
                return;
            }

            var _loc2_:int = param1.numChildren - 1;
            while (_loc2_ >= 0)
            {
                param1.removeChildAt(_loc2_);
                _loc2_--;
            }
        }

        public function Game()
        {
            var gameSelf:Game;
            var onConnectionHandler:* = undefined;
            var onConnectionResumeHandler:* = undefined;
            var onConnectionLostHandler:* = undefined;
            var onLoginHandler:* = undefined;
            var onLogoutHandler:* = undefined;
            var onUserLeaveRoomHandler:* = undefined;
            var onObjectReceivedHandler:* = undefined;
            var onRoundTripResponseHandler:* = undefined;
            var isNewClass:Boolean;
            var pendingSelfGuild:Object;
            var pendingSelfInitData:Object;
            var applyPendingSelfInitData:* = undefined;
            var onExtensionResponseHandler:* = undefined;
            this.ldrMC = new LoaderMC(MovieClip(this));
            this.querystring = {};
            this.arrRanks = new <int>[0];
            this.arrHP = new Vector.<int>();
            this.stats = new <String>["STR", "END", "DEX", "INT", "WIS", "LCK"];
            this.orderedStats = new <String>["STR", "INT", "DEX", "WIS", "END", "LCK"];
            this.ratiosBySlot = {
                "he":0.25,
                "ar":0.25,
                "ba":0.2,
                "Weapon":0.33
            };
            this.classCatMap = {
                "M1":{},
                "M2":{},
                "M3":{},
                "M4":{},
                "C1":{},
                "C2":{},
                "C3":{},
                "S1":{}
            };
            this.coreValues = {
                "PCstRatio":7.47,
                "PChpDelta":1640,
                "PChpBase1":360,
                "baseHit":0,
                "intSPtoDPS":10,
                "resistRating":17,
                "curveExponent":0.66,
                "baseCritValue":1.5,
                "PChpGoal100":4000,
                "intLevelCap":100,
                "baseMiss":0.1,
                "baseParry":0.03,
                "GstBase":12,
                "modRating":3,
                "baseResistValue":0.7,
                "baseBlockValue":0.7,
                "intHPperEND":5,
                "baseHaste":0,
                "baseBlock":0,
                "statsExponent":1,
                "PChpBase100":2000,
                "intAPtoDPS":10,
                "PCstBase":15,
                "baseCrit":0.05,
                "baseEventValue":0.05,
                "GstGoal":572,
                "PChpGoal1":400,
                "GstRatio":5.6,
                "intLevelMax":100,
                "bigNumberBase":8,
                "PCstGoal":762,
                "baseDodge":0.04,
                "PCDPSMod":0.85
            };
            this.apopTree = new Object();
            this.serialCmd = {
                "cmd":"",
                "si":0,
                "servers":[],
                "callBack":this.serialCmdDone,
                "active":false
            };
            this.bits = new <uint>[1, 2, 4, 8, 16, 32, 64, 128, 0x0100, 0x0200, 0x0400, 0x0800, 0x1000, 0x2000, 0x4000, 0x8000, 0x10000, 0x20000, 0x40000, 0x80000, 0x100000, 0x200000, 0x400000, 0x800000, 0x1000000, 0x2000000, 0x4000000, 0x8000000, 0x10000000, 0x20000000, 0x40000000, 0x80000000];
            this.cancelTargetTimer = new Timer(5000, 1);
            this.weakPass = new Array("0", "1111", "11111", "111111", "11111111", "112233", "1212", "121212", "123123", "1234", "12345", "123456", "1234567", "12345678", "1313", "131313", "2000", "2112", "2222", "232323", "3333", "4128", "4321", "4444", "5150", "5555", "654321", "6666", "666666", "6969", "696969", "7777", "777777", "7777777", "8675309", "987654", "aaaa", "aaaaaa", "abc123", "abgrtyu", "access", "access14", "action", "albert", "alex", "alexis", "amanda", "amateur", "andrea", "andrew", "angel", "angela", "angels", "animal", "anthony", "apollo", "apple", "apples", "arsenal", "arthur", "asdf", "asdfgh", "ashley", "asshole", "august", "austin", "baby", "badboy", "bailey", "banana", "barney", "baseball", "batman", "beach", "bear", "beaver", "beavis", "beer", "bigcock", "bigdaddy", "bigdick", "bigdog", "bigtits", "bill", "billy", "birdie", "bitch", "bitches", "biteme", "black", "blazer", "blonde", "blondes", "blowjob", "blowme", "blue", "bond007", "bonnie", "booboo", "boobs", "booger", "boomer", "booty", "boston", "brandon", "brandy", "braves", "brazil", "brian", "bronco", "broncos", "bubba", "buddy", "bulldog", "buster", "butter", "butthead", "calvin", "camaro", "cameron", "canada", "captain", "carlos", "carter", "casper", "charles", "charlie", "cheese", "chelsea", "chester", "chevy", "chicago", "chicken", "chris", "cocacola", "cock", "coffee", "college", "compaq", "computer", "cookie", "cool", "cooper", "corvette", "cowboy", "cowboys", "cream", "crystal", "cumming", "cumshot", "cunt", "dakota", "dallas", "daniel", "danielle", "dave", "david", "debbie", "dennis", "diablo", "diamond", "dick", "dirty", "doctor", "doggie", "dolphin", "dolphins", "donald", "dragon", "dreams", "driver", "eagle", "eagle1", "eagles", "edward", "einstein", "enjoy", "enter", "eric", "erotic", "extreme", "falcon", "fender", "ferrari", "fire", "firebird", "fish", "fishing", "florida", "flower", "flyers", "football", "ford", "forever", "frank", "fred", "freddy", "freedom", "fuck", "fucked", "fucker", "fucking", "fuckme", "fuckyou", "gandalf", "gateway", "gators", "gemini", "george", "giants", "ginger", "girl", "girls", "golden", "golf", "golfer", "gordon", "great", "green", "gregory", "guitar", "gunner", "hammer", "hannah", "happy", "hardcore", "harley", "heather", "hello", "helpme", "hentai", "hockey", "hooters", "horney", "horny", "hotdog", "house", "hunter", "hunting", "iceman", "iloveyou", "internet", "iwantu", "jack", "jackie", "jackson", "jaguar", "jake", "james", "japan", "jasmine", "jason", "jasper", "jennifer", "jeremy", "jessica", "john", "johnny", "johnson", "jordan", "joseph", "joshua", "juice", "junior", "justin", "kelly", "kevin", "killer", "king", "kitty", "knight", "ladies", "lakers", "lauren", "leather", "legend", "letmein", "little", "london", "love", "lover", "lovers", "lucky", "maddog", "madison", "maggie", "magic", "magnum", "marine", "mark", "marlboro", "martin", "marvin", "master", "matrix", "matt", "matthew", "maverick", "maxwell", "melissa", "member", "mercedes", "merlin", "michael", "michelle", "mickey", "midnight", "mike", "miller", "mine", "mistress", "money", "monica", "monkey", "monster", "morgan", "mother", "mountain", "movie", "muffin", "murphy", "music", "mustang", "naked", "nascar", "nathan", "naughty", "ncc1701", "newyork", "nicholas", "nicole", "nipple", "nipples", "oliver", "orange", "ou812", "packers", "panther", "panties", "paris", "parker", "pass", "password", "patrick", "paul", "peaches", "peanut", "penis", "pepper", "peter", "phantom", "phoenix", "player", "please", "pookie", "porn", "porno", "porsche", "power", "prince", "princess", "private", "purple", "pussies", "pussy", "qazwsx", "qwert", "qwerty", "qwertyui", "rabbit", "rachel", "pokemon", "racing", "raiders", "rainbow", "ranger", "rangers", "rebecca", "redskins", "redsox", "redwings", "richard", "robert", "rock", "rocket", "rosebud", "runner", "rush2112", "russia", "samantha", "sammy", "samson", "sandra", "saturn", "scooby", "scooter", "scorpio", "scorpion", "scott", "secret", "sexsex", "sexy", "shadow", "shannon", "shaved", "shit", "sierra", "silver", "skippy", "slayer", "slut", "smith", "smokey", "snoopy", "soccer", "sophie", "spanky", "sparky", "spider", "squirt", "srinivas", "star", "stars", "startrek", "starwars", "steelers", "steve", "steven", "sticky", "stupid", "success", "suckit", "summer", "sunshine", "super", "superman", "surfer", "swimming", "sydney", "taylor", "teens", "tennis", "teresa", "test", "tester", "testing", "theman", "thomas", "thunder", "thx1138", "tiffany", "tiger", "tigers", "tigger", "time", "tits", "tomcat", "topgun", "toyota", "travis", "trouble", "trustno1", "tucker", "turtle", "united", "vagina", "victor", "victoria", "video", "viking", "viper", "voodoo", "voyager", "walter", "warrior", "welcome", "whatever", "white", "william", "willie", "wilson", "winner", "winston", "winter", "wizard", "wolf", "women", "xavier", "xxxx", "xxxxx", "xxxxxx", "xxxxxxxx", "yamaha", "yankee", "yankees", "yellow", "young", "zxcvbn", "zxcvbnm", "zzzzzz", "artix", "aqworlds", "adventure", "mechquest", "dragonfable", "123456789", "1234567890", "987654321", "0123456789", "12345678910", "qwertyuiop", "123123123", "asdfghjkl", "123321", "0987654321", "147258369", "789456123", "159753", "741852963", "minecraft", "147852369", "0123456", "qwerty123", "123654789", "naruto", "9876543210", "12341234", "123qwe", "159357", "123654", "gabriel", "123456789a");
            this.characters = getCharStore();
            this.interfaceQueue = [];
            this.interfaceRef = new Object();
            this.uncaughtSeen = {};
            this.lastPingValues = [];
            this.petDisable = new Timer(0);
            this.portraitsCnt = [];
            this.disableTimer = new Timer(50, 1);
            this.regExLineSpace = /(\r\n)/gi;
            this.procInfo = {};
            super();
            onConnectionHandler = function (_arg_1:SFSEvent)
            {
                if (_arg_1.params.success)
                {
                    sfc.login(cLoginZone, ((((clientToken + "~") + loginInfo.strUsername) + "~") + clientVersion), loginInfo.strToken);
                    if (world != null)
                    {
                        world.uiLock = true;
                    };
                }
                else
                {
                    trace("[Net] ERR connection failed");
                    if (serialCmdMode)
                    {
                        serialCmdNext();
                    };
                };
            };
            var isWarned:* = function ():Boolean
            {
                var curTS:Number;
                var iDiff:Number;
                if (("logoutWarningTS" in userPreference.data))
                {
                    curTS = new Date().getTime();
                    iDiff = ((userPreference.data.logoutWarningTS + (userPreference.data.logoutWarningDur * 1000)) - curTS);
                    if (iDiff > 60000)
                    {
                        userPreference.data.logoutWarningDur = 60;
                        userPreference.data.logoutWarningTS = curTS;
                        try
                        {
                            userPreference.flush();
                        }
                        catch(e:Error)
                        {
                            trace(("[Net] ERR isWarned flush: " + e.message));
                        };
                    };
                    if (iDiff > 1000)
                    {
                        return (true);
                    };
                };
                return (false);
            };
            var closeExternalOnDisconnect:* = function ():void
            {
                try
                {
                    if (((!(world == null)) && (!(world.cHandle == null))))
                    {
                        world.cHandle.cancel();
                    };
                    if (((!(mcExtSWF == null)) && (mcExtSWF.numChildren > 0)))
                    {
                        clearExternamSWF();
                    };
                }
                catch(eExt:Error)
                {
                    trace(("[Net] ERR closeExternalOnDisconnect: " + eExt.message));
                };
            };
            onConnectionResumeHandler = function (_arg_1:SFSEvent)
            {
                if (((!(_arg_1.params == null)) && (_arg_1.params.up == true)))
                {
                    LinkBadge.back();
                }
                else
                {
                    LinkBadge.lost(gameSelf);
                };
            };
            onConnectionLostHandler = function (e:SFSEvent)
            {
                var why:String;
                var wasDisconnected:Boolean;
                LinkBadge.clear();
                closeBankBatch();
                mailStop();
                FavStore.reset();
                if (!serialCmdMode)
                {
                    closeExternalOnDisconnect();
                    if (world != null)
                    {
                        cleanupInterfaces();
                        world.exitCombat();
                        world.setTarget(null);
                        world.killTimers();
                        world.killListeners();
                        world.clearLoaders(true);
                        world.clearMonstersAndProps();
                        world.destroyAllAvatars();
                        try
                        {
                            world.removeChild(world.map);
                        }
                        catch(e:Error)
                        {
                            trace(("[Net] ERR onConnectionLostHandler.removeMap: " + e.message));
                        };
                        removeChild(world);
                        world = null;
                        pendingSelfInitData = null;
                        pendingSelfGuild = null;
                        hasPreviewed = false;
                        SoundMixer.stopAll();
                        firstMenu = true;
                        resetGameMenu();
                        if (mcCharSelect)
                        {
                            if (mcCharSelect.parent != null)
                            {
                                MovieClip(mcCharSelect.parent).removeChild(mcCharSelect);
                            };
                            mcCharSelect = null;
                        };
                    };
                    if (sfc.isConnected)
                    {
                        sfc.disconnect();
                    };
                    if (e.params != null)
                    {
                        if (e.params.disconnect == true)
                        {
                            why = String(e.params.resume);
                            if (why == "refused")
                            {
                                mcConnDetail.showDisconnect("Connection to the server was lost and your session could not be restored. Please log in again.");
                            }
                            else
                            {
                                if (((why == "timeout") || (why == "overflow")))
                                {
                                    mcConnDetail.showDisconnect("Connection to the server was lost and could not be restored. Please check your internet connection and log in again.");
                                }
                                else
                                {
                                    mcConnDetail.showDisconnect("Communication with server has been lost. Please check your internet connection and try again.");
                                };
                            };
                            wasDisconnected = true;
                        };
                    };
                    if (!wasDisconnected)
                    {
                        if (showServers)
                        {
                            gotoAndPlay("Login");
                        }
                        else
                        {
                            gotoAndPlay(((((charCount() > 0) && (litePreference.data.bCharSelect)) && (!(isWarned()))) ? "Select" : "Login"));
                        };
                    };
                };
            };
            onLoginHandler = function (_arg_1:SFSEvent)
            {
            };
            var closeBankBatch:* = function ():void
            {
                try
                {
                    if (LPFFrameBankAQ.active != null)
                    {
                        LPFFrameBankAQ.active.fClose();
                    };
                }
                catch(eBB:Error)
                {
                    LPFFrameBankAQ.active = null;
                };
            };
            onLogoutHandler = function (e:SFSEvent)
            {
                LinkBadge.clear();
                closeBankBatch();
                mailStop();
                FavStore.reset();
                if (!serialCmdMode)
                {
                    closeExternalOnDisconnect();
                    if (world != null)
                    {
                        cleanupInterfaces();
                        world.exitCombat();
                        world.setTarget(null);
                        world.killTimers();
                        world.killListeners();
                        world.clearLoaders(true);
                        world.clearMonstersAndProps();
                        world.destroyAllAvatars();
                        try
                        {
                            world.removeChild(world.map);
                        }
                        catch(e:Error)
                        {
                            trace(("[Net] ERR onLogoutHandler.removeMap: " + e.message));
                        };
                        removeChild(world);
                        world = null;
                        pendingSelfInitData = null;
                        pendingSelfGuild = null;
                        hasPreviewed = false;
                        SoundMixer.stopAll();
                        firstMenu = true;
                        resetGameMenu();
                        if (mcCharSelect)
                        {
                            if (mcCharSelect.parent != null)
                            {
                                MovieClip(mcCharSelect.parent).removeChild(mcCharSelect);
                            };
                            mcCharSelect = null;
                        };
                    };
                    if (sfc.isConnected)
                    {
                        sfc.disconnect();
                    };
                    if (FacebookConnect.isLoggedIn)
                    {
                        FacebookConnect.Logout();
                    };
                    if (showServers)
                    {
                        gotoAndPlay("Login");
                    }
                    else
                    {
                        gotoAndPlay(((((charCount() > 0) && (litePreference.data.bCharSelect)) && (!(isWarned()))) ? "Select" : "Login"));
                    };
                }
                else
                {
                    if (sfc.isConnected)
                    {
                        sfc.disconnect();
                    };
                    serialCmdNext();
                };
            };
            var onMultiConnectionHandler:* = function (_arg_1:SFSEvent)
            {
                if (_arg_1.params.success)
                {
                    this.sfc.login(cLoginZone, ((clientToken + "~") + this.sLogin), loginInfo.strToken);
                }
                else
                {
                    trace(("[Net] ERR multi connection failed: " + this.sLogin));
                };
            };
            var onMultiConnectionLostHandler:* = function (_arg_1:SFSEvent)
            {
                trace("[Net] multi connection lost");
            };
            var onMultiLogoutHandler:* = function (_arg_1:SFSEvent)
            {
                trace("[Net] multi connection logged out");
            };
            var onMultiLoginHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onJoinRoomHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onUserEnterRoomHandler:* = function (_arg_1:SFSEvent)
            {
            };
            onUserLeaveRoomHandler = function (_arg_1:SFSEvent)
            {
                var _local_2:int;
                var _local_3:*;
                _local_2 = int(_arg_1.params.userId);
                if (((world == null) || (world.avatars == null)))
                {
                    return;
                };
                _local_3 = world.avatars[_local_2];
                if (_local_3 != null)
                {
                    if (((!(world.myAvatar == null)) && (_local_3 == world.myAvatar.target)))
                    {
                        world.setTarget(null);
                    };
                    world.destroyAvatar(_local_2);
                };
            };
            var onUserVariablesUpdateHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onRoomListUpdateHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onRoomVariablesUpdateHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onRoomAddedHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onPublicMessageHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onPrivateMessageHandler:* = function (_arg_1:SFSEvent)
            {
            };
            var onModeratorMessage:* = function (_arg_1:SFSEvent)
            {
                var _local_2:* = _arg_1.params.message;
                var _local_3:* = _arg_1.params.sender;
            };
            onObjectReceivedHandler = function (_arg_1:SFSEvent)
            {
                var _local_2:*;
                var _local_3:*;
                var _local_4:MovieClip;
                var _local_5:*;
                var _local_6:*;
                if (sfcSocial)
                {
                    _local_2 = _arg_1.params.sender;
                    _local_3 = _arg_1.params.obj;
                    switch (_local_3.typ)
                    {
                        case "flourish":
                            if (world.CHARS.getChildByName(_local_3.oName) != null)
                            {
                                MovieClip(world.CHARS.getChildByName(_local_3.oName)).userName = _local_2.getName();
                                MovieClip(world.CHARS.getChildByName(_local_3.oName)).gotoAndPlay(_local_3.oFrame);
                            };
                            return;
                        case "danceRequest":
                            if (_local_3.cell == world.strFrame)
                            {
                                _local_5 = new ModalMC();
                                _local_6 = {};
                                _local_6.strBody = "Would you care to dance?";
                                _local_6.params = {};
                                _local_6.params.emote1 = "/dance";
                                _local_6.params.sender = _local_2;
                                _local_6.callback = world.danceRequest;
                                ui.ModalStack.addChild(_local_5);
                                _local_5.init(_local_6);
                            };
                            return;
                        case "danceDenied":
                            if (_local_3.cell == world.strFrame)
                            {
                                chatF.submitMsg("/cry", "emotea", sfc.myUserName);
                            };
                            return;
                    };
                };
            };
            onRoundTripResponseHandler = function (_arg_1:SFSEvent):void
            {
                var _local_2:int;
                _local_2 = _arg_1.params.elapsed;
                if (mcO)
                {
                    mcO.averageLatency((_local_2 / 2));
                };
            };
            applyPendingSelfInitData = function ():void
            {
                var _local_1:Object;
                if (pendingSelfInitData == null)
                {
                    return;
                };
                _local_1 = pendingSelfInitData;
                pendingSelfInitData = null;
                trace("[Resp] applying deferred initUserData");
                applyInitUserData(_local_1);
            };
            var applyInitUserData:* = function (resObj:Object):void
            {
                var avt:* = undefined;
                var uoLeaf:Object;
                try
                {
                    avt = world.getAvatarByUserID(resObj.uid);
                    uoLeaf = ((avt != null) ? avt.dataLeaf : null);
                    if (((avt == null) || (uoLeaf == null)))
                    {
                        if (resObj.uid == sfc.myUserId)
                        {
                            pendingSelfInitData = resObj;
                            trace(("[Resp] initUserData deferred: self avatar not ready uid " + resObj.uid));
                        };
                        return;
                    };
                    avt.initAvatar({"data":resObj.data});
                    if (avt.isMyAvatar)
                    {
                        avt.objData.strHomeTown = avt.objData.strMapName;
                        trace(("[Resp] initUserData self uid: " + resObj.uid));
                        world.getInventory(resObj.uid);
                        try
                        {
                            world.initAchievements();
                            readIA1Preferences();
                            loadGameMenu();
                            mailStart();
                            try
                            {
                                if (((avt.objData.guild == null) && (!(pendingSelfGuild == null))))
                                {
                                    avt.initGuild(pendingSelfGuild);
                                };
                                pendingSelfGuild = null;
                                if (avt.objData.guild == null)
                                {
                                    sfc.sendXtMessage("zm", "cmd", ["guildrefresh"], "str", 1);
                                };
                            }
                            catch(eG:Error)
                            {
                                trace(("[Resp] ERR initUserData guild: " + eG.message));
                            };
                            if (avt.objData.guild != null)
                            {
                                chatF.chn.guild.act = 1;
                                if (String(avt.objData.guild.MOTD) != "undefined")
                                {
                                    chatF.pushMsg("guild", ("Message of the day: " + String(avt.objData.guild.MOTD)), "SERVER", "", 0);
                                };
                            };
                            if (Game.serverFilePath.indexOf("content.aq.com") == -1)
                            {
                                world.rootClass.extCall.showIt("login");
                            };
                            if (avt.objData.iUpg > 0)
                            {
                                if (avt.objData.iUpgDays < 0)
                                {
                                    chatF.pushMsg("moderator", "Your membership has expired. Please visit our website to renew your membership.", "SERVER", "", 0);
                                }
                                else
                                {
                                    if (avt.objData.iUpgDays < 7)
                                    {
                                        chatF.pushMsg("moderator", (("Your membership will expire in " + (Number(avt.objData.iUpgDays) + 1)) + " days. Please visit our website to renew your membership."), "SERVER", "", 0);
                                    };
                                };
                            };
                            updateXPBar();
                            setGoldDisplay(avt.objData.intGold);
                            if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                            };
                        }
                        catch(eUI:Error)
                        {
                            debugMessage(("initUserData ui: " + eUI.message));
                        };
                    };
                }
                catch(e:Error)
                {
                    trace(((("[Resp] ERR initUserData uid " + resObj.uid) + ": ") + e.message));
                };
            };
            onExtensionResponseHandler = function (e:SFSEvent)
            {
                var resObj:* = undefined;
                var protocol:* = undefined;
                var i:int;
                var s:String;
                var j:int;
                var o:Object;
                var a:Array;
                var b:Array;
                var mc:MovieClip;
                var tuo:* = undefined;
                var typ:String;
                var nam:String;
                var val:* = undefined;
                var msg:String;
                var msgT:String;
                var snd:String;
                var rcp:String;
                var org:* = undefined;
                var cmd:String;
                var anims:Array;
                var animIndex:uint;
                var monAvt:Avatar;
                var avtAvt:Avatar;
                var Mon:Avatar;
                var avt:Avatar;
                var pMC:MovieClip;
                var unm:String;
                var uid:int;
                var rmId:int;
                var MonMapID:int;
                var MonID:int;
                var prop:String;
                var uoName:* = undefined;
                var uoLeaf:Object;
                var monLeaf:Object;
                var cLeaf:Object;
                var tLeaf:Object;
                var actObj:Object;
                var cell:String;
                var st:int;
                var sta:String;
                var evt:String;
                var modal:MovieClip;
                var modalO:Object;
                var modalRR:* = undefined;
                var modalORR:Object;
                var silentMute:int;
                var filter:int;
                var updateID:String;
                var updateA:Array;
                var updateN:String;
                var updateO:Object;
                var iSel:Object;
                var kv:Array;
                var eSel:Object;
                var dat:Date;
                var now:Number;
                var res:* = undefined;
                var newmon:Object;
                var cluster:* = undefined;
                var strMsg:* = undefined;
                var strLabel:* = undefined;
                var str:* = undefined;
                var slots:int;
                var dest:* = undefined;
                var dt:* = undefined;
                var motd:* = undefined;
                var vars:Array;
                var MonMapIDs:* = undefined;
                var id:* = undefined;
                var strMonName:String;
                var rand:int;
                var clMon:* = undefined;
                var tAvt:Avatar;
                var cAvt:Avatar;
                var strF:String;
                var intf:* = undefined;
                var mcQFrame:* = undefined;
                var ulo:* = undefined;
                var myLeaf:* = undefined;
                var wasInvLoaded:Boolean;
                var adShown:Boolean;
                var testDate:Date;
                var mDropsPanel:* = undefined;
                var dropItem:* = undefined;
                var keptAuras:Array;
                var droppedAuras:Array;
                var anim:Object;
                var POTION_SLOT:int;
                var updateCtr:int;
                var ai:int;
                var supressMupltiples:* = undefined;
                var isYou:* = undefined;
                var sMsg:* = undefined;
                var arrWearableSpots:* = undefined;
                var spot:String;
                var costumeItem:* = undefined;
                var auD:String;
                var bi:int;
                var branchA:Object;
                var seedAu:Array;
                var uAura:Object;
                var mID:String;
                var mi:int;
                var psES:* = undefined;
                var deltaXP:int;
                var xp:* = undefined;
                var xpB:* = undefined;
                var deltaGold:int;
                var gold:* = undefined;
                var deltaCP:int;
                var iRank:* = undefined;
                var txtBonusCP:String;
                var flo:* = undefined;
                var friend:* = undefined;
                var fct:Function;
                var item:* = undefined;
                var dID:* = undefined;
                var dItem:* = undefined;
                var iData:* = undefined;
                var isOK:Boolean;
                var bList:Array;
                var bValid:Array;
                var bItem:* = undefined;
                var bID:Number;
                var mdID:* = undefined;
                var dropitem:* = undefined;
                var ItemID:* = undefined;
                var itemObj:* = undefined;
                var fi:* = undefined;
                var iobj:* = undefined;
                var itemArr:* = undefined;
                var dropindex:* = undefined;
                var dropID:* = undefined;
                var dropQty:int;
                var qi:String;
                var qr:String;
                var qj:String;
                var qk:String;
                var qat:Array;
                var ri:* = undefined;
                var fgWin:* = undefined;
                var m:* = undefined;
                var clrAura:Object;
                var k:* = undefined;
                var bpObj:* = undefined;
                var bpAvt:* = undefined;
                var oldActions:* = undefined;
                var tempActionMap:Vector.<Object>;
                var blanki:* = undefined;
                var actBar:* = undefined;
                var delIcon:* = undefined;
                var uiSlot:int;
                var actIconClass:Class;
                var actIcon:* = undefined;
                var actIconMC:* = undefined;
                var blankMC:* = undefined;
                var isNotUnlocked:Boolean;
                var existing:* = undefined;
                var c:Color;
                var stuS:String;
                var hasteCoeff:Number;
                var cd:* = undefined;
                var stu:String;
                var mcPath:* = undefined;
                resObj = e.params.dataObj;
                protocol = e.params.type;
                i = 0;
                s = "";
                j = 0;
                prop = "";
                var updated:Object = {};
                silentMute = 0;
                filter = 0;
                var cInf:String = "";
                var tInf:String = "";
                var cTyp:String = "";
                var cID:int = -1;
                var tTyp:String = "";
                var tID:int = -1;
                var ul:Array = [];
                dat = new Date();
                now = dat.getTime();
                if (protocol == "str")
                {
                    cmd = resObj[0];
                    if (sfc.debug)
                    {
                        trace(("[Resp] str: " + cmd));
                    };
                    switch (cmd)
                    {
                        default:
                            break;
                        case "dungeonCompleted":
                            world.mapEventTrigger({"cmd":"DungeonComplete"});
                            break;
                        case "dungeonMTC":
                            res = (resObj[2] == "true");
                            if (res)
                            {
                                dest = String(resObj[3]).split(",");
                                world.moveToCell(dest[0], dest[1], true);
                            };
                            break;
                        case "hi":
                            if (mcO)
                            {
                                mcO.latency = (mcO.latency - new Date().getTime());
                                mcO.latency = Math.ceil((Math.abs(mcO.latency) / 2));
                                mcO.updateLatency();
                            };
                            break;
                        case "loginResponse":
                            showTracking("5");
                            if ((((resObj[2] == 1) || (resObj[2] == "true")) || (resObj[2] == "True")))
                            {
                                ctr_watermark.visible = (objServerInfo.sName == "Class Test Realm");
                                mcConnDetail.showConn("Loading Character Data...");
                                pendingSelfGuild = null;
                                sfc.myUserId = Number(resObj[3]);
                                sfc.myUserName = String(resObj[4]);
                                ts_login_client = now;
                                dt = stringToDate(resObj[6]);
                                ts_login_server = dt.getTime();
                                motd = "Message of The Day: Staff will never ask for your password! If someone asks for your password, report them for Griefing. NEVER share your password!";
                                chatF.pushMsg("moderator", motd, "SERVER", "", 0);
                                chatF.pushMsg("server", ("The server time is now " + dt.toString()), "SERVER", "", 0);
                                vars = resObj[7].split(",");
                                retrieveInfo(vars);
                                confirmTime = getTimer();
                            }
                            else
                            {
                                mcConnDetail.showError(resObj[5]);
                            };
                            break;
                        case "loginIterator":
                            if (((resObj[2] == 1) || (resObj[2] == "true")))
                            {
                                sfc.myUserId = Number(resObj[3]);
                                sfc.myUserName = String(resObj[4]);
                                chatF.submitMsg(serialCmd.cmd, "serialCmd", ((serialCmdMode) ? "iterator" : sfc.myUserName));
                            }
                            else
                            {
                                mcConnDetail.showError("Login Failed!");
                            };
                            break;
                        case "iterator":
                            sfc.logout();
                            break;
                        case "loginMulti":
                            if (!((resObj[2] == 1) || (resObj[2] == "true")))
                            {
                                mcConnDetail.showError("Login Failed!");
                            };
                            break;
                        case "notify":
                            typ = "server";
                            msg = resObj[2];
                            msg = chatF.cleanChars(msg);
                            msg = chatF.cleanStr(msg);
                            chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            MsgBox.notify(msg);
                            break;
                        case "logoutWarning":
                            userPreference.data.logoutWarning = String(resObj[2]);
                            userPreference.data.logoutWarningDur = Number(resObj[3]);
                            userPreference.data.logoutWarningTS = now;
                            try
                            {
                                userPreference.flush();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR logoutWarning flush: " + e.message));
                            };
                            break;
                        case "multiLoginWarning":
                            mcConnDetail.showError("Your AQWorlds game account has been logged on from another window session or computer, or you made changes in Manage Account.");
                            break;
                        case "server":
                            if (serialCmdMode)
                            {
                                msg = resObj[2];
                                mcLogin.il.cmd.msgBox.text = (mcLogin.il.cmd.msgBox.text + (((("[" + serialCmd.servers[(serialCmd.si - 1)].sName) + "]: ") + msg) + "\n"));
                                mcLogin.il.cmd.msgBox.scrollV = mcLogin.il.cmd.msgBox.maxScrollV;
                                break;
                            };
                            typ = "server";
                            msg = resObj[2];
                            msg = chatF.cleanChars(msg);
                            msg = chatF.cleanStr(msg);
                            chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            break;
                        case "serverf":
                            msg = String(resObj[2]);
                            typ = "server";
                            str = chatF.cleanStr(msg);
                            unm = String(resObj[3]);
                            uid = int(resObj[4]);
                            rmId = int(resObj[5]);
                            msg = chatF.cleanChars(msg);
                            msgT = stripWhite(msg.toLowerCase());
                            if (chatF.strContains(msgT, chatF.illegalStrings))
                            {
                                silentMute = 1;
                            };
                            msgT = stripWhiteStrict(msg.toLowerCase());
                            if (chatF.strContains(msgT, ["email", "password"]))
                            {
                                silentMute = 1;
                            };
                            if (!silentMute)
                            {
                                chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            };
                            break;
                        case "popup":
                            switch (resObj[2])
                            {
                                case "moderator":
                                case "warning":
                                case "server":
                                    typ = resObj[2];
                                    msg = resObj[3];
                                    msg = chatF.cleanChars(msg);
                                    msg = chatF.cleanStr(msg);
                                    chatF.pushMsg(typ, msg, "SERVER", "", 0);
                                    break;
                                case "blackbanner":
                                    MsgBox.notify(resObj[3]);
                                    break;
                                case "update":
                                    addUpdate(resObj[3]);
                                    break;
                                case "messagebox":
                                    showMessageBox(resObj[3]);
                                    break;
                            };
                            break;
                        case "moderator":
                            typ = "moderator";
                            msg = resObj[2];
                            msg = chatF.cleanChars(msg);
                            msg = chatF.cleanStr(msg);
                            chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            break;
                        case "wheel":
                            if (sfcSocial)
                            {
                                typ = "wheel";
                                msg = resObj[2];
                                msg = chatF.cleanChars(msg);
                                msg = chatF.cleanStr(msg);
                                chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            };
                            break;
                        case "gsupdate":
                            try
                            {
                                world.map.killCount(resObj[2]);
                            }
                            catch(e)
                            {
                                trace(("[Resp] ERR gsupdate: " + e));
                            };
                            break;
                        case "frostupdate":
                            try
                            {
                                world.map.frostWar(resObj[2], resObj[3]);
                            }
                            catch(e)
                            {
                                trace(("[Resp] ERR frostupdate: " + e));
                            };
                            break;
                        case "warning":
                            typ = "warning";
                            if (world != null)
                            {
                                world.pendClearAll();
                            };
                            msg = resObj[2];
                            msg = chatF.cleanChars(msg);
                            msg = chatF.cleanStr(msg);
                            chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            if (LPFFrameBankAQ.active != null)
                            {
                                LPFFrameBankAQ.active.serverWarning(String(resObj[2]));
                            };
                            break;
                        case "respawnMon":
                            if (((world.strMapName == "caroling") && (world.CarolingMonsterKillCount >= 5))) break;
                            if (sfcSocial)
                            {
                                MonMapIDs = resObj[2].split(",");
                                for (id in MonMapIDs)
                                {
                                    Mon = world.getMonster(MonMapIDs[id]);
                                    monLeaf = world.monTree[MonMapIDs[id]];
                                    if ((((((!(Mon == null)) && (!(Mon.pMC == null))) && (!(monLeaf == null))) && (!(Mon.objData == null))) && (Mon.objData.strFrame == world.strFrame)))
                                    {
                                        monLeaf.targets = {};
                                        strMonName = "";
                                        if (Number(world.objExtra["bMonName"]) == 1)
                                        {
                                            rand = int(Math.round((Math.random() * (world.chaosNames.length - 1))));
                                            if (world.chaosNames[rand] == world.myAvatar.objData.strUsername)
                                            {
                                                rand = ((rand == 0) ? ((rand = (rand + 1)), rand) : ((rand = (rand - 1)), rand));
                                            };
                                            strMonName = world.chaosNames[rand];
                                        };
                                        Mon.pMC.respawn(strMonName);
                                        Mon.pMC.x = Mon.pMC.ox;
                                        Mon.pMC.y = Mon.pMC.oy;
                                        if (((Mon.objData.bRed == 1) && (world.myAvatar.dataLeaf.intState > 0)))
                                        {
                                            world.aggroMon(MonMapIDs[id]);
                                        };
                                    };
                                };
                            };
                            break;
                        case "resTimed":
                            if ((((resObj.length > 2) && (!(String(resObj[2]) == null))) && (!(String(resObj[3]) == null))))
                            {
                                world.moveToCell(String(resObj[2]), String(resObj[3]));
                            }
                            else
                            {
                                world.moveToCell(world.spawnPoint.strFrame, world.spawnPoint.strPad);
                            };
                            world.map.transform.colorTransform = world.defaultCT;
                            world.CHARS.transform.colorTransform = world.defaultCT;
                            break;
                        case "exitArea":
                            uid = int(resObj[2]);
                            unm = String(resObj[3]);
                            avt = world.avatars[uid];
                            delete world.uoTree[unm];
                            if (avt != null)
                            {
                                if (((!(world.myAvatar == null)) && (avt == world.myAvatar.target)))
                                {
                                    world.setTarget(null);
                                };
                                world.destroyAvatar(uid);
                            };
                            try
                            {
                                world.manageAreaUser(unm, "-");
                                if (world.isPartyMember(unm))
                                {
                                    world.updatePartyFrame({
                                        "unm":unm,
                                        "range":false
                                    });
                                };
                                if (ui.mcInterface.areaList.currentLabel == "hold")
                                {
                                    areaListGet();
                                };
                            }
                            catch(eEA:Error)
                            {
                                trace(("[Resp] ERR exitArea post: " + eEA.message));
                            };
                            break;
                        case "uotls":
                            o = {};
                            a = resObj[3].split(",");
                            i = 0;
                            while (i < a.length)
                            {
                                kv = a[i].split(":");
                                o[kv[0]] = kv[1];
                                i = (i + 1);
                            };
                            userTreeWrite(String(resObj[2]), o);
                            if (ui.mcInterface.areaList.currentLabel == "hold")
                            {
                                areaListGet();
                            };
                            break;
                        case "mtls":
                            o = {};
                            a = resObj[3].split(",");
                            i = 0;
                            while (i < a.length)
                            {
                                kv = a[i].split(":");
                                o[kv[0]] = kv[1];
                                i = (i + 1);
                            };
                            monsterTreeWrite(int(resObj[2]), o);
                            break;
                        case "spcs":
                            MonMapID = int(resObj[2]);
                            MonID = int(resObj[3]);
                            monLeaf = world.monTree[MonMapID];
                            newmon = {};
                            i = 0;
                            while (i < world.mondef.length)
                            {
                                if (world.mondef[i].MonID == MonID)
                                {
                                    newmon = world.mondef[i];
                                    i = world.mondef.length;
                                };
                                i = (i + 1);
                            };
                            monLeaf.intHP = 0;
                            monLeaf.intMP = 0;
                            monLeaf.intHPMax = newmon.intHPMax;
                            monLeaf.intMPMax = newmon.intMPMax;
                            monLeaf.intState = 0;
                            monLeaf.iLvl = newmon.iLvl;
                            monLeaf.MonID = MonID;
                            cluster = world.getMonsterCluster(MonMapID);
                            i = 0;
                            while (i < cluster.length)
                            {
                                clMon = cluster[i];
                                if (monLeaf.MonID == clMon.objData.MonID)
                                {
                                    if (((monLeaf.strFrame == world.strFrame) && (!(clMon.pMC == null))))
                                    {
                                        world.CHARS.addChild(clMon.pMC);
                                    };
                                    clMon.dataLeaf = monLeaf;
                                }
                                else
                                {
                                    if (((monLeaf.strFrame == world.strFrame) && (!(clMon.pMC == null))))
                                    {
                                        world.TRASH.addChild(clMon.pMC);
                                    };
                                    clMon.dataLeaf = null;
                                };
                                i = (i + 1);
                            };
                            break;
                        case "cc":
                            strMsg = chatF.getCCText(resObj[2]);
                            unm = String(resObj[3]);
                            if (chatF.ignoreList.data.users != undefined)
                            {
                                if (chatF.ignoreList.data.users.indexOf(unm) > -1)
                                {
                                    filter = 1;
                                };
                            };
                            if (filter == 0)
                            {
                                chatF.pushMsg("zone", strMsg, unm, "", 0);
                            };
                            break;
                        case "emotea":
                            strLabel = String(resObj[2]);
                            uid = int(resObj[3]);
                            pMC = world.getMCByUserID(uid);
                            if (pMC != null)
                            {
                                pMC.mcChar.gotoAndPlay(strToProperCase(strLabel));
                            };
                            break;
                        case "em":
                            unm = String(resObj[2]);
                            msg = chatF.cleanStr(String(resObj[3]));
                            while (msg.indexOf("  ") > -1)
                            {
                                msg = msg.split("  ").join(" ");
                            };
                            msg = chatF.cleanChars(msg);
                            trace(((("[Resp] em recv: " + unm) + " :: ") + msg));
                            msgT = stripWhiteStrict(msg.toLowerCase());
                            if (chatF.strContains(msgT, chatF.illegalStrings))
                            {
                                silentMute = 1;
                            };
                            if (((!(silentMute)) && (msg.length > 0)))
                            {
                                chatF.pushMsg("event", msg, unm, "", 0);
                            };
                            break;
                        case "chatm":
                            str = String(resObj[2]);
                            str = chatF.cleanStr(str, true, false, Boolean(int(resObj[6])));
                            unm = String(resObj[3]);
                            uid = int(resObj[4]);
                            rmId = int(resObj[5]);
                            typ = str.substr(0, str.indexOf("~"));
                            msg = str.substr((str.indexOf("~") + 1));
                            msg = chatF.cleanChars(msg);
                            if (chatF.ignoreList.data.users != undefined)
                            {
                                if (chatF.ignoreList.data.users.indexOf(unm.toLowerCase()) > -1)
                                {
                                    filter = 1;
                                };
                            };
                            if (!filter)
                            {
                                chatF.pushMsg(typ, msg, ((unm.toLowerCase() == unm) ? (unm.charAt(0).toUpperCase() + unm.slice(1)) : unm), uid, 0, int(resObj[6]));
                            };
                            break;
                        case "whisper":
                            typ = "whisper";
                            msg = resObj[2];
                            snd = String(resObj[3]);
                            rcp = String(resObj[4]);
                            org = resObj[5];
                            msg = chatF.cleanStr(msg);
                            msg = chatF.cleanChars(msg);
                            silentMute = 0;
                            if (msg.indexOf(":=sm") > -1)
                            {
                                msg = msg.substr(0, msg.indexOf(":=sm"));
                                if (unm != sfc.myUserName)
                                {
                                    silentMute = 1;
                                };
                            };
                            if (chatF.ignoreList.data.users != undefined)
                            {
                                if (chatF.ignoreList.data.users.indexOf(snd.toLowerCase()) > -1)
                                {
                                    filter = 1;
                                };
                            };
                            if (((!(filter)) && ((!(silentMute)) || ((silentMute) && (snd == rcp)))))
                            {
                                if (snd.toLowerCase() != sfc.myUserName.toLowerCase())
                                {
                                    chatF.pmSourceA = [snd];
                                    if (chatF.pmSourceA.length > 20)
                                    {
                                        chatF.pmSourceA.splice(0, (chatF.pmSourceA.length - 20));
                                    };
                                };
                                if (org == 1)
                                {
                                    chatF.pushMsg(typ, msg, snd, rcp, 0);
                                    chatF.pushMsg(typ, msg, snd, rcp, 1);
                                }
                                else
                                {
                                    chatF.pushMsg(typ, msg, snd, rcp, org, int(resObj[6]));
                                };
                            };
                            break;
                        case "mute":
                            chatF.muteMe(int(resObj[2]));
                            break;
                        case "unmute":
                            chatF.unmuteMe();
                            break;
                        case "mvna":
                            if (((world.uoTree[sfc.myUserName].freeze == null) || (!(world.uoTree[sfc.myUserName].freeze))))
                            {
                                world.uoTree[sfc.myUserName].freeze = true;
                            };
                            break;
                        case "mvnb":
                            if (world.uoTree[sfc.myUserName].freeze != null)
                            {
                                delete world.uoTree[sfc.myUserName].freeze;
                            };
                            break;
                        case "gtc":
                            if (((!(String(resObj[2]) == null)) && (!(String(resObj[3]) == null))))
                            {
                                world.moveToCell(String(resObj[2]), String(resObj[3]));
                            };
                            break;
                        case "mtcid":
                            if (resObj.length > 2)
                            {
                                world.moveToCellByIDb(Number(resObj[2]));
                            };
                            if (resObj[3] != null)
                            {
                                mtcidNow = Number(resObj[3]);
                                trace(("[Resp] mtcid: " + mtcidNow));
                            };
                            break;
                        case "hi":
                            trace("[Resp] ping response: unlocking actions, canceling logout timer");
                            world.connMsgOut = false;
                            world.connTestTimer.reset();
                            world.unlockActions();
                            break;
                        case "Dragon Buff":
                            world.map.doDragonBuff();
                            break;
                        case "trap door":
                            world.map.doTrapDoor(resObj[2]);
                            break;
                        case "gMOTD":
                            world.myAvatar.objData.guild.MOTD = resObj[2];
                            break;
                        case "buyGSlots":
                            slots = int(resObj[2]);
                            if (!isNaN(slots))
                            {
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - (slots * 200));
                            };
                            if (world.myAvatar.objData != null)
                            {
                                world.myAvatar.updateGuildInfo();
                            };
                            break;
                        case "gRename":
                            world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - 1000);
                            break;
                        case "fbRes":
                            if (resObj[4] != null)
                            {
                                typ = "warning";
                                msg = resObj[4];
                                msg = chatF.cleanChars(msg);
                                msg = chatF.cleanStr(msg);
                                chatF.pushMsg(typ, msg, "SERVER", "", 0);
                            };
                            break;
                        case "elmSwitch":
                            try
                            {
                                world.map.setupElement(String(resObj[2]));
                            }
                            catch(e)
                            {
                                trace(("[Resp] ERR elmSwitch: " + e));
                            };
                    };
                };
                if (protocol == "json")
                {
                    cmd = resObj.cmd;
                    if (resObj.procs != null)
                    {
                        mergeProcs(resObj.procs);
                    };
                    if (sfc.debug)
                    {
                        trace(("[Resp] json: " + cmd));
                    };
                    strF = "";
                    switch (cmd)
                    {
                        default:
                            trace(("[Resp] ERR unhandled json cmd: " + cmd));
                            break;
                        case "cvu":
                            updateCoreValues(resObj.o);
                            break;
                        case "friendshipStats":
                            intf = getInterface("friendship_ui");
                            if (intf != null)
                            {
                                intf = intf.getChildAt(0);
                                intf.InitInterface(resObj);
                            };
                            break;
                        case "friendshipInfo":
                            intf = getInterface("friendship_engine");
                            if (intf != null)
                            {
                                intf = intf.getChildAt(0);
                                intf.FinalizeConvo(resObj);
                            };
                            break;
                        case "friendshipGift":
                            intf = getInterface("friendship_engine");
                            if (intf != null)
                            {
                                intf = intf.getChildAt(0);
                                intf.FinalizeGift(resObj);
                            };
                            break;
                        case "friendshipTalk":
                            intf = getInterface("friendship_engine");
                            if (intf != null)
                            {
                                intf = intf.getChildAt(0);
                                intf.FinalizeTalk(resObj);
                            };
                            break;
                        case "friendshipChoice":
                            intf = getInterface("friendship_engine");
                            if (intf != null)
                            {
                                intf = intf.getChildAt(0);
                                intf.FinalizeChoice(resObj);
                            };
                            break;
                        case "addLoadout":
                            if (!resObj.success)
                            {
                                MsgBox.notify(resObj.msg);
                            }
                            else
                            {
                                intf = getInterface("outfitSets");
                                if (intf != null)
                                {
                                    intf = intf.getChildAt(0);
                                    intf.onServerResponseUpdate();
                                };
                            };
                            break;
                        case "removeLoadout":
                            if (!resObj.success)
                            {
                                MsgBox.notify(resObj.msg);
                            }
                            else
                            {
                                intf = getInterface("outfitSets");
                                if (intf != null)
                                {
                                    intf = intf.getChildAt(0);
                                    intf.onServerResponseRemove(resObj.setName);
                                };
                            };
                            break;
                        case "wearItem":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (avt != null)
                            {
                                if (((!(avt.pMC == null)) && (!(avt.objData == null))))
                                {
                                    if (!avt.objData.eqp[resObj.sES])
                                    {
                                        avt.objData.eqp[resObj.sES] = {};
                                    };
                                    avt.objData.eqp[resObj.sES].sFile = ((resObj.sFile == "undefined") ? "" : resObj.sFile);
                                    avt.objData.eqp[resObj.sES].sLink = resObj.sLink;
                                    avt.objData.eqp[resObj.sES].sType = (((resObj.ItemID == 156) || (resObj.ItemID == 12583)) ? "Unarmed" : resObj.sType);
                                    avt.loadMovieAtES(resObj.sES, avt.objData.eqp[resObj.sES].sFile, avt.objData.eqp[resObj.sES].sLink);
                                };
                                if (avt.isMyAvatar)
                                {
                                    if (!resObj.success)
                                    {
                                        MsgBox.notify(resObj.msg);
                                    };
                                    avt.wearItem(resObj.ItemID);
                                    if (MovieClip(ui.mcPopup.getChildByName("mcInventory")) != null)
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                    };
                                };
                            };
                            break;
                        case "unwearItem":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (avt != null)
                            {
                                if (((!(avt.pMC == null)) && (!(avt.objData == null))))
                                {
                                    if (avt.isMyAvatar)
                                    {
                                        avt.unwearItem(resObj.ItemID);
                                    };
                                    if (resObj.hasOwnProperty("bRemove"))
                                    {
                                        delete avt.objData.eqp[resObj.sES];
                                        avt.unloadMovieAtES(resObj.sES);
                                    }
                                    else
                                    {
                                        avt.objData.eqp[resObj.sES].sFile = ((resObj.sFile == "undefined") ? "" : resObj.sFile);
                                        avt.objData.eqp[resObj.sES].sLink = resObj.sLink;
                                        avt.objData.eqp[resObj.sES].sType = resObj.sType;
                                        avt.loadMovieAtES(resObj.sES, avt.objData.eqp[resObj.sES].sFile, avt.objData.eqp[resObj.sES].sLink);
                                    };
                                };
                                if (avt.isMyAvatar)
                                {
                                    if (!resObj.success)
                                    {
                                        MsgBox.notify(resObj.msg);
                                    };
                                    if (MovieClip(ui.mcPopup.getChildByName("mcInventory")) != null)
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                    };
                                };
                            };
                            break;
                        case "wearLoadout":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (avt != null)
                            {
                                if (((!(avt.pMC == null)) && (!(avt.objData == null))))
                                {
                                    arrWearableSpots = ["Weapon", "he", "ba", "co"];
                                    for each (spot in arrWearableSpots)
                                    {
                                        if (avt.isMyAvatar)
                                        {
                                            avt.unwearItemAtES(spot);
                                        };
                                        costumeItem = resObj.costume[spot];
                                        if (costumeItem)
                                        {
                                            if (!avt.objData.eqp[spot])
                                            {
                                                avt.objData.eqp[spot] = {};
                                            };
                                            avt.objData.eqp[spot].sFile = ((costumeItem.sFile == "undefined") ? "" : costumeItem.sFile);
                                            avt.objData.eqp[spot].sLink = costumeItem.sLink;
                                            avt.objData.eqp[spot].sType = costumeItem.sType;
                                            avt.loadMovieAtES(spot, avt.objData.eqp[spot].sFile, avt.objData.eqp[spot].sLink);
                                            if (avt.isMyAvatar)
                                            {
                                                avt.wearItem(costumeItem.ItemID);
                                            };
                                        };
                                    };
                                };
                                if (avt.isMyAvatar)
                                {
                                    if (!resObj.success)
                                    {
                                        MsgBox.notify(resObj.msg);
                                    };
                                };
                            };
                            break;
                        case "savePrefs":
                            if (resObj.msg != "")
                            {
                                MsgBox.notify(resObj.msg);
                            };
                            switch (resObj.section)
                            {
                                case "boosts":
                                    break;
                                case "loadouts":
                                    break;
                                case "prefs":
                                    break;
                            };
                            break;
                        case "loadPrefs":
                            if (resObj.success)
                            {
                                world.objInfo["customs"] = resObj.result;
                            };
                            break;
                        case "acceptQuest":
                            mcQFrame = getInstanceFromModalStack("QFrameMC");
                            if (!resObj.bSuccess)
                            {
                                MsgBox.notify(resObj.msg);
                                world.abandonQuest(resObj.QuestID);
                                mcQFrame = getInstanceFromModalStack("QFrameMC");
                                if (mcQFrame)
                                {
                                    mcQFrame.mc.cnt.gotoAndPlay("intro");
                                };
                            }
                            else
                            {
                                if (mcQFrame)
                                {
                                    mcQFrame.mc.cnt.gotoAndPlay("back");
                                };
                            };
                            break;
                        case "afkGameResponse":
                            world.objResponse["afkGameResponse"] = resObj;
                            world.dispatchEvent(new Event("afkGameResponse"));
                            break;
                        case "who":
                            ulo = {};
                            ulo.typ = "userListA";
                            ulo.ul = resObj.users;
                            ui.mcOFrame.fOpenWith(ulo);
                            break;
                        case "al":
                            areaListShow(resObj);
                            break;
                        case "getinfo":
                            for (prop in resObj)
                            {
                                if (prop != "cmd")
                                {
                                    trace(((("[Resp] getinfo " + prop) + ": ") + resObj[prop]));
                                };
                            };
                            break;
                        case "reloadmap":
                            if (world.strMapName == resObj.sName)
                            {
                                world.setMapEvents(null);
                                world.strMapFileName = resObj.sFileName;
                                world.reloadCurrentMap();
                            };
                            break;
                        case "moveToArea":
                            if (world.objResponse["loadWarVars"] == null)
                            {
                                world.sendWarVarsRequest();
                            };
                            if (world.ldr_House.hasEventListener(Event.COMPLETE))
                            {
                                world.ldr_House.close();
                                world.ldr_House.contentLoaderInfo.removeEventListener(Event.COMPLETE, world.onHouseItemComplete);
                                world.ldr_House.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, world.onHouseItemError);
                            };
                            if (((resObj.areaName.toLowerCase().indexOf("battleodium") == 0) || (resObj.areaName.toLowerCase().indexOf("greyguard") == 0)))
                            {
                                if (getInterface("friendship_engine") == null)
                                {
                                    trace("[Resp] loading friendship engine");
                                    requestInterface("friendship/friendship_engine.swf", "friendship_engine");
                                };
                            };
                            if (((resObj.areaName.toLowerCase().indexOf("magicmeadow") == 0) || (resObj.areaName.toLowerCase().indexOf("magicmeaderp") == 0)))
                            {
                                if (getInterface("pony_engine") == null)
                                {
                                    trace("[Resp] loading pony engine");
                                    requestInterface("ponyvspony/pony_engine.swf", "pony_engine");
                                }
                                else
                                {
                                    world.myAvatar.swapMorphs(true);
                                };
                            }
                            else
                            {
                                if (getInterface("pony_engine") != null)
                                {
                                    world.myAvatar.swapMorphs(false);
                                };
                            };
                            if (((resObj.areaName.indexOf("battleon") > -1) && (resObj.areaName.indexOf("battleontown") < 0)))
                            {
                                world.rootClass.openMenu();
                                world.rootClass.firstMenu = false;
                            }
                            else
                            {
                                if (!world.rootClass.firstMenu)
                                {
                                    world.rootClass.menuClose();
                                };
                            };
                            if (resObj.strMapName == "trickortreat")
                            {
                                world.TrickOrTreatMonsterDead = false;
                            }
                            else
                            {
                                if (resObj.strMapName == "caroling")
                                {
                                    world.CarolingMonsterKillCount = 0;
                                };
                            };
                            world.mapLoadInProgress = true;
                            world.strAreaName = resObj.areaName;
                            world.initObjExtra(resObj.sExtra);
                            world.areaUsers = new Vector.<String>();
                            myLeaf = null;
                            world.modID = -1;
                            if (world.uoTreeLeaf(sfc.myUserName) != null)
                            {
                                myLeaf = copyObj(world.uoTreeLeaf(sfc.myUserName));
                            };
                            world.uoTree = new Dictionary(true);
                            if (myLeaf != null)
                            {
                                world.uoTree[sfc.myUserName] = myLeaf;
                            };
                            if (resObj.monName != null)
                            {
                                world.chaosNames = resObj.monName.split(",");
                            };
                            if (resObj.pvpTeam != null)
                            {
                                if (myLeaf != null)
                                {
                                    myLeaf.pvpTeam = resObj.pvpTeam;
                                };
                                world.bPvP = true;
                                ui.mcPortrait.pvpIcon.visible = true;
                                ui.mcPortrait.partyLead.y = 18;
                                world.setPVPFactionData(resObj.PVPFactions);
                                if (world.objExtra["bChaos"] == null)
                                {
                                    updatePVPScore(resObj.pvpScore);
                                    showPVPScore();
                                };
                            }
                            else
                            {
                                ui.mcPortrait.pvpIcon.visible = false;
                                ui.mcPortrait.partyLead.y = 0;
                                if (myLeaf != null)
                                {
                                    delete myLeaf.pvpTeam;
                                };
                                world.bPvP = false;
                                hidePVPScore();
                                world.setPVPFactionData(null);
                            };
                            if (resObj.pvpScore != null)
                            {
                                updatePVPScore(resObj.pvpScore);
                            };
                            if (resObj.auDesc != null)
                            {
                                for (auD in resObj.auDesc)
                                {
                                    world.auraDescs[auD] = resObj.auDesc[auD];
                                };
                            };
                            bi = 0;
                            while (bi < resObj.uoBranch.length)
                            {
                                branchA = resObj.uoBranch[bi];
                                unm = branchA.uoName;
                                uoLeaf = {};
                                for (s in branchA)
                                {
                                    nam = s;
                                    val = branchA[s];
                                    if ((((((nam.toLowerCase().indexOf("int") > -1) || (nam.toLowerCase() == "tx")) || (nam.toLowerCase() == "ty")) || (nam.toLowerCase() == "sp")) || (nam.toLowerCase() == "pvpTeam")))
                                    {
                                        val = int(val);
                                    };
                                    uoLeaf[nam] = val;
                                };
                                if (unm != sfc.myUserName)
                                {
                                    for each (uAura in uoLeaf.auras)
                                    {
                                        uAura.casterType = null;
                                        uAura.casterId = null;
                                    };
                                    uoLeaf.auras = [];
                                };
                                uoLeaf.targets = {};
                                seedAu = (uoLeaf.au as Array);
                                delete uoLeaf.au;
                                world.uoTreeLeafSet(unm, uoLeaf);
                                world.hudAuraSeed(world.uoTree[String(unm).toLowerCase()], seedAu);
                                world.manageAreaUser(unm, "+");
                                bi = (bi + 1);
                            };
                            world.monTree = {};
                            world.monsters = new Vector.<Avatar>();
                            bi = 0;
                            while (bi < resObj.monBranch.length)
                            {
                                branchA = resObj.monBranch[bi];
                                monLeaf = {};
                                mID = "1";
                                for (s in branchA)
                                {
                                    nam = s;
                                    val = branchA[s];
                                    if (nam.toLowerCase().indexOf("monmapid") > -1)
                                    {
                                        mID = val;
                                    };
                                    if ((((nam.toLowerCase().indexOf("int") > -1) || (nam.toLowerCase().indexOf("monid") > -1)) || (nam.toLowerCase().indexOf("monmapid") > -1)))
                                    {
                                        val = Number(val);
                                    };
                                    monLeaf[nam] = val;
                                };
                                monLeaf.auras = [];
                                monLeaf.targets = {};
                                monLeaf.strBehave = "walk";
                                if (monLeaf.au != null)
                                {
                                    world.hudAuraSeed(monLeaf, (monLeaf.au as Array));
                                    delete monLeaf.au;
                                };
                                world.monTree[mID] = monLeaf;
                                bi = (bi + 1);
                            };
                            if (("event" in resObj))
                            {
                                world.setMapEvents(resObj.event);
                            }
                            else
                            {
                                world.setMapEvents(null);
                            };
                            if (("cellMap" in resObj))
                            {
                                world.setCellMap(resObj.cellMap);
                            }
                            else
                            {
                                world.setCellMap(null);
                            };
                            try
                            {
                                if (world.strFrame != "")
                                {
                                    world.exitCell();
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea exitCell: " + e.message));
                            };
                            try
                            {
                                world.cleanupMap();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea cleanupMap: " + e.message));
                            };
                            try
                            {
                                world.killLoaders();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea killLoaders: " + e.message));
                            };
                            try
                            {
                                world.clearMonstersAndProps();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea clearMonstersAndProps: " + e.message));
                            };
                            try
                            {
                                world.clearAllAvatars();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea clearAllAvatars: " + e.message));
                            };
                            try
                            {
                                ldrMC.closeHistory();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea closeHistory: " + e.message));
                            };
                            try
                            {
                                if (((!(mcExtSWF == null)) && (mcExtSWF.numChildren > 0)))
                                {
                                    clearExternamSWF();
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea clearExternamSWF: " + e.message));
                            };
                            pendingSelfInitData = null;
                            world.avatars[sfc.myUserId] = world.myAvatar;
                            world.strMapName = resObj.strMapName;
                            world.strMapFileName = resObj.strMapFileName;
                            world.intType = resObj.intType;
                            world.intKillCount = resObj.intKillCount;
                            world.objLock = ((resObj.objLock != null) ? resObj.objLock : null);
                            world.mondef = resObj.mondef;
                            world.mondefMap = {};
                            if (resObj.mondef != null)
                            {
                                mi = 0;
                                while (mi < resObj.mondef.length)
                                {
                                    world.mondefMap[resObj.mondef[mi].MonID] = resObj.mondef[mi];
                                    mi = (mi + 1);
                                };
                            };
                            world.monmap = resObj.monmap;
                            world.curRoom = Number(resObj.areaId);
                            world.actionResultsMon = new Vector.<Object>();
                            world.actionResults = new Vector.<Object>();
                            world.actionResultsAura = new Vector.<Object>();
                            world.mapBoundsMC = null;
                            chatF.chn.zone.rid = world.curRoom;
                            try
                            {
                                if (("houseData" in resObj))
                                {
                                    world.initHouseData(resObj.houseData);
                                }
                                else
                                {
                                    world.initHouseData(null);
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea initHouseData: " + e.message));
                            };
                            try
                            {
                                world.updatePartyFrame();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea updatePartyFrame: " + e.message));
                            };
                            try
                            {
                                world.clearLoaders();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR moveToArea clearLoaders: " + e.message));
                            };
                            s = String(resObj.strMapFileName).toLowerCase();
                            world.loadMap(s);
                            elmType = resObj.elmType;
                            if (world.rootClass.hasPreviewed)
                            {
                                for (psES in world.myAvatar.objData.eqp)
                                {
                                    if (world.myAvatar.objData.eqp[psES].wasCreated)
                                    {
                                        delete world.myAvatar.objData.eqp[psES];
                                        world.myAvatar.unloadMovieAtES(psES);
                                    }
                                    else
                                    {
                                        if (world.myAvatar.objData.eqp[psES].isPreview)
                                        {
                                            if (psES == "pe")
                                            {
                                                if (world.myAvatar.objData.eqp["pe"])
                                                {
                                                    world.myAvatar.unloadPet();
                                                };
                                            };
                                            world.myAvatar.objData.eqp[psES].sType = world.myAvatar.objData.eqp[psES].oldType;
                                            world.myAvatar.objData.eqp[psES].sFile = world.myAvatar.objData.eqp[psES].oldFile;
                                            world.myAvatar.objData.eqp[psES].sLink = world.myAvatar.objData.eqp[psES].oldLink;
                                            world.myAvatar.loadMovieAtES(psES, world.myAvatar.objData.eqp[psES].oldFile, world.myAvatar.objData.eqp[psES].oldLink);
                                            world.myAvatar.objData.eqp[psES].isPreview = null;
                                        };
                                    };
                                };
                                world.rootClass.hasPreviewed = false;
                            };
                            if (((((world.myAvatar) && (world.myAvatar.items)) && (world.myAvatar.items.length > 0)) && (litePreference.data.bCharSelect)))
                            {
                                saveChar();
                            };
                            break;
                        case "initUserData":
                            applyInitUserData(resObj);
                            break;
                        case "initUserDatas":
                            a = resObj.a;
                            i = 0;
                            while (i < a.length)
                            {
                                o = a[i];
                                try
                                {
                                    avt = world.getAvatarByUserID(o.uid);
                                    uoLeaf = ((avt != null) ? avt.dataLeaf : null);
                                    if (((!(avt == null)) && (!(uoLeaf == null))))
                                    {
                                        avt.initAvatar({"data":o.data});
                                        if (((avt.isMyAvatar) && ((avt.items == null) || (avt.items.length < 1))))
                                        {
                                            avt.objData.strHomeTown = avt.objData.strMapName;
                                            world.getInventory(o.uid);
                                            try
                                            {
                                                world.initAchievements();
                                                readIA1Preferences();
                                                loadGameMenu();
                                                if (avt.objData.guild != null)
                                                {
                                                    chatF.chn.guild.act = 1;
                                                    if (String(avt.objData.guild.MOTD) != "undefined")
                                                    {
                                                        chatF.pushMsg("guild", ("Message of the day: " + String(avt.objData.guild.MOTD)), "SERVER", "", 0);
                                                    };
                                                };
                                                if (Game.serverFilePath.indexOf("content.aq.com") == -1)
                                                {
                                                    world.rootClass.extCall.showIt("login");
                                                };
                                                if (avt.objData.iUpg > 0)
                                                {
                                                    if (avt.objData.iUpgDays < 0)
                                                    {
                                                        chatF.pushMsg("moderator", "Your membership has expired. Please visit our website to renew your membership.", "SERVER", "", 0);
                                                    }
                                                    else
                                                    {
                                                        if (avt.objData.iUpgDays < 7)
                                                        {
                                                            chatF.pushMsg("moderator", (("Your membership will expire in " + (Number(avt.objData.iUpgDays) + 1)) + " days. Please visit our website to renew your membership."), "SERVER", "", 0);
                                                        };
                                                    };
                                                };
                                                if (((!(avt.objData.dRefReset == null)) && ((avt.objData.iRefGold > 0) || (avt.objData.iRefExp > 0))))
                                                {
                                                    modalRR = new ModalMC();
                                                    modalORR = {};
                                                    modalORR.strBody = (((("You earned <font color='#FFCC00'><b>" + Math.ceil(avt.objData.iRefGold)) + " Gold</b></font> and <font color='#990099'><b>") + Math.ceil(avt.objData.iRefExp)) + " XP</b></font><br/> from Referred Friends.");
                                                    modalORR.callback = world.sendRewardReferralRequest;
                                                    modalORR.btns = "mono";
                                                    ui.ModalStack.addChild(modalRR);
                                                    modalRR.init(modalORR);
                                                };
                                                updateXPBar();
                                                setGoldDisplay(avt.objData.intGold);
                                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                                {
                                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                                };
                                            }
                                            catch(eUI2:Error)
                                            {
                                                debugMessage(("initUserDatas ui: " + eUI2.message));
                                            };
                                        };
                                    };
                                }
                                catch(e:Error)
                                {
                                    trace(("[Resp] ERR initUserDatas: " + e.message));
                                };
                                i = (i + 1);
                            };
                            break;
                        case "changeColor":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (((!(avt == null)) && (avt.bitData)))
                            {
                                if (avt.isMyAvatar)
                                {
                                    showPortrait(avt);
                                };
                                if (resObj.HairID != null)
                                {
                                    avt.objData.HairID = resObj.HairID;
                                    avt.objData.strHairName = resObj.strHairName;
                                    avt.objData.strHairFilename = resObj.strHairFilename;
                                    if (((!(avt.pMC == null)) && (!(avt.pMC.stage == null))))
                                    {
                                        avt.pMC.loadHair();
                                    };
                                };
                                avt.objData.intColorSkin = resObj.intColorSkin;
                                avt.objData.intColorHair = resObj.intColorHair;
                                avt.objData.intColorEye = resObj.intColorEye;
                                if (((!(avt.pMC == null)) && (!(avt.pMC.stage == null))))
                                {
                                    avt.pMC.updateColor();
                                };
                            }
                            else
                            {
                                trace(("[Resp] ERR changeColor: avatar not ready, uid " + resObj.uid));
                            };
                            break;
                        case "changeArmorColor":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (((!(avt == null)) && (avt.bitData)))
                            {
                                avt.objData.intColorBase = resObj.intColorBase;
                                avt.objData.intColorTrim = resObj.intColorTrim;
                                avt.objData.intColorAccessory = resObj.intColorAccessory;
                                if (((!(avt.pMC == null)) && (!(avt.pMC.stage == null))))
                                {
                                    avt.pMC.updateColor();
                                };
                            }
                            else
                            {
                                trace(("[Resp] ERR changeArmorColor: avatar not ready, uid " + resObj.uid));
                            };
                            break;
                        case "balance":
                            if (resObj.intExp != null)
                            {
                                world.myAvatar.objData.intExp = resObj.intExp;
                                updateXPBar();
                            };
                            if (resObj.intGold != null)
                            {
                                world.myAvatar.objData.intGold = resObj.intGold;
                                setGoldDisplay(world.myAvatar.objData.intGold);
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                };
                            };
                            if (resObj.intCoins != null)
                            {
                                world.myAvatar.objData.intCoins = resObj.intCoins;
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                };
                            };
                            break;
                        case "addGoldExp":
                            if (((!(resObj.intExp == null)) && (resObj.intExp > 0)))
                            {
                                if (bAnalyzer)
                                {
                                    if (bAnalyzer.isRunning())
                                    {
                                        bAnalyzer.addExp(resObj.intExp);
                                    };
                                };
                                deltaXP = resObj.intExp;
                                world.myAvatar.objData.intExp = (world.myAvatar.objData.intExp + deltaXP);
                                updateXPBar();
                                xp = new xpDisplay();
                                xp.t.ti.text = (deltaXP + " xp");
                                xpB = null;
                                if (("bonusExp" in resObj))
                                {
                                    xpB = new xpDisplayBonus();
                                    xpB.t.ti.text = String((("+ " + resObj.bonusExp) + " xp!"));
                                    xp.t.ti.text = ((deltaXP - resObj.bonusExp) + " xp");
                                };
                                if (((!(resObj.typ == null)) && (resObj.typ == "m")))
                                {
                                    Mon = world.getMonster(resObj.id);
                                    xp.x = Mon.pMC.mcChar.x;
                                    xp.y = (Mon.pMC.mcChar.y - 40);
                                    Mon.pMC.addChild(xp);
                                    if (xpB != null)
                                    {
                                        xpB.x = xp.x;
                                        xpB.y = xp.y;
                                        Mon.pMC.addChild(xpB);
                                    };
                                }
                                else
                                {
                                    xp.x = world.myAvatar.pMC.mcChar.x;
                                    xp.y = (world.myAvatar.pMC.pname.y + 10);
                                    world.myAvatar.pMC.addChild(xp);
                                    if (xpB != null)
                                    {
                                        xpB.x = xp.x;
                                        xpB.y = xp.y;
                                        world.myAvatar.pMC.addChild(xpB);
                                    };
                                };
                            };
                            if (((!(resObj.intGold == null)) && (resObj.intGold > 0)))
                            {
                                if (bAnalyzer)
                                {
                                    if (bAnalyzer.isRunning())
                                    {
                                        bAnalyzer.addGold(resObj.intGold);
                                    };
                                };
                                mixer.playSound("Coins");
                                deltaGold = resObj.intGold;
                                world.myAvatar.objData.intGold = (world.myAvatar.objData.intGold + resObj.intGold);
                                setGoldDisplay(world.myAvatar.objData.intGold);
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                };
                                gold = new goldDisplay();
                                gold.t.ti.text = (deltaGold + " g");
                                gold.tMask.ti.text = (deltaGold + " g");
                                if (((!(resObj.typ == null)) && (resObj.typ == "m")))
                                {
                                    Mon = world.getMonster(resObj.id);
                                    gold.x = Mon.pMC.mcChar.x;
                                    gold.y = (Mon.pMC.mcChar.y - 20);
                                    Mon.pMC.addChild(gold);
                                }
                                else
                                {
                                    gold.x = world.myAvatar.pMC.mcChar.x;
                                    gold.y = (world.myAvatar.pMC.pname.y - 30);
                                    world.myAvatar.pMC.addChild(gold);
                                };
                            };
                            if (resObj.iCP != null)
                            {
                                deltaCP = resObj.iCP;
                                world.myAvatar.objData.iCP = (world.myAvatar.objData.iCP + deltaCP);
                                world.myAvatar.updateArmorRep();
                                iRank = world.myAvatar.objData.iRank;
                                world.myAvatar.updateRep();
                                if (iRank != world.myAvatar.objData.iRank)
                                {
                                    world.myAvatar.rankUp(world.myAvatar.objData.strClassName, world.myAvatar.objData.iRank);
                                    FB_showFeedDialog("Rank Up!", (((("reached Rank " + world.myAvatar.objData.iRank) + " ") + world.myAvatar.objData.strClassName) + " in AQWorlds!"), "aqw-rankup.jpg");
                                };
                                txtBonusCP = "";
                                if (resObj.bonusCP == null)
                                {
                                    resObj.bonusCP = 0;
                                }
                                else
                                {
                                    txtBonusCP = ((" + " + resObj.bonusCP) + "(Bonus)");
                                };
                                chatF.pushMsg("server", ((((("Class Points for " + world.myAvatar.objData.strClassName) + " increased by ") + (deltaCP - resObj.bonusCP)) + txtBonusCP) + "."), "SERVER", "", 0);
                            };
                            if (resObj.FactionID != null)
                            {
                                if (resObj.bonusRep == null)
                                {
                                    resObj.bonusRep = 0;
                                };
                                world.myAvatar.addRep(resObj.FactionID, resObj.iRep, resObj.bonusRep);
                            };
                            break;
                        case "levelUp":
                            world.myAvatar.objData.intLevel = resObj.intLevel;
                            world.myAvatar.objData.intExpToLevel = resObj.intExpToLevel;
                            world.myAvatar.objData.intExp = resObj.xp;
                            updateXPBar();
                            showPortraitBox(world.myAvatar, ui.mcPortrait);
                            world.myAvatar.levelUp();
                            if (resObj.intLevel == 10)
                            {
                                world.rootClass.extCall.showIt("level10");
                            };
                            if (("updatePStats" in world.map))
                            {
                                world.map.updatePStats();
                            };
                            break;
                        case "loadInventoryBig":
                            trace("[Resp] loadInventoryBig");
                            applyPendingSelfInitData();
                            if (world.myAvatar == null)
                            {
                                world.myAvatar = world.getAvatarByUserID(sfc.myUserId);
                            };
                            if (world.myAvatar == null) break;
                            wasInvLoaded = world.myAvatar.invLoaded;
                            try
                            {
                                world.myAvatar.iBankCount = int(resObj.bankCount);
                            }
                            catch(e:Error)
                            {
                                debugMessage(("loadInventoryBig bankCount: " + e.message));
                            };
                            try
                            {
                                world.myAvatar.initInventory(resObj.items);
                            }
                            catch(e:Error)
                            {
                                debugMessage(("loadInventoryBig initInventory: " + e.message));
                            };
                            if (world.myAvatar.items == null)
                            {
                                world.myAvatar.items = [];
                            };
                            FavStore.load(gameSelf);
                            try
                            {
                                world.initHouseInventory({
                                    "sHouseInfo":world.myAvatar.objData.sHouseInfo,
                                    "items":resObj.hitems
                                });
                            }
                            catch(e:Error)
                            {
                                debugMessage(("loadInventoryBig house: " + e.message));
                            };
                            try
                            {
                                world.myAvatar.initFactions(resObj.factions);
                            }
                            catch(e:Error)
                            {
                                debugMessage(("loadInventoryBig factions: " + e.message));
                            };
                            try
                            {
                                world.myAvatar.initGuild(resObj.guild);
                            }
                            catch(e:Error)
                            {
                                debugMessage(("loadInventoryBig guild: " + e.message));
                            };
                            world.uiLock = false;
                            world.myAvatar.invLoaded = true;
                            if (world.myAvatar.FirstLoad)
                            {
                                world.myAvatar.checkLoadComplete();
                            };
                            try
                            {
                                world.myAvatar.calculateIntoBoosts();
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR loadInventoryBig calculateIntoBoosts: " + e.message));
                            };
                            if (!wasInvLoaded)
                            {
                                world.mapEventTrigger({"cmd":"userLoaded"});
                            };
                            world.myAvatar.checkItemAnimation();
                            adShown = false;
                            testDate = new Date();
                            if (!FacebookConnect.isLoggedIn)
                            {
                            };
                            if (((world.myAvatar.objData.iUpg < 1) && (!(world.map.noPopup == true))))
                            {
                                testDate.setDate((testDate.getDate() - 3));
                                if ((((world.myAvatar.objData.dCreated > testDate) && (world.myAvatar.objData.intHits > 1)) && (Math.random() < 0.2)))
                                {
                                    adShown = true;
                                    world.loadMovieFront("interface/DragonHeroOffer-28Feb13.swf", "Inline Asset");
                                };
                            };
                            if ((((world.myAvatar.objData.intActivationFlag == 1) && (world.myAvatar.objData.intHits < 16)) && (!(world.map.noPopup == true))))
                            {
                                if (((world.myAvatar.objData.intHits == 5) || (world.myAvatar.objData.intHits == 15)))
                                {
                                    world.loadMovieFront("interface/ConfirmedEmailPopup.swf", "Inline Asset");
                                };
                            };
                            break;
                        case "friends":
                            world.myAvatar.initFriendsList(resObj.friends);
                            if (resObj.showList)
                            {
                                flo = {};
                                flo.typ = "userListFriends";
                                for each (friend in world.myAvatar.friends)
                                {
                                    friend.bOffline = ((friend.sServer == objServerInfo.sName) ? 0 : ((friend.sServer == "Offline") ? 2 : 1));
                                };
                                world.myAvatar.friends.sortOn("sName", Array.CASEINSENSITIVE);
                                world.myAvatar.friends.sortOn(["bOffline", "sServer", "sName"], [Array.NUMERIC, Array.CASEINSENSITIVE, Array.CASEINSENSITIVE]);
                                flo.ul = world.myAvatar.friends;
                                ui.mcOFrame.fOpenWith(flo);
                                mcO.fClose();
                            };
                            break;
                        case "initInventory":
                            world.myAvatar.initInventory(resObj.items);
                            world.mapEventTrigger({"cmd":"userLoaded"});
                            break;
                        case "loadHouseInventory":
                            world.initHouseInventory(resObj);
                            break;
                        case "house":
                            MsgBox.notify(resObj.msg);
                            break;
                        case "buyBagSlots":
                            if (world != null)
                            {
                                world.pendDone("buyBagSlots");
                            };
                            world.dispatchEvent(new Event("buyBagSlots"));
                            if (resObj.bitSuccess == 1)
                            {
                                mixer.playSound("Heal");
                                world.myAvatar.objData.iBagSlots = (world.myAvatar.objData.iBagSlots + Number(resObj.iSlots));
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - (Number(resObj.iSlots) * 200));
                                MsgBox.notify((("You now have " + world.myAvatar.objData.iBagSlots) + " inventory spaces!"));
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshSlots"});
                                };
                                if (((!(ui == null)) && (!(ui.mcPopup == null))))
                                {
                                    if (ui.mcPopup.currentLabel == "Shop")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshItems"});
                                    }
                                    else
                                    {
                                        if (((((((bagBuyLabel == "Shop") || (bagBuyLabel == "Bank")) || (bagBuyLabel == "HouseBank")) || (bagBuyLabel == "Inventory")) || (bagBuyLabel == "HouseInventory")) && (!(ui.mcPopup.currentLabel == bagBuyLabel))))
                                        {
                                            ui.mcPopup.fOpen(bagBuyLabel);
                                        };
                                    };
                                };
                                bagBuyLabel = null;
                            };
                            break;
                        case "buyBankSlots":
                            if (world != null)
                            {
                                world.pendDone("buyBankSlots");
                            };
                            world.dispatchEvent(new Event("buyBankSlots"));
                            if (resObj.bitSuccess == 1)
                            {
                                mixer.playSound("Heal");
                                world.myAvatar.objData.iBankSlots = (world.myAvatar.objData.iBankSlots + Number(resObj.iSlots));
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - (Number(resObj.iSlots) * 200));
                                MsgBox.notify((("You now have " + world.myAvatar.objData.iBankSlots) + " bank spaces!"));
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshSlots"});
                                };
                                if (ui.mcPopup.currentLabel == "Shop")
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshSlots"});
                                };
                            };
                            break;
                        case "buyHouseSlots":
                            if (world != null)
                            {
                                world.pendDone("buyHouseSlots");
                            };
                            world.dispatchEvent(new Event("buyHouseSlots"));
                            if (resObj.bitSuccess == 1)
                            {
                                mixer.playSound("Heal");
                                world.myAvatar.objData.iHouseSlots = (world.myAvatar.objData.iHouseSlots + Number(resObj.iSlots));
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - (Number(resObj.iSlots) * 200));
                                MsgBox.notify((("You now have " + world.myAvatar.objData.iHouseSlots) + " house inventory spaces!"));
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshSlots"});
                                };
                                if (ui.mcPopup.currentLabel == "Shop")
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshSlots"});
                                };
                            };
                            break;
                        case "buyLoadoutSlots":
                            if (world != null)
                            {
                                world.pendDone("buyLoadoutSlots");
                            };
                            if (resObj.bitSuccess == 1)
                            {
                                mixer.playSound("Heal");
                                world.myAvatar.objData.iLoadoutSlots = (world.myAvatar.objData.iLoadoutSlots + Number(resObj.iSlots));
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - (Number(resObj.iSlots) * 200));
                                world.dispatchEvent(new Event("buyLoadoutSlots"));
                            };
                            break;
                        case "callfct":
                            try
                            {
                                fct = world.map[resObj.fctNam];
                                (fct(resObj.fctParams));
                            }
                            catch(e)
                            {
                                trace(((("[Resp] ERR callfct " + resObj.fctNam) + ": ") + e));
                            };
                            break;
                        case "genderSwap":
                            if (world != null)
                            {
                                world.pendDone("genderSwap");
                            };
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (((!(avt == null)) && (avt.bitData)))
                            {
                                if (resObj.bitSuccess == 1)
                                {
                                    if (avt.isMyAvatar)
                                    {
                                        MsgBox.notify("Your gender has been successfully changed.");
                                        avt.objData.intCoins = (avt.objData.intCoins - resObj.intCoins);
                                    };
                                    avt.objData.strGender = resObj.gender;
                                    avt.objData.HairID = resObj.HairID;
                                    avt.objData.strHairName = resObj.strHairName;
                                    avt.objData.strHairFilename = resObj.strHairFilename;
                                    avt.initAvatar({"data":avt.objData});
                                    if (avt.objData.eqp != null)
                                    {
                                        if (avt.objData.eqp.co != null)
                                        {
                                            avt.loadMovieAtES("co", avt.objData.eqp.co.sFile, avt.objData.eqp.co.sLink);
                                        }
                                        else
                                        {
                                            if (avt.objData.eqp.ar != null)
                                            {
                                                avt.loadMovieAtES("ar", avt.objData.eqp.ar.sFile, avt.objData.eqp.ar.sLink);
                                            };
                                        };
                                    };
                                    avt.pMC.loadHair();
                                };
                            };
                            break;
                        case "loadBank":
                            if (resObj.bitSuccess)
                            {
                                if (((!(resObj.items == null)) && (!(resObj.items == "undefined"))))
                                {
                                    world.addItemsToBank(resObj.items);
                                };
                                if (((!(ui == null)) && (!(ui.mcPopup == null))))
                                {
                                    if (ui.mcPopup.currentLabel == "Bank")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshBank"});
                                    }
                                    else
                                    {
                                        ui.mcPopup.fOpen("Bank");
                                    };
                                };
                            }
                            else
                            {
                                modal = new ModalMC();
                                modalO = {};
                                modalO.strBody = "Error loading bank items!  Try logging out and back in to fix this problem.";
                                modalO.params = {};
                                modalO.glow = "red,medium";
                                modalO.btns = "mono";
                                ui.ModalStack.addChild(modal);
                                modal.init(modalO);
                            };
                            break;
                        case "bankFromInv":
                            if ((("bSuccess" in resObj) && (resObj.bSuccess == 1)))
                            {
                                world.myAvatar.bankFromInv(resObj.ItemID);
                                world.checkAllQuestStatus();
                                if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshItems"});
                                };
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                };
                            }
                            else
                            {
                                if (((LPFFrameBankAQ.active == null) || (!(LPFFrameBankAQ.active.serverFailed(resObj.msg, int(resObj.ItemID))))))
                                {
                                    modal = new ModalMC();
                                    modalO = {};
                                    modalO.strBody = resObj.msg;
                                    modalO.params = {};
                                    modalO.glow = "red,medium";
                                    modalO.btns = "mono";
                                    ui.ModalStack.addChild(modal);
                                    modal.init(modalO);
                                };
                            };
                            break;
                        case "bankToInv":
                            world.myAvatar.bankToInv(resObj.ItemID);
                            world.checkAllQuestStatus();
                            if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshItems"});
                            };
                            if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                            };
                            break;
                        case "bankSwapInv":
                            world.myAvatar.bankSwapInv(resObj.invItemID, resObj.bankItemID);
                            world.checkAllQuestStatus();
                            if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshItems"});
                            };
                            if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                            };
                            break;
                        case "loadShop":
                            if ((((((!(world.shopinfo == null)) && ("ShopID" in world.shopinfo)) && (world.shopinfo.ShopID == resObj.shopinfo.ShopID)) && ("bLimited" in world.shopinfo)) && (world.shopinfo.bLimited)))
                            {
                                trace(("[Resp] loadShop reload: ShopID " + resObj.shopinfo.ShopID));
                                i = 0;
                                while (i < resObj.shopinfo.items.length)
                                {
                                    world.shopinfo.items.push(resObj.shopinfo.items[i]);
                                    world.shopinfo.items.shift();
                                    i = (i + 1);
                                };
                                if (((!(ui == null)) && (!(ui.mcPopup == null))))
                                {
                                    if (ui.mcPopup.currentLabel == "Shop")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshItems"});
                                    }
                                    else
                                    {
                                        ui.mcPopup.fOpen("Shop");
                                    };
                                };
                            }
                            else
                            {
                                world.shopinfo = resObj.shopinfo;
                                if (((!(ui == null)) && (!(ui.mcPopup == null))))
                                {
                                    if (resObj.shopinfo.bHouse == 1)
                                    {
                                        ui.mcPopup.fOpen("Shop");
                                    }
                                    else
                                    {
                                        if (isMergeShop(resObj.shopinfo))
                                        {
                                            ui.mcPopup.fOpen("MergeShop");
                                        }
                                        else
                                        {
                                            ui.mcPopup.fOpen("Shop");
                                        };
                                    };
                                };
                            };
                            break;
                        case "loadEnhShop":
                            world.enhShopID = resObj.shopinfo.ShopID;
                            world.enhShopItems = resObj.shopinfo.items;
                            if (((!(ui == null)) && (!(ui.mcPopup == null))))
                            {
                                ui.mcPopup.fOpen("EnhShop");
                            };
                            break;
                        case "enhanceItemShop":
                            if (world != null)
                            {
                                world.pendDone("enhanceItemShop");
                            };
                            if (resObj.iCost != null)
                            {
                                world.myAvatar.objData.intGold = (world.myAvatar.objData.intGold - Number(resObj.iCost));
                                setGoldDisplay(world.myAvatar.objData.intGold);
                                if (ui.mcPopup.currentLabel == "Inventory")
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                };
                                if (ui.mcPopup.currentLabel == "Shop")
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshCoins"});
                                };
                            };
                            for each (o in world.myAvatar.items)
                            {
                                if (resObj.ItemIDs.indexOf(Number(o.ItemID)) != -1)
                                {
                                    o.iEnh = resObj.EnhID;
                                    o.EnhID = resObj.EnhID;
                                    o.EnhPatternID = resObj.EnhPID;
                                    o.EnhLvl = resObj.EnhLvl;
                                    o.EnhDPS = resObj.EnhDPS;
                                    o.EnhRng = resObj.EnhRng;
                                    o.EnhRty = resObj.EnhRty;
                                    o.ProcID = resObj.ProcID;
                                };
                            };
                            mixer.playSound("Good");
                            if (ui.mcPopup.currentLabel == "Inventory")
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({
                                    "eventType":"refreshItems",
                                    "sInstruction":"previewEquipOnly"
                                });
                            };
                            if (ui.mcPopup.currentLabel == "Shop")
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                    "eventType":"refreshItems",
                                    "sInstruction":"closeWindows"
                                });
                            };
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (((("You have upgraded your items with <b>" + resObj.EnhName) + "</b>, level <b>") + resObj.EnhLvl) + "</b>!");
                            modalO.params = {};
                            modalO.glow = "white,medium";
                            modalO.btns = "mono";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            break;
                        case "enhanceItemLocal":
                            if (world != null)
                            {
                                world.pendDone("enhanceItemLocal");
                            };
                            iSel = null;
                            eSel = null;
                            for each (o in world.myAvatar.items)
                            {
                                if (o.ItemID == resObj.ItemID)
                                {
                                    iSel = o;
                                };
                            };
                            iSel.iEnh = resObj.EnhID;
                            iSel.EnhID = resObj.EnhID;
                            iSel.EnhPatternID = resObj.EnhPID;
                            iSel.EnhLvl = resObj.EnhLvl;
                            iSel.EnhDPS = resObj.EnhDPS;
                            iSel.EnhRng = resObj.EnhRng;
                            iSel.EnhRty = resObj.EnhRty;
                            iSel.ProcID = resObj.ProcID;
                            mixer.playSound("Good");
                            if (ui.mcPopup.currentLabel == "Inventory")
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({
                                    "eventType":"refreshItems",
                                    "sInstruction":"previewEquipOnly"
                                });
                            };
                            if (ui.mcPopup.currentLabel == "Shop")
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                    "eventType":"refreshItems",
                                    "sInstruction":"closeWindows"
                                });
                            };
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (((((("You have upgraded " + iSel.sName) + " with ") + resObj.EnhName) + ", level ") + resObj.EnhLvl) + "!");
                            modalO.params = {};
                            modalO.glow = "white,medium";
                            modalO.btns = "mono";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            break;
                        case "loadHairShop":
                            world.hairshopinfo = resObj;
                            openCharacterCustomize();
                            break;
                        case "buyItem":
                            if (world != null)
                            {
                                world.pendDone("buyItem");
                            };
                            if (resObj.bitSuccess == 0)
                            {
                                if ((("bSoldOut" in resObj) && (resObj.bSoldOut)))
                                {
                                    if (world.shopinfo.bLimited)
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                            "eventType":"refreshShop",
                                            "sInstruction":"closeWindows"
                                        });
                                    };
                                    modal = new ModalMC();
                                    modalO = {};
                                    modalO.strBody = (resObj.strMessage + " is no longer in stock.");
                                    modalO.params = {};
                                    modalO.glow = "red,medium";
                                    modalO.btns = "mono";
                                    ui.ModalStack.addChild(modal);
                                    modal.init(modalO);
                                }
                                else
                                {
                                    if (resObj.strMessage != null)
                                    {
                                        MsgBox.notify(resObj.strMessage);
                                    };
                                };
                            }
                            else
                            {
                                if (resObj.strMessage != null)
                                {
                                    MsgBox.notify(resObj.strMessage);
                                };
                                item = copyObj(world.shopBuyItem);
                                item.iQty = resObj.iQty;
                                item.CharItemID = resObj.CharItemID;
                                item.bBank = resObj.bBank;
                                if (item.bCoins == 0)
                                {
                                    world.myAvatar.objData.intGold = (world.myAvatar.objData.intGold - Number((item.iCost * resObj.iQty)));
                                    setGoldDisplay(world.myAvatar.objData.intGold);
                                    if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                    };
                                }
                                else
                                {
                                    item.iHrs = 0;
                                    item.tPurchase = new Date().getTime();
                                    world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins - Number((item.iCost * resObj.iQty)));
                                };
                                if (resObj.virtual)
                                {
                                    item.virtual = resObj.virtual;
                                };
                                showItemDrop(item, false);
                                if (world.invTree[item.ItemID] == null)
                                {
                                    world.invTree[item.ItemID] = copyObj(resObj);
                                    world.invTree[item.ItemID].iQty = 0;
                                };
                                if (!resObj.virtual)
                                {
                                    world.myAvatar.addItem(item);
                                };
                                if (item.bHouse == 1)
                                {
                                    if (((item.sType == "House") && (!(world.isHouseEquipped()))))
                                    {
                                        world.sendEquipItemRequest(item);
                                        world.myAvatar.getItemByID(item.ItemID).bEquip = 1;
                                    };
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshCoins"});
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                        "eventType":"refreshItems",
                                        "sInstruction":"closeWindows"
                                    });
                                    if (world.shopinfo.bLimited)
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshShop"});
                                    };
                                    if (ui.mcPopup.currentLabel == "HouseInventory")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({
                                            "eventType":"refreshItems",
                                            "sInstruction":"closeWindows"
                                        });
                                    };
                                }
                                else
                                {
                                    if (ui.mcPopup.currentLabel == "Shop")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshCoins"});
                                        MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                            "eventType":"refreshItems",
                                            "sInstruction":"closeWindows"
                                        });
                                        if (world.shopinfo.bLimited)
                                        {
                                            MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshShop"});
                                        };
                                    }
                                    else
                                    {
                                        if (ui.mcPopup.currentLabel == "MergeShop")
                                        {
                                            MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshCoins"});
                                            MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshItems"});
                                        }
                                        else
                                        {
                                            if (ui.mcPopup.currentLabel == "Inventory")
                                            {
                                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({
                                                    "eventType":"refreshItems",
                                                    "sInstruction":"closeWindows"
                                                });
                                            };
                                        };
                                    };
                                };
                                world.updateQuestProgress("item", item);
                                if (item.sType == "Item")
                                {
                                    updateItemSkill();
                                };
                            };
                            break;
                        case "sellItem":
                            if (world != null)
                            {
                                world.pendDone("sellItem");
                            };
                            world.myAvatar.removeItem({
                                "CharItemID":resObj.CharItemID,
                                "iQty":resObj.iQty
                            });
                            if (resObj.bCoins == 1)
                            {
                                world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins + resObj.intAmount);
                            }
                            else
                            {
                                if (world.myAvatar.objData.intGold < 100000000)
                                {
                                    world.myAvatar.objData.intGold = (world.myAvatar.objData.intGold + resObj.intAmount);
                                    setGoldDisplay(world.myAvatar.objData.intGold);
                                };
                            };
                            if (ui.mcPopup.currentLabel == "Shop")
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshCoins"});
                                MovieClip(ui.mcPopup.getChildByName("mcShop")).update({
                                    "eventType":"refreshItems",
                                    "sInstruction":"closeWindows"
                                });
                            }
                            else
                            {
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({
                                        "eventType":"refreshItems",
                                        "sInstruction":"closeWindows"
                                    });
                                };
                            };
                            world.checkAllQuestStatus();
                            break;
                        case "removeItem":
                            world.myAvatar.removeItem(resObj);
                            if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                            };
                            if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshBank"});
                            };
                            world.checkAllQuestStatus();
                            break;
                        case "updateClass":
                            isNewClass = true;
                            statsNewClass = true;
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (((!(avt == null)) && (!(avt.objData == null))))
                            {
                                avt.objData.strClassName = resObj.sClassName;
                                avt.objData.iCP = resObj.iCP;
                                avt.objData.sClassCat = resObj.sClassCat;
                                avt.updateRep();
                                if (resObj.uid == sfc.myUserId)
                                {
                                    if (("sDesc" in resObj))
                                    {
                                        avt.objData.sClassDesc = resObj.sDesc;
                                    };
                                    if (("sStats" in resObj))
                                    {
                                        avt.objData.sClassStats = resObj.sStats;
                                    };
                                    if (("aMRM" in resObj))
                                    {
                                        avt.objData.aClassMRM = resObj.aMRM;
                                    };
                                };
                            };
                            break;
                        case "equipItem":
                            avt = world.getAvatarByUserID(resObj.uid);
                            tLeaf = world.getUoLeafById(resObj.uid);
                            if (avt != null)
                            {
                                if (((!(avt.pMC == null)) && (!(avt.objData == null))))
                                {
                                    avt.objData.eqp[resObj.strES] = {};
                                    avt.objData.eqp[resObj.strES].sFile = ((resObj.sFile == "undefined") ? "" : resObj.sFile);
                                    avt.objData.eqp[resObj.strES].sLink = resObj.sLink;
                                    if (("sType" in resObj))
                                    {
                                        avt.objData.eqp[resObj.strES].sType = resObj.sType;
                                    };
                                    if (("ItemID" in resObj))
                                    {
                                        avt.objData.eqp[resObj.strES].ItemID = resObj.ItemID;
                                    };
                                    if (("sMeta" in resObj))
                                    {
                                        avt.objData.eqp[resObj.strES].sMeta = resObj.sMeta;
                                    };
                                    avt.loadMovieAtES(resObj.strES, resObj.sFile, resObj.sLink);
                                };
                                if (((avt.isMyAvatar) && (avt.invLoaded)))
                                {
                                    avt.calculateIntoBoosts();
                                };
                                if (((avt.isMyAvatar) && (!(avt.getItemByID(resObj.ItemID) == null))))
                                {
                                    avt.equipItem(resObj.ItemID);
                                    if (MovieClip(ui.mcPopup.getChildByName("mcInventory")) != null)
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                    };
                                    if (ui.mcPopup.mcTempInventory != null)
                                    {
                                        ui.mcPopup.mcTempInventory.mcItemList.refreshList();
                                        ui.mcPopup.mcTempInventory.refreshDetail();
                                    };
                                };
                            };
                            break;
                        case "unequipItem":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (avt != null)
                            {
                                if ((((!(avt.pMC == null)) && (!(avt.objData == null))) && (resObj.bUnload)))
                                {
                                    delete avt.objData.eqp[resObj.strES];
                                    avt.unloadMovieAtES(resObj.strES);
                                };
                                if (avt.isMyAvatar)
                                {
                                    avt.unequipItem(resObj.ItemID);
                                    if (((!(avt.objData == null)) && (!(avt.objData.eqp[resObj.strES] == null))))
                                    {
                                        delete avt.objData.eqp[resObj.strES].sMeta;
                                    };
                                    if (avt.invLoaded)
                                    {
                                        avt.calculateIntoBoosts();
                                    };
                                    if (ui.mcPopup.currentLabel == "Inventory")
                                    {
                                        MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                    };
                                    if (ui.mcPopup.mcTempInventory != null)
                                    {
                                        ui.mcPopup.mcTempInventory.mcItemList.refreshList();
                                        ui.mcPopup.mcTempInventory.refreshDetail();
                                    };
                                };
                            };
                            break;
                        case "dropItem":
                            for (dID in resObj.items)
                            {
                                dItem = null;
                                if (world.invTree[dID] == null)
                                {
                                    world.invTree[dID] = copyObj(resObj.items[dID]);
                                    world.invTree[dID].iQty = 0;
                                    dItem = resObj.items[dID];
                                }
                                else
                                {
                                    dItem = copyObj(world.invTree[dID]);
                                    for (iData in resObj.items[dID])
                                    {
                                        if (resObj.items[dID][iData] != dItem[iData])
                                        {
                                            dItem[iData] = resObj.items[dID][iData];
                                            if (iData != "iQty")
                                            {
                                                world.invTree[dID][iData] = resObj.items[dID][iData];
                                            };
                                        };
                                    };
                                };
                                if (resObj.Wheel != null)
                                {
                                    try
                                    {
                                        world.map.doWheelDrop(dItem);
                                    }
                                    catch(e:Error)
                                    {
                                        trace(("[Resp] ERR dropItem doWheelDrop: " + e.message));
                                    };
                                }
                                else
                                {
                                    dItem.dID = dID;
                                    dItem.dQty = int(resObj.items[dID].iQty);
                                    isOK = true;
                                    if (litePreference.data.blackList)
                                    {
                                        bList = litePreference.data.blackList;
                                        bValid = [];
                                        for each (bItem in bList)
                                        {
                                            bID = parseInt(bItem.value);
                                            if (!isNaN(bID))
                                            {
                                                bValid.push(bItem);
                                                if (dItem.ItemID == bID)
                                                {
                                                    isOK = false;
                                                };
                                            };
                                        };
                                        if (bValid.length != bList.length)
                                        {
                                            litePreference.data.blackList = bValid;
                                            litePreference.flush();
                                        };
                                    };
                                    if (isOK)
                                    {
                                        showItemDrop(dItem, true);
                                    };
                                };
                            };
                            break;
                        case "monsterDrops":
                            for (mdID in resObj.items)
                            {
                                if (world.invTree[mdID] == null)
                                {
                                    world.invTree[mdID] = copyObj(resObj.items[mdID]);
                                    world.invTree[mdID].iQty = 0;
                                };
                            };
                            mDropsPanel = ui.getChildByName("monsterDropsPanel");
                            if (mDropsPanel != null)
                            {
                                mDropsPanel.populate(resObj);
                            };
                            break;
                        case "referralReward":
                            for (dID in resObj.items)
                            {
                                dItem = null;
                                if (world.invTree[dID] == null)
                                {
                                    world.invTree[dID] = copyObj(resObj.items[dID]);
                                    world.invTree[dID].iQty = 0;
                                    dItem = resObj.items[dID];
                                }
                                else
                                {
                                    dItem = copyObj(world.invTree[dID]);
                                    dItem.iQty = int(resObj.items[dID].iQty);
                                };
                            };
                            dropItem = new DFrameMC(dItem);
                            ui.dropStack.addChild(dropItem);
                            dropItem.init();
                            dropItem.fY = (dropItem.y = -(dropItem.fHeight + 8));
                            dropItem.fX = (dropItem.x = -(dropItem.fWidth / 2));
                            cleanDropStack();
                            break;
                        case "getDrop":
                            i = 0;
                            while (i < ui.dropStack.numChildren)
                            {
                                mc = (ui.dropStack.getChildAt(i) as MovieClip);
                                if (((!(mc.fData == null)) && (mc.fData.ItemID == resObj.ItemID)))
                                {
                                    if (resObj.bSuccess == 1)
                                    {
                                        mc.gotoAndPlay("out");
                                    }
                                    else
                                    {
                                        modal = new ModalMC();
                                        modalO = {};
                                        modalO.strBody = "Item could not be added to your inventory! Please make sure your inventory is not full or the item is already present in your inventory/bank.";
                                        modalO.params = {};
                                        modalO.glow = "red,medium";
                                        modalO.btns = "mono";
                                        ui.ModalStack.addChild(modal);
                                        modal.init(modalO);
                                        mc.cnt.ybtn.mouseEnabled = true;
                                        mc.cnt.ybtn.mouseChildren = true;
                                        if ((mc is DFrame2MC))
                                        {
                                            mc.isClosing = false;
                                        };
                                    };
                                };
                                i = (i + 1);
                            };
                            if (resObj.bSuccess == 1)
                            {
                                dropitem = copyObj(world.invTree[resObj.ItemID]);
                                dropitem.CharItemID = resObj.CharItemID;
                                dropitem.bBank = resObj.bBank;
                                dropitem.iQty = int(resObj.iQty);
                                if (resObj.iQtyNow != null)
                                {
                                    dropitem.iQtyNow = int(resObj.iQtyNow);
                                };
                                if (resObj.EnhID != null)
                                {
                                    dropitem.EnhID = int(resObj.EnhID);
                                    dropitem.EnhLvl = int(resObj.EnhLvl);
                                    dropitem.EnhPatternID = int(resObj.EnhPatternID);
                                    dropitem.EnhRty = int(resObj.EnhRty);
                                };
                                world.myAvatar.addItem(dropitem);
                                world.updateQuestProgress("item", dropitem);
                                if (resObj.showDrop == 1)
                                {
                                    showItemDrop(dropitem, false);
                                };
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                };
                                if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshBank"});
                                };
                                if (((ui.mcPopup.currentLabel == "Shop") || (ui.mcPopup.currentLabel == "MergeShop")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcShop")).update({"eventType":"refreshItems"});
                                };
                                if (dropitem.sType == "Item")
                                {
                                    updateItemSkill();
                                };
                                if (resObj.pendingID != null)
                                {
                                    world.myAvatar.updatePending(int(resObj.pendingID));
                                };
                                if (((cDropsUI) && (litePreference.data.bCustomDrops)))
                                {
                                    cDropsUI.acceptDrop(dropitem);
                                };
                            };
                            break;
                        case "addItems":
                            if (world != null)
                            {
                                world.pendDone("getMapItem");
                            };
                            for (ItemID in resObj.items)
                            {
                                if (world.invTree[ItemID] == null)
                                {
                                    itemObj = copyObj(resObj.items[ItemID]);
                                }
                                else
                                {
                                    itemObj = copyObj(world.invTree[ItemID]);
                                    for (iData in resObj.items[ItemID])
                                    {
                                        if (resObj.items[ItemID][iData] != itemObj[iData])
                                        {
                                            itemObj[iData] = resObj.items[ItemID][iData];
                                            if (iData != "iQty")
                                            {
                                                world.invTree[ItemID][iData] = resObj.items[ItemID][iData];
                                            };
                                        };
                                    };
                                };
                                showItemDrop(itemObj, false);
                                if (Number(itemObj.bTemp) == 0)
                                {
                                    world.myAvatar.addItem(itemObj);
                                }
                                else
                                {
                                    world.myAvatar.addTempItem(itemObj);
                                };
                                world.updateQuestProgress("item", itemObj);
                                if (itemObj.sMeta == "doUpdate")
                                {
                                    try
                                    {
                                        world.map.doUpdate();
                                    }
                                    catch(e:Error)
                                    {
                                        trace(("[Resp] ERR addItems doUpdate: " + e.message));
                                    };
                                };
                                if (itemObj.sType == "Item")
                                {
                                    updateItemSkill();
                                };
                                if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                                };
                                if (((ui.mcPopup.currentLabel == "Bank") || (ui.mcPopup.currentLabel == "HouseBank")))
                                {
                                    MovieClip(ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshBank"});
                                };
                            };
                            break;
                        case "Wheel":
                            dropItem = copyObj(resObj.dropItems["18927"]);
                            dropItem.CharItemID = resObj.charItem1;
                            if (world.invTree["18927"] == null)
                            {
                                dropItem.bBank = 0;
                            };
                            dropItem.iQty = ((resObj.dropQty != null) ? Number(resObj.dropQty) : 1);
                            world.myAvatar.addItem(dropItem);
                            dropItem = copyObj(resObj.dropItems["19189"]);
                            dropItem.CharItemID = resObj.charItem2;
                            if (world.invTree["19189"] == null)
                            {
                                dropItem.bBank = 0;
                            };
                            dropItem.iQty = 1;
                            world.myAvatar.addItem(dropItem);
                            if (resObj.Item != null)
                            {
                                dropItem = copyObj(resObj.Item);
                                dropItem.CharItemID = resObj.CharItemID;
                                dropItem.bBank = 0;
                                dropItem.iQty = 1;
                                world.myAvatar.addItem(dropItem);
                            };
                            if (((ui.mcPopup.currentLabel == "Inventory") || (ui.mcPopup.currentLabel == "HouseInventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                            };
                            try
                            {
                                world.map.doWheelDrop(resObj.Item, resObj.dropQty);
                            }
                            catch(e)
                            {
                                trace(("[Resp] ERR Wheel doWheelDrop: " + e));
                            };
                        case "powerGem":
                            for (ItemID in resObj.items)
                            {
                                if (world.invTree[ItemID] == null)
                                {
                                    itemObj = copyObj(resObj.items[ItemID]);
                                }
                                else
                                {
                                    itemObj = copyObj(world.invTree[ItemID]);
                                    itemObj.iQty = int(resObj.items[ItemID].iQty);
                                };
                                showItemDrop(itemObj, false);
                                world.myAvatar.addItem(itemObj);
                            };
                            break;
                        case "forceAddItem":
                            for (fi in resObj.items)
                            {
                                iobj = copyObj(resObj.items[fi]);
                                world.myAvatar.addItem(iobj);
                            };
                            break;
                        case "warvalues":
                            world.map.updateWarValues(resObj.wars);
                            break;
                        case "turnIn":
                            if (((!(resObj.sItems == null)) && (resObj.sItems.length >= 3)))
                            {
                                itemArr = resObj.sItems.split(",");
                                dropindex = 0;
                                while (dropindex < itemArr.length)
                                {
                                    dropID = itemArr[dropindex].split(":")[0];
                                    dropQty = int(itemArr[dropindex].split(":")[1]);
                                    if (world.invTree[dropID] != null)
                                    {
                                        if (world.invTree[dropID].bTemp == 0)
                                        {
                                            world.myAvatar.removeItemByID(dropID, dropQty);
                                        }
                                        else
                                        {
                                            world.myAvatar.removeTempItem(dropID, dropQty);
                                        };
                                    };
                                    dropindex++;
                                };
                            };
                            if (((ui.mcPopup.currentLabel == "HouseInventory") || (ui.mcPopup.currentLabel == "Inventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
                            };
                            break;
                        case "getQuest":
                            break;
                        case "getQuests":
                            for (qi in resObj.quests)
                            {
                                if (world.questTree[qi] == null)
                                {
                                    o = resObj.quests[qi];
                                    world.questTree[qi] = o;
                                    for (qr in o.oReqd)
                                    {
                                        if (world.invTree[qr] == null)
                                        {
                                            world.invTree[qr] = o.oReqd[qr];
                                            world.invTree[qr].iQty = 0;
                                        };
                                    };
                                    for (qj in o.oItems)
                                    {
                                        if (world.invTree[qj] == null)
                                        {
                                            world.invTree[qj] = o.oItems[qj];
                                            world.invTree[qj].iQty = 0;
                                        };
                                    };
                                    qk = "";
                                    qat = ["itemsS", "itemsC", "itemsR", "itemsrand"];
                                    i = 0;
                                    while (i < qat.length)
                                    {
                                        s = qat[i];
                                        if (o.oRewards[s] != null)
                                        {
                                            for (ri in o.oRewards[s])
                                            {
                                                if (isNaN(ri))
                                                {
                                                    qk = ri.ItemID;
                                                }
                                                else
                                                {
                                                    qk = o.oRewards[s][ri].ItemID;
                                                };
                                                if (world.invTree[qk] == null)
                                                {
                                                    world.invTree[qk] = copyObj(o.oRewards[s][ri]);
                                                    world.invTree[qk].iQty = 0;
                                                };
                                            };
                                        };
                                        i = (i + 1);
                                    };
                                };
                            };
                            if (ui.ModalStack.numChildren > 0)
                            {
                                MovieClip(ui.ModalStack.getChildAt(0)).open();
                            };
                            break;
                        case "getQuests2":
                            for (qi in resObj.quests)
                            {
                                if (world.questTree[qi] == null)
                                {
                                    o = resObj.quests[qi];
                                    world.questTree[qi] = o;
                                    for (qr in o.oReqd)
                                    {
                                        if (world.invTree[qr] == null)
                                        {
                                            world.invTree[qr] = o.oReqd[qr];
                                            world.invTree[qr].iQty = 0;
                                        };
                                    };
                                    for (qj in o.oItems)
                                    {
                                        if (world.invTree[qj] == null)
                                        {
                                            world.invTree[qj] = o.oItems[qj];
                                            world.invTree[qj].iQty = 0;
                                        };
                                    };
                                    qk = "";
                                    qat = ["itemsS", "itemsC", "itemsR", "itemsrand"];
                                    i = 0;
                                    while (i < qat.length)
                                    {
                                        s = qat[i];
                                        if (o.oRewards[s] != null)
                                        {
                                            for (ri in o.oRewards[s])
                                            {
                                                if (isNaN(ri))
                                                {
                                                    qk = ri.ItemID;
                                                }
                                                else
                                                {
                                                    qk = o.oRewards[s][ri].ItemID;
                                                };
                                                if (world.invTree[qk] == null)
                                                {
                                                    world.invTree[qk] = copyObj(o.oRewards[s][ri]);
                                                    world.invTree[qk].iQty = 0;
                                                };
                                            };
                                        };
                                        i = (i + 1);
                                    };
                                };
                            };
                            createApop();
                            break;
                        case "ccqr":
                            if (resObj.bSuccess == 0)
                            {
                                if (((resObj.hasOwnProperty("msg")) && (!(resObj.msg == null))))
                                {
                                    MsgBox.notify(("Quest Complete Failed: " + resObj.msg));
                                }
                                else
                                {
                                    MsgBox.notify("Quest Complete Failed!");
                                };
                            }
                            else
                            {
                                world.mapEventTrigger({
                                    "cmd":"questComplete",
                                    "args":resObj.QuestID
                                });
                                world.completeQuest(resObj.QuestID);
                                if (ui.ModalStack.numChildren)
                                {
                                    fgWin = ui.ModalStack.getChildAt(0);
                                    if (((!(fgWin == null)) && (fgWin.toString().indexOf("QFrameMC") > -1)))
                                    {
                                        fgWin.turninResult(resObj.QuestID);
                                    };
                                };
                                showQuestpopup(resObj);
                                if (apop_ != null)
                                {
                                    apop_.questComplete(int(resObj.QuestID));
                                };
                                if (world.rootClass.litePreference.data.bReaccept)
                                {
                                    if (world.questTree[resObj.QuestID])
                                    {
                                        if (world.questTree[resObj.QuestID].hasOwnProperty("bOnce"))
                                        {
                                            if (world.questTree[resObj.QuestID].bOnce > 0) break;
                                        };
                                        if (getQuestValidationString(world.questTree[resObj.QuestID]) == "")
                                        {
                                            world.acceptQuest(int(resObj.QuestID));
                                        };
                                    };
                                };
                            };
                            break;
                        case "updateQuest":
                            world.setQuestValue(resObj.iIndex, resObj.iValue);
                            break;
                        case "showQuestLink":
                            world.showQuestLink(resObj);
                            break;
                        case "dailylogin":
                            break;
                        case "initMonData":
                            for (m in resObj.mon)
                            {
                                world.updateMonster(resObj.mon[m]);
                            };
                            break;
                        case "aura+":
                        case "aura*":
                        case "aura-":
                        case "aura--":
                        case "aura++":
                        case "aura+p":
                            world.handleAuraEvent(cmd, resObj);
                            break;
                        case "clearAuras":
                            tAvt = world.myAvatar;
                            tLeaf = tAvt.dataLeaf;
                            keptAuras = [];
                            droppedAuras = [];
                            for each (clrAura in tLeaf.auras)
                            {
                                if (clrAura.persist)
                                {
                                    keptAuras.push(clrAura);
                                }
                                else
                                {
                                    droppedAuras.push(clrAura);
                                };
                            };
                            if (droppedAuras.length > 0)
                            {
                                world.showAuraChange({
                                    "cmd":"aura-",
                                    "auras":droppedAuras
                                }, tAvt, tLeaf);
                            };
                            for each (clrAura in droppedAuras)
                            {
                                clrAura.casterType = null;
                                clrAura.casterId = null;
                            };
                            tLeaf.auras = keptAuras;
                            world.hudAuraClear(tLeaf, true);
                            break;
                        case "uotls":
                            userTreeWrite(resObj.unm, resObj.o);
                            break;
                        case "auSnap":
                            world.hudAuraSnap(resObj);
                            break;
                        case "mtls":
                            monsterTreeWrite(resObj.id, resObj.o, resObj.targets);
                            break;
                        case "cb":
                            if (resObj.m != null)
                            {
                                for (updateID in resObj.m)
                                {
                                    monsterTreeWrite(int(updateID), resObj.m[updateID]);
                                };
                            };
                            if (resObj.p != null)
                            {
                                for (updateID in resObj.p)
                                {
                                    userTreeWrite(updateID, resObj.p[updateID]);
                                };
                            };
                            if (resObj.anims != null)
                            {
                                if (sfcSocial)
                                {
                                    for each (o in resObj.anims)
                                    {
                                        if (resObj.isProc)
                                        {
                                            doAnim(o, resObj.isProc);
                                        }
                                        else
                                        {
                                            doAnim(o);
                                        };
                                    };
                                };
                            };
                            if (resObj.a != null)
                            {
                                i = 0;
                                while (i < resObj.a.length)
                                {
                                    world.handleAuraEvent(resObj.a[i].cmd, resObj.a[i]);
                                    i = (i + 1);
                                };
                            };
                            break;
                        case "ct":
                            anim = new Object();
                            if (resObj.m != null)
                            {
                                for (updateID in resObj.m)
                                {
                                    monsterTreeWrite(int(updateID), resObj.m[updateID]);
                                };
                            };
                            if (resObj.p != null)
                            {
                                for (updateID in resObj.p)
                                {
                                    userTreeWrite(updateID, resObj.p[updateID]);
                                };
                            };
                            if (resObj.a != null)
                            {
                                j = 0;
                                while (j < resObj.a.length)
                                {
                                    try
                                    {
                                        if (resObj.a[j].auras != null)
                                        {
                                            k = 0;
                                            while (k < resObj.a[j].auras.length)
                                            {
                                                if (resObj.a[j].auras[k].spellOn != null)
                                                {
                                                    anim[resObj.a[j].auras[k].spellOn] = resObj.a[j].auras[k].dur;
                                                };
                                                k++;
                                            };
                                        };
                                    }
                                    catch(e:Error)
                                    {
                                        trace(("[Resp] ERR ct auraSpellOn: " + e.message));
                                    };
                                    world.handleAuraEvent(resObj.a[j].cmd, resObj.a[j]);
                                    j = (j + 1);
                                };
                            };
                            if (resObj.sara != null)
                            {
                                for each (o in resObj.sara)
                                {
                                    world.handleSAR(o);
                                };
                            };
                            if (resObj.sarsa != null)
                            {
                                for each (o in resObj.sarsa)
                                {
                                    world.handleSARS(o);
                                };
                            };
                            if (resObj.anims != null)
                            {
                                if (sfcSocial)
                                {
                                    for each (o in resObj.anims)
                                    {
                                        if (resObj.isProc)
                                        {
                                            doAnim(o, resObj.isProc, anim[o.strl]);
                                        }
                                        else
                                        {
                                            doAnim(o, false, anim[o.strl]);
                                        };
                                    };
                                };
                            };
                            if (resObj.pvp != null)
                            {
                                switch (resObj.pvp.cmd)
                                {
                                    case "PVPS":
                                        updatePVPScore(resObj.pvp.pvpScore);
                                        break;
                                    case "PVPC":
                                        world.PVPResults.pvpScore = resObj.pvp.pvpScore;
                                        world.PVPResults.team = resObj.pvp.team;
                                        world.PVPResults.ts = new Date().getTime();
                                        updatePVPScore(resObj.pvp.pvpScore);
                                        togglePVPPanel("results");
                                        break;
                                };
                            };
                            if (((((!(world.myAvatar == null)) && (!(world.myAvatar.objData == null))) && (world.myAvatar.objData.eqp["pe"])) && (world.rootClass.litePreference.data.bBattlepet)))
                            {
                                for each (bpObj in resObj.anims)
                                {
                                    try
                                    {
                                        if (((((!(bpObj.tInf == null)) && (!(bpObj.cInf == null))) && (bpObj.tInf.indexOf("m:") > -1)) && (bpObj.cInf.indexOf("p:") > -1)))
                                        {
                                            bpAvt = world.getAvatarByUserID(Number(bpObj.cInf.split(":")[1]));
                                            if (((!(bpAvt == null)) && (bpAvt.isMyAvatar)))
                                            {
                                                if (bpObj.animStr == world.actions.active[0].anim)
                                                {
                                                    world.myAvatar.pMC.queueAnim("PetAttack");
                                                };
                                            };
                                        };
                                    }
                                    catch(eBP:Error)
                                    {
                                    };
                                };
                            };
                            break;
                        case "sar":
                            world.handleSAR(resObj);
                            break;
                        case "sars":
                            world.handleSARS(resObj);
                            break;
                        case "showAuraResult":
                            world.showAuraImpact(resObj);
                            break;
                        case "anim":
                            if (sfcSocial)
                            {
                                doAnim(resObj);
                            };
                            break;
                        case "sAct":
                            trace(("[Resp] sAct isNewClass: " + isNewClass));
                            POTION_SLOT = 5;
                            if (isNewClass)
                            {
                                oldActions = null;
                                if (((!(world.actions == null)) && (!(world.actions.active == null))))
                                {
                                    for each (actObj in world.actions.active)
                                    {
                                        if (actObj != null)
                                        {
                                            if (actObj.ref == "i1")
                                            {
                                                oldActions = copyObj(actObj);
                                            };
                                        };
                                    };
                                };
                                world.actions = {};
                                world.actions.active = ((oldActions != null) ? [null, null, null, null, null, oldActions] : []);
                                world.actions.passive = [];
                                tempActionMap = new Vector.<Object>(6, true);
                                if (((!(world.actionMap == null)) && (world.actionMap.length > POTION_SLOT)))
                                {
                                    tempActionMap[POTION_SLOT] = world.actionMap[POTION_SLOT];
                                };
                                world.actionMap = tempActionMap;
                                blanki = 0;
                                while (blanki < 5)
                                {
                                    ui.mcInterface.actBar.getChildByName(("blank" + blanki)).visible = true;
                                    actBar = ui.mcInterface.actBar;
                                    delIcon = actBar.getChildByName(("i" + (blanki + 1)));
                                    if (delIcon != null)
                                    {
                                        delIcon.removeEventListener(MouseEvent.CLICK, actIconClick);
                                        delIcon.removeEventListener(MouseEvent.MOUSE_OVER, actIconOver);
                                        delIcon.removeEventListener(MouseEvent.MOUSE_OUT, actIconOut);
                                        if (delIcon.icon2 != null)
                                        {
                                            delIcon.removeEventListener(Event.ENTER_FRAME, world.countDownAct);
                                            if (delIcon.icon2.mask != null)
                                            {
                                                actBar.removeChild(delIcon.icon2.mask);
                                                delIcon.icon2.mask = null;
                                            };
                                            actBar.removeChild(delIcon.icon2);
                                        };
                                        actBar.removeChild(delIcon);
                                    };
                                    ui.mcInterface.actBar.getChildByName(("txtCD" + blanki)).visible = false;
                                    ui.mcInterface.actBar.getChildByName(("txtCD" + blanki)).mouseEnabled = false;
                                    blanki++;
                                };
                            };
                            updateCtr = resObj.actions.active.length;
                            if (world.actions.active[POTION_SLOT] != null)
                            {
                                updateCtr = (updateCtr - 1);
                                delIcon = ui.mcInterface.actBar.getChildByName("i6");
                                if (delIcon)
                                {
                                    if (delIcon.icon2 != null)
                                    {
                                        delIcon.ts = 0;
                                    };
                                    delIcon.actObj = world.actions.active[POTION_SLOT];
                                };
                                world.actions.active[POTION_SLOT].ts = 0;
                                world.lockdownPots = false;
                            };
                            ai = 0;
                            ai = 0;
                            while (ai < updateCtr)
                            {
                                actObj = resObj.actions.active[ai];
                                uiSlot = ((actObj.ref == "i1") ? POTION_SLOT : ai);
                                if (!isNewClass)
                                {
                                    isNotUnlocked = (ui.mcInterface.actBar.getChildByName(("i" + (uiSlot + 1))).cnt.transform.colorTransform.toString().indexOf("0.09765625") > -1);
                                    if (((resObj.actions.active[uiSlot].isOK) && (isNotUnlocked)))
                                    {
                                        existing = ui.mcInterface.actBar.getChildByName(("i" + (uiSlot + 1)));
                                        existing.addEventListener(MouseEvent.CLICK, actIconClick, false, 0, true);
                                        existing.buttonMode = true;
                                        existing.cnt.transform.colorTransform = new ColorTransform();
                                        world.getActionByRef(String(world.actionMap[uiSlot])).isOK = true;
                                    };
                                }
                                else
                                {
                                    actObj.sArg1 = "";
                                    actObj.sArg2 = "";
                                    world.actions.active[uiSlot] = actObj;
                                    actObj.ts = 0;
                                    actObj.actID = -1;
                                    actObj.lock = false;
                                    world.actionMap[uiSlot] = actObj.ref;
                                    if (!ApplicationDomain.currentDomain.hasDefinition("ib2"))
                                    {
                                        trace(("[Load] ERR missing linkage ib2 sAct slot " + uiSlot));
                                    }
                                    else
                                    {
                                        actIconClass = (getDefinitionByName("ib2") as Class);
                                        actIcon = new (actIconClass)();
                                        actIconMC = ui.mcInterface.actBar.addChild(actIcon);
                                        blankMC = ui.mcInterface.actBar.getChildByName(("blank" + uiSlot));
                                        actIconMC.x = blankMC.x;
                                        actIconMC.width = 42;
                                        actIconMC.height = 39;
                                        actIconMC.name = String(("i" + (uiSlot + 1)));
                                        actIconMC.actionIndex = uiSlot;
                                        actIconMC.actObj = actObj;
                                        actIconMC.icon2 = null;
                                        actIconMC.tQty.visible = false;
                                        actIconMC.y = (actIconMC.y - 6);
                                        updateIcons([actIconMC], actObj.icon.split(","), null);
                                        blankMC.visible = false;
                                        actIconMC.addEventListener(MouseEvent.MOUSE_OVER, actIconOver, false, 0, true);
                                        actIconMC.addEventListener(MouseEvent.MOUSE_OUT, actIconOut, false, 0, true);
                                        actIconMC.mouseChildren = false;
                                        if (((!(actObj.auto == null)) && (actObj.auto == true)))
                                        {
                                            world.actions.auto = world.actions.active[uiSlot];
                                        }
                                        else
                                        {
                                            world.actions.active[uiSlot].auto = false;
                                        };
                                        if (actObj.isOK)
                                        {
                                            actIconMC.addEventListener(MouseEvent.CLICK, actIconClick, false, 0, true);
                                            actIconMC.buttonMode = true;
                                        }
                                        else
                                        {
                                            c = new Color();
                                            c.setTint(0x333333, 0.9);
                                            actIconMC.cnt.transform.colorTransform = c;
                                        };
                                    };
                                };
                                ai = (ai + 1);
                            };
                            world.myAvatar.dataLeaf.passives = [];
                            if (resObj.actions.passive != null)
                            {
                                ai = 0;
                                while (ai < resObj.actions.passive.length)
                                {
                                    actObj = copyObj(resObj.actions.passive[ai]);
                                    actObj.sArg1 = "";
                                    actObj.sArg2 = "";
                                    world.actions.passive.push(actObj);
                                    if (actObj.auras != null)
                                    {
                                        i = 0;
                                        while (i < actObj.auras.length)
                                        {
                                            world.myAvatar.dataLeaf.passives.push(actObj.auras[i]);
                                            i = (i + 1);
                                        };
                                    };
                                    ai = (ai + 1);
                                };
                            };
                            if (((isNewClass) && (litePreference.data.bAuras)))
                            {
                                pAurasUI.classChanged();
                                tAurasUI.classChanged();
                            };
                            isNewClass = false;
                            break;
                        case "seia":
                            world.lockdownPots = false;
                            if (resObj.iRes == 1)
                            {
                                ai = 0;
                                while (ai < world.actions.active.length)
                                {
                                    o = world.actions.active[ai];
                                    if (o)
                                    {
                                        if (o.ref == "i1")
                                        {
                                            if (("tgtMax" in o))
                                            {
                                                delete o.tgtMax;
                                            };
                                            if (("tgtMin" in o))
                                            {
                                                delete o.tgtMin;
                                            };
                                            if (("auras" in o))
                                            {
                                                delete o.auras;
                                            };
                                            if (!world.actionTimeCheck(o, true))
                                            {
                                                if (o.OldCD == null)
                                                {
                                                    o.OldCD = o.cd;
                                                };
                                            }
                                            else
                                            {
                                                if (world.actionTimeCheck(o, true))
                                                {
                                                    o.ts = 0;
                                                };
                                            };
                                            for (s in resObj.o)
                                            {
                                                if (((((!(s == "nam")) && (!(s == "ref"))) && (!(s == "desc"))) && (!(s == "typ"))))
                                                {
                                                    o[s] = resObj.o[s];
                                                };
                                            };
                                            world.lockdownPots = false;
                                        };
                                    };
                                    ai = (ai + 1);
                                };
                            };
                            if (equipPotionOnSeia)
                            {
                                world.testAction(world.getActionByRef(String(world.actionMap[5])));
                                equipPotionOnSeia = false;
                            };
                            break;
                        case "stu":
                            avt = world.myAvatar;
                            unm = sfc.myUserName;
                            uoLeaf = world.uoTreeLeaf(unm);
                            if (resObj.wDPS != null)
                            {
                                uoLeaf.wDPS = resObj.wDPS;
                            };
                            if (resObj.mDPS != null)
                            {
                                uoLeaf.mDPS = resObj.mDPS;
                            };
                            if (uoLeaf.sta == null)
                            {
                                uoLeaf.sta = {};
                            };
                            for (stuS in resObj.sta)
                            {
                                uoLeaf.sta[stuS] = resObj.sta[stuS];
                                if (stats.indexOf(stuS.substr(1)) > -1)
                                {
                                    uoLeaf.sta[stuS] = int(uoLeaf.sta[stuS]);
                                }
                                else
                                {
                                    uoLeaf.sta[stuS] = Number(uoLeaf.sta[stuS]);
                                };
                                if (stuS.toLowerCase().indexOf("$tha") > -1)
                                {
                                    actObj = world.getAutoAttack();
                                    if ((((!(actObj == null)) && (!(uoLeaf == null))) && (!(uoLeaf.sta == null))))
                                    {
                                        cd = Math.round((actObj.cd * (1 - Math.min(Math.max(uoLeaf.sta.$tha, -1), 0.5))));
                                        if (world.autoActionTimer.running)
                                        {
                                            world.autoActionTimer.delay = (world.autoActionTimer.delay - (world.autoActionTimer.delay - cd));
                                            world.autoActionTimer.delay = (world.autoActionTimer.delay + 100);
                                            world.autoActionTimer.reset();
                                            world.autoActionTimer.start();
                                        }
                                        else
                                        {
                                            world.autoActionTimer.delay = cd;
                                        };
                                    }
                                    else
                                    {
                                        trace("[Resp] ERR stu: login event order error");
                                    };
                                    hasteCoeff = (1 - Math.min(Math.max(uoLeaf.sta.$tha, -1), 0.5));
                                    world.GCD = Math.round((hasteCoeff * world.GCDO));
                                    for each (actObj in world.actions.active)
                                    {
                                        if (actObj != null)
                                        {
                                            if (((((actObj.isOK) && (!(world.getActIcons(actObj)[0] == null))) && (world.getActIcons(actObj)[0].icon2 == null)) && ((now - actObj.ts) < (actObj.cd * hasteCoeff))))
                                            {
                                                world.coolDownAct(actObj, ((actObj.cd * hasteCoeff) - (now - actObj.ts)), now);
                                            };
                                        };
                                    };
                                };
                                if (stuS.toLowerCase().indexOf("$cmc") > -1)
                                {
                                    world.updateActBar();
                                };
                            };
                            if (resObj.tempSta != null)
                            {
                                uoLeaf.tempSta = resObj.tempSta;
                                if (("updatePStats" in world.map))
                                {
                                    world.map.updatePStats();
                                };
                            };
                            if (resObj.statPoints != null)
                            {
                                uoLeaf.statPoints = int(resObj.statPoints);
                            };
                            if (resObj.statAllocation != null)
                            {
                                uoLeaf.statAllocation = resObj.statAllocation;
                            };
                            if (avt != null)
                            {
                                world.updatePortrait(avt);
                            };
                            if (statsNewClass)
                            {
                                baseClassStats = new Object();
                                for (stu in resObj.sta)
                                {
                                    baseClassStats[stu] = resObj.sta[stu];
                                };
                                if (mcStatsPanel)
                                {
                                    mcStatsPanel.updateBase();
                                };
                                statsNewClass = false;
                            };
                            if (mcStatsPanel)
                            {
                                mcStatsPanel.update();
                            };
                            break;
                        case "event":
                            world.mapEventTrigger(resObj);
                            break;
                        case "modinfo":
                            world.map.showModInfo(resObj);
                            break;
                        case "modinc":
                            if (resObj.bSuccess)
                            {
                                world.map.hideLoading();
                                world.map.show(resObj.events);
                                world.modID = int(resObj.mID);
                            }
                            else
                            {
                                chatF.pushMsg("warning", resObj.msg, "SERVER", "", 0);
                            };
                            break;
                        case "ia":
                            if (("iaPathMC" in resObj))
                            {
                                try
                                {
                                    mc = world;
                                    mcPath = resObj.iaPathMC.split(".");
                                    while (mcPath.length > 0)
                                    {
                                        s = String(mcPath.shift());
                                        if (mc.getChildByName(s) != null)
                                        {
                                            mc = (mc.getChildByName(s) as MovieClip);
                                        }
                                        else
                                        {
                                            mc = mc[s];
                                        };
                                    };
                                }
                                catch(e:Error)
                                {
                                    trace(((("[Resp] ERR ia path " + resObj.iaPathMC) + ": ") + e.message));
                                };
                            }
                            else
                            {
                                if (resObj.str != null)
                                {
                                    avt = world.getAvatarByUserID(int(resObj.str));
                                    if (avt != null)
                                    {
                                        mc = avt.pMC;
                                    };
                                }
                                else
                                {
                                    mc = MovieClip(world.CHARS.getChildByName(resObj.oName));
                                };
                            };
                            if (((!(mc == null)) && (!(mc == world))))
                            {
                                try
                                {
                                    switch (resObj.typ)
                                    {
                                        case "rval":
                                            mc.userName = resObj.unm;
                                            mc.iaF(resObj);
                                            break;
                                        case "str":
                                            if (resObj.str == null)
                                            {
                                                mc.userName = resObj.unm;
                                            };
                                            mc.iaF(resObj);
                                            break;
                                        case "flourish":
                                            mc.userName = resObj.unm;
                                            if (resObj.oFrame != null)
                                            {
                                                mc.gotoAndPlay(resObj.oFrame);
                                            }
                                            else
                                            {
                                                if ((("iaFrame" in mc) && (!(mc.iaFrame == null))))
                                                {
                                                    mc.gotoAndPlay(mc.iaFrame);
                                                };
                                            };
                                            break;
                                    };
                                }
                                catch(e:Error)
                                {
                                    trace(("[Resp] ERR ia: " + e.message));
                                };
                            };
                            break;
                        case "siau":
                            world.updateCellMap(resObj);
                            break;
                        case "umsg":
                            addUpdate(resObj.s);
                            break;
                        case "gi":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (((resObj.owner + " has invited you to join the guild ") + resObj.gName) + ". Do you accept?");
                            modalO.callback = world.doGuildAccept;
                            modalO.params = {
                                "guildID":resObj.guildID,
                                "owner":resObj.owner
                            };
                            modalO.btns = "dual";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            chatF.pushMsg("server", ((resObj.owner + " has invited you to join the guild ") + resObj.gName), "SERVER", "", 0);
                            break;
                        case "gd":
                            chatF.pushMsg("server", (resObj.unm + " has declined your invitation."), "SERVER", "", 0);
                            break;
                        case "ga":
                            avt = world.getAvatarByUserName(resObj.unm);
                            if (avt != null)
                            {
                                avt.updateGuild(resObj.guild);
                                if (avt.isMyAvatar)
                                {
                                    chatF.chn.guild.act = 1;
                                    chatF.pushMsg("server", "You have joined the guild.", "SERVER", "", 0);
                                }
                                else
                                {
                                    if ((((((!(world.myAvatar == null)) && (!(world.myAvatar.objData == null))) && (!(world.myAvatar.objData.guild == null))) && (!(resObj.guild == null))) && (world.myAvatar.objData.guild.Name == resObj.guild.Name)))
                                    {
                                        chatF.pushMsg("server", (avt.pnm + " has joined the guild."), "SERVER", "", 0);
                                        world.myAvatar.updateGuild(resObj.guild);
                                    };
                                };
                            }
                            else
                            {
                                if ((((((!(world.myAvatar == null)) && (!(world.myAvatar.objData == null))) && (!(world.myAvatar.objData.guild == null))) && (!(resObj.guild == null))) && (resObj.guild.Name == world.myAvatar.objData.guild.Name)))
                                {
                                    chatF.pushMsg("server", (resObj.unm + " has joined the guild."), "SERVER", "", 0);
                                    world.myAvatar.updateGuild(resObj.guild);
                                };
                            };
                            break;
                        case "gr":
                            avt = world.getAvatarByUserName(resObj.unm);
                            if (avt != null)
                            {
                                avt.updateGuild(null);
                                if (avt.isMyAvatar)
                                {
                                    chatF.chn.guild.act = 0;
                                    chatF.pushMsg("server", "You have been removed from the guild.", "SERVER", "", 0);
                                };
                            };
                            break;
                        case "guildDelete":
                            avt = world.getAvatarByUserName(resObj.unm);
                            if (avt != null)
                            {
                                avt.updateGuild(null);
                                if (avt.isMyAvatar)
                                {
                                    chatF.chn.guild.act = 0;
                                    chatF.pushMsg("server", resObj.msg, "SERVER", "", 0);
                                };
                            };
                            break;
                        case "gMOTD":
                            if ((((!(world.myAvatar == null)) && (!(world.myAvatar.objData == null))) && (!(world.myAvatar.objData.guild == null))))
                            {
                                world.myAvatar.objData.guild.MOTD = resObj.MOTD[0];
                            };
                            break;
                        case "updateGuild":
                            try
                            {
                                if (((!(world.myAvatar == null)) && (!(world.myAvatar.objData == null))))
                                {
                                    world.myAvatar.updateGuild(resObj.guild);
                                    if (resObj.guild != null)
                                    {
                                        chatF.chn.guild.act = 1;
                                    };
                                }
                                else
                                {
                                    pendingSelfGuild = resObj.guild;
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR siau updateGuild: " + e.message));
                            };
                            if (resObj.msg != null)
                            {
                                chatF.pushMsg("server", resObj.msg, "SERVER", "", 0);
                            };
                            break;
                        case "gc":
                            avt = world.getAvatarByUserID(resObj.uid);
                            if (avt != null)
                            {
                                avt.initGuild(resObj.guild);
                            };
                            break;
                        case "interior":
                            break;
                        case "guildhall":
                            break;
                        case "guildinv":
                            break;
                        case "pi":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (resObj.owner + " has invited you to join their group.  Do you accept?");
                            modalO.callback = world.doPartyAccept;
                            modalO.params = {"pid":resObj.pid};
                            modalO.btns = "dual";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            chatF.pushMsg("server", (resObj.owner + " has invited you to a group."), "SERVER", "", 0);
                            break;
                        case "pa":
                            if (world.partyOwner == "")
                            {
                                world.partyOwner = resObj.owner;
                            };
                            supressMupltiples = false;
                            if (world.partyID == -1)
                            {
                                world.partyID = resObj.pid;
                                chatF.chn.party.act = 1;
                                if (resObj.owner.toLowerCase() != sfc.myUserName)
                                {
                                    chatF.pushMsg("server", "You have joined the party.", "SERVER", "", 0);
                                    supressMupltiples = true;
                                };
                            };
                            i = 0;
                            while (i < resObj.ul.length)
                            {
                                unm = resObj.ul[i];
                                if (unm.toLowerCase() != sfc.myUserName)
                                {
                                    world.addPartyMember(unm);
                                    if (!supressMupltiples)
                                    {
                                        chatF.pushMsg("server", (unm + " has joined the party."), "SERVER", "", 0);
                                    };
                                };
                                i = (i + 1);
                            };
                            break;
                        case "pr":
                            isYou = false;
                            nam = world.partyOwner;
                            world.partyOwner = resObj.owner;
                            if (nam != world.partyOwner)
                            {
                                chatF.pushMsg("server", (world.partyOwner + " is now the party leader."), "SERVER", "", 0);
                            };
                            if (resObj.unm.toLowerCase() == sfc.myUserName.toLowerCase())
                            {
                                isYou = true;
                                chatF.chn.party.act = 0;
                            };
                            if (resObj.typ == "k")
                            {
                                if (isYou)
                                {
                                    chatF.pushMsg("server", "You have been removed from the party", "SERVER", "", 0);
                                }
                                else
                                {
                                    chatF.pushMsg("server", (resObj.unm + " has been removed from the party"), "SERVER", "", 0);
                                };
                            }
                            else
                            {
                                if (resObj.typ == "l")
                                {
                                    if (isYou)
                                    {
                                        chatF.pushMsg("server", "You have left the party", "SERVER", "", 0);
                                    }
                                    else
                                    {
                                        chatF.pushMsg("server", (resObj.unm + " has left the party"), "SERVER", "", 0);
                                    };
                                };
                            };
                            world.removePartyMember(String(resObj.unm).toLowerCase());
                            break;
                        case "pp":
                            nam = world.partyOwner;
                            world.partyOwner = resObj.owner;
                            if (nam != world.partyOwner)
                            {
                                chatF.pushMsg("server", (world.partyOwner + " is now the party leader."), "SERVER", "", 0);
                            };
                            world.updatePartyFrame();
                            break;
                        case "ps":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (resObj.unm + " wants to summon you to them.  Do you accept?");
                            modalO.callback = world.acceptPartySummon;
                            modalO.params = resObj;
                            modalO.btns = "dual";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            chatF.pushMsg("server", (resObj.unm + " is trying to summon you to them."), "SERVER", "", 0);
                            break;
                        case "pd":
                            chatF.pushMsg("server", (resObj.unm + " has declined your invitation."), "SERVER", "", 0);
                            break;
                        case "pc":
                            if (world.partyID > -1)
                            {
                                chatF.pushMsg("server", "Your party has been disbanded", "SERVER", "", 0);
                            };
                            world.partyID = -1;
                            world.partyOwner = "";
                            world.partyMembers = new Vector.<String>();
                            world.updatePartyFrame();
                            chatF.chn.party.act = 0;
                            if (chatF.chn.cur == chatF.chn.party)
                            {
                                chatF.chn.cur = chatF.chn.zone;
                            };
                            if (chatF.chn.lastPublic == chatF.chn.party)
                            {
                                chatF.chn.lastPublic = chatF.chn.zone;
                            };
                            break;
                        case "PVPQ":
                            world.handlePVPQueue(resObj);
                            break;
                        case "PVPI":
                            world.receivePVPInvite(resObj);
                            break;
                        case "PVPE":
                            relayPVPEvent(resObj);
                            break;
                        case "PVPS":
                            updatePVPScore(resObj.pvpScore);
                            break;
                        case "PVPC":
                            world.PVPResults.pvpScore = resObj.pvpScore;
                            world.PVPResults.team = resObj.team;
                            world.PVPResults.ts = new Date().getTime();
                            updatePVPScore(resObj.pvpScore);
                            togglePVPPanel("results");
                            break;
                        case "pvpbreakdown":
                            break;
                        case "di":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (resObj.owner + " has challenged you to a duel.  Do you accept?");
                            modalO.callback = world.doDuelAccept;
                            modalO.params = {"unm":resObj.owner};
                            modalO.btns = "dual";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            chatF.pushMsg("server", (resObj.owner + " has challenged you to a duel."), "SERVER", "", 0);
                            break;
                        case "DuelEX":
                            world.duelExpire();
                            break;
                        case "loadFactions":
                            world.myAvatar.initFactions(resObj.factions);
                            break;
                        case "addFaction":
                            world.myAvatar.addFaction(resObj.faction);
                            break;
                        case "loadFriendsList":
                            world.myAvatar.initFriendsList(resObj.friends);
                            break;
                        case "requestFriend":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.strBody = (resObj.unm + " has invited you to be friends. Do you accept?");
                            modalO.callback = world.addFriend;
                            modalO.params = {
                                "ID":resObj.ID,
                                "unm":resObj.unm
                            };
                            modalO.btns = "dual";
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            chatF.pushMsg("server", (resObj.unm + " has invited you to be friends."), "SERVER", "", 0);
                            break;
                        case "addFriend":
                            world.myAvatar.addFriend(resObj.friend);
                            break;
                        case "updateFriend":
                            world.myAvatar.updateFriend(resObj.friend);
                            break;
                        case "deleteFriend":
                            world.myAvatar.deleteFriend(resObj.ID);
                            break;
                        case "isModerator":
                            modal = null;
                            modalO = null;
                            modal = new ModalMC();
                            modalO = {};
                            modalO.btns = "mono";
                            if (resObj.val)
                            {
                                modalO.strBody = (resObj.unm + " is staff!");
                                modalO.glow = "gold,medium";
                                chatF.pushMsg("server", (resObj.unm + " is staff!"), "SERVER", "", 0);
                            }
                            else
                            {
                                modalO.strBody = (resObj.unm + " is NOT staff!");
                                modalO.glow = "red,medium";
                                chatF.pushMsg("warning", (resObj.unm + " is NOT staff!"), "SERVER", "", 0);
                            };
                            ui.ModalStack.addChild(modal);
                            modal.init(modalO);
                            break;
                        case "loadWarVars":
                            world.objResponse["loadWarVars"] = resObj;
                            world.dispatchEvent(new Event("loadWarVars"));
                            break;
                        case "setAchievement":
                            world.updateAchievement(resObj.field, resObj.index, resObj.value);
                            break;
                        case "loadQuestStringData":
                            world.objQuestString = resObj.obj;
                            world.dispatchEvent(new Event("QuestStringData_Complete"));
                            break;
                        case "getAdData":
                            if (resObj.bSuccess == 1)
                            {
                                world.adData = resObj.bh;
                                world.dispatchEvent(new Event("getAdData"));
                            };
                            break;
                        case "getAdReward":
                            world.myAvatar.objData.iDailyAds = (world.myAvatar.objData.iDailyAds + 1);
                            world.adData = null;
                            if (world.myAvatar.objData.iDailyAds < world.myAvatar.objData.iDailyAdCap)
                            {
                                world.sendGetAdDataRequest();
                            };
                            world.myAvatar.objData.intGold = (world.myAvatar.objData.intGold + int(resObj.iGold));
                            setGoldDisplay(world.myAvatar.objData.intGold);
                            if (((ui.mcPopup.currentLabel == "HouseInventory") || (ui.mcPopup.currentLabel == "Inventory")))
                            {
                                MovieClip(ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshCoins"});
                            };
                            world.myAvatar.objData.intCoins = (world.myAvatar.objData.intCoins + int(resObj.iCoins));
                            sMsg = (("Congratulations! You just received <font color='#FFCC00'><b>" + resObj.iGold) + " Gold</b></font>");
                            if (resObj.iCoins > 0)
                            {
                                sMsg = (sMsg + ((" and <font color='#990099'><b>" + resObj.iCoins) + " Adventure Coins</b></font>"));
                            };
                            sMsg = (sMsg + " from Ballyhoo.");
                            showMessageBox(sMsg);
                            break;
                        case "xpboost":
                            manageXPBoost(resObj);
                            break;
                        case "gboost":
                            manageGBoost(resObj);
                            break;
                        case "repboost":
                            manageRepBoost(resObj);
                            break;
                        case "cpboost":
                            manageCPBoost(resObj);
                            break;
                        case "gettimes":
                            a = [];
                            for (s in resObj.o)
                            {
                                o = resObj.o[s];
                                o.s = s;
                                a.push(o);
                            };
                            a.sortOn("t", (Array.NUMERIC | Array.DESCENDING));
                            i = 0;
                            while (i < a.length)
                            {
                                o = a[i];
                                trace(((((((((("[Resp] gettimes: " + o.s) + ",") + o.t) + ",") + o.n) + ",") + numToStr((o.t / o.n))) + ",") + Math.round(o.d)));
                                i = (i + 1);
                            };
                            break;
                        case "clockTick":
                            world.mapEventTrigger(resObj);
                            break;
                        case "castWait":
                            try
                            {
                                world.map.fishGame.castingWait(resObj.wait, resObj.derp);
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR castWait: " + e.message));
                            };
                            break;
                        case "CatchResult":
                            world.myAvatar.addRep(20, resObj.catchResult.myRep);
                            try
                            {
                                world.map.fishGame.showCatch(resObj);
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR CatchResult showCatch: " + e.message));
                            };
                            break;
                        case "alchOnStart":
                            try
                            {
                                world.map.alchemyGame.onStart(resObj);
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR alchOnStart: " + e.message));
                            };
                            break;
                        case "alchComplete":
                            try
                            {
                                world.map.alchemyGame.checkComplete(resObj);
                            }
                            catch(e:Error)
                            {
                                trace(("[Resp] ERR alchComplete: " + e.message));
                            };
                            break;
                        case "alchStart":
                        case "alchDone":
                            break;
                        case "spellOnStart":
                            world.map.mcGame.spellOnStart(resObj);
                            break;
                        case "spellComplete":
                            world.map.mcGame.spellComplete(resObj);
                            break;
                        case "spellWaitTimer":
                            world.map.mcGame.spellWaitTimer(resObj);
                            break;
                        case "playerDeath":
                            world.mapEventTrigger(resObj);
                            break;
                        case "getScrolls":
                            try
                            {
                                world.scrollData = resObj.scrolls;
                                world.map.initScrollData();
                            }
                            catch(e)
                            {
                                trace(("[Resp] ERR getScrolls initScrollData: " + e));
                            };
                            break;
                        case "turninscroll":
                            if (resObj.IDs != null)
                            {
                                i = 0;
                                while (i < resObj.IDs.length)
                                {
                                    world.myAvatar.updateScrolls(int(resObj.IDs[i]));
                                    i = (i + 1);
                                };
                                s = "";
                                i = 0;
                                while (i < 500)
                                {
                                    s = (s + String.fromCharCode(0));
                                    i = (i + 1);
                                };
                                world.myAvatar.objData.pending = s;
                                try
                                {
                                    world.map.displayTurnins(resObj.IDs);
                                }
                                catch(e)
                                {
                                    trace(("[Resp] ERR turninscroll displayTurnins: " + e));
                                };
                            };
                            break;
                        case "getapop":
                            if (resObj.apopData != null)
                            {
                                apopTree[String(resObj.apopData.apopID)] = resObj.apopData;
                                if (!resObj.bQuests)
                                {
                                    createApop();
                                };
                            };
                            break;
						case "loadTitles":
                            if (resObj.success)
                            {
                                ui.mcPopup.mcTitles.data = resObj.lists;
                                ui.mcPopup.mcTitles.initLists();
                            }
                            break;
                        case "updateTitle":
                            if (!resObj.success) return;

                            avt = world.getAvatarByUserID(int(resObj.uid));

                            if (avt != null)
                            {
                                switch (resObj.type)
                                {
                                    case "equip":
                                        avt.objData.title = resObj.title;
                                        if (avt.pMC != null)
                                        {
                                            avt.pMC.updateTitleLabel(resObj.title);
                                        }
                                        if (avt == world.myAvatar)
                                        {
                                            MsgBox.notify("Your title has been successfully changed.");
                                        }
                                        break;

                                    case "unequip":
                                        avt.objData.title = null;
                                        if (avt.pMC != null)
                                        {
                                            avt.pMC.updateTitleLabel(null);
                                        }
                                        if (avt == world.myAvatar)
                                        {
                                            MsgBox.notify("Successfully unequipped the title.");
                                        }
                                        break;
                                }

                                // The server broadcasts title changes to the room. Only the
                                // local client with the Titles popup open needs its action text refreshed.
                                if (((ui != null) && (ui.mcPopup != null) && (ui.mcPopup.currentLabel == "Titles") && (ui.mcPopup.mcTitles != null)))
                                {
                                    ui.mcPopup.mcTitles.updateActionText();
                                }
                            }
                            break;
                        case "mailList":
                        case "mailNew":
                        case "mailClaim":
                        case "mailBody":
                            if (mailHub != null)
                            {
                                mailHub.onPacket(resObj);
                            };
                    };
                };
                try
                {
                    if (world.map.Events != null)
                    {
                        if (world.map.Events[cmd] != null)
                        {
                            trace(("[Resp] map event: " + cmd));
                            world.map.responseEvent(cmd, resObj);
                        };
                    };
                }
                catch(e)
                {
                    trace(((("[Resp] ERR responseEvent " + cmd) + ": ") + e));
                };
            };
            addFrameScript(0, this.frame1, 11, this.frame12, 12, this.frame13, 22, this.frame23, 32, this.frame33, 42, this.frame43);
            try
            {
                //Security.allowDomain("*.aq.com");
            }
            catch(e:Error)
            {
            };
            this.addEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage);
            this.sfc = new SmartFoxClient();
            this.sfc.debug = false;
            this.sfc.smartConnect = false;
            gameSelf = this;
            this.sfc.addEventListener(SFSEvent.onConnection, onConnectionHandler);
            this.sfc.addEventListener(SFSEvent.onConnectionLost, onConnectionLostHandler);
            this.sfc.addEventListener(SFSEvent.onConnectionResume, onConnectionResumeHandler);
            this.sfc.addEventListener(SFSEvent.onLogin, onLoginHandler);
            this.sfc.addEventListener(SFSEvent.onLogout, onLogoutHandler);
            this.sfc.addEventListener(SFSEvent.onObjectReceived, onObjectReceivedHandler);
            this.sfc.addEventListener(SFSEvent.onRoundTripResponse, onRoundTripResponseHandler);
            this.sfc.addEventListener(SFSEvent.onUserLeaveRoom, onUserLeaveRoomHandler);
            this.flushPendingSelfInitData = applyPendingSelfInitData;
            this.sfc.addEventListener(SFSEvent.onExtensionResponse, onExtensionResponseHandler);
            this.classCatMap.M1.ratios = [0.27, 0.3, 0.22, 0.05, 0.1, 0.06];
            this.classCatMap.M2.ratios = [0.2, 0.22, 0.33, 0.05, 0.1, 0.1];
            this.classCatMap.M3.ratios = [0.24, 0.2, 0.2, 0.24, 0.07, 0.05];
            this.classCatMap.M4.ratios = [0.3, 0.18, 0.3, 0.02, 0.06, 0.14];
            this.classCatMap.C1.ratios = [0.06, 0.2, 0.11, 0.33, 0.15, 0.15];
            this.classCatMap.C2.ratios = [0.08, 0.27, 0.1, 0.3, 0.1, 0.15];
            this.classCatMap.C3.ratios = [0.06, 0.23, 0.05, 0.28, 0.28, 0.1];
            this.classCatMap.S1.ratios = [0.22, 0.18, 0.21, 0.08, 0.08, 0.23];
            this.userPreference = SharedObject.getLocal("AQWUserPref", "/");
            this.litePreference = SharedObject.getLocal("AQLite_Data", "/");
            this.inituoPref();
            this.initlitePref();
            this.initKeybindPref();
            if (this.userPreference.data.quality == null)
            {
                this.userPreference.data.quality = "AUTO";
            };
            this.initArrRep();
            if (this.litePreference.data.bChatUI)
            {
                this.chatF = new Chat2(this);
                this.intChatMode = 1;
            }
            else
            {
                this.chatF = new Chat();
                this.chatF.rootClass = this;
                this.intChatMode = 0;
            };
        }

        public static function vurl(_arg_1:String):String
        {
            if (_arg_1 == null)
            {
                return (_arg_1);
            };
            _arg_1 = _arg_1.replace(/^\s+|\s+$/g, "");
            if (((((_arg_1.length == 0) || (_arg_1.indexOf("file://") == 0)) || (_arg_1.indexOf("?v=") >= 0)) || (_arg_1.indexOf("&v=") >= 0)))
            {
                return (_arg_1);
            };
            return ((_arg_1 + ((_arg_1.indexOf("?") < 0) ? "?v=" : "&v=")) + vParam);
        }

        public static function gTrace(_arg_1:*):*
        {
            if (Game.ISWEB)
            {
                if (!ExternalInterface.available)
                {
                    return;
                };
                ExternalInterface.call("console.log", _arg_1);
            }
            else
            {
                trace(_arg_1);
            };
        }

        public static function trim(_arg_1:String):String
        {
            if (_arg_1 == null)
            {
                return ("");
            };
            return (_arg_1.replace(/^\s+|\s+$/g, ""));
        }

        public static function XMLtoObject(_arg_1:XML):*
        {
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            var _local_2:* = {};
            for (_local_3 in _arg_1.attributes())
            {
                _local_2[String(_arg_1.attributes()[_local_3].name())] = String(_arg_1.attributes()[_local_3]);
            };
            for (_local_4 in _arg_1.children())
            {
                _local_5 = _arg_1.children()[_local_4].name();
                if (_local_2[_local_5] == undefined)
                {
                    _local_2[_local_5] = [];
                };
                _local_2[_local_5].push(XMLtoObject(_arg_1.children()[_local_4]));
            };
            return (_local_2);
        }

        public static function convertXMLtoObject(_arg_1:XML):*
        {
            var _local_3:*;
            var _local_4:*;
            var _local_5:XML;
            var _local_6:*;
            var _local_2:* = {};
            for (_local_3 in _arg_1.attributes())
            {
                _local_2[String(_arg_1.attributes()[_local_3].name())] = String(_arg_1.attributes()[_local_3]);
            };
            for (_local_4 in _arg_1.children())
            {
                _local_5 = _arg_1.children()[_local_4];
                if (_local_5.nodeKind() == "text")
                {
                    if (_local_5 == parseFloat(_local_5).toString())
                    {
                        return (parseFloat(_local_5));
                    };
                    return (_local_5);
                };
                if (_local_5.nodeKind() == "element")
                {
                    _local_6 = _arg_1.children()[_local_4].name();
                    if (_local_2[_local_6] == null)
                    {
                        _local_2[_local_6] = convertXMLtoObject(_arg_1.children()[_local_4]);
                    }
                    else
                    {
                        if (!(_local_2[_local_6] is Array))
                        {
                            _local_2[_local_6] = [_local_2[_local_6]];
                        };
                        _local_2[_local_6].push(convertXMLtoObject(_arg_1.children()[_local_4]));
                    };
                };
            };
            return (_local_2);
        }

        private static function makeGrayscale(_arg_1:DisplayObject, _arg_2:int=0, _arg_3:Number=0.33):void
        {
            var _local_6:Color;
            if (_arg_1 == null)
            {
                return;
            };
            var _local_4:Array = [_arg_3, _arg_3, _arg_3, 0, 0, _arg_3, _arg_3, _arg_3, 0, 0, _arg_3, _arg_3, _arg_3, 0, 0, _arg_3, _arg_3, _arg_3, 1, 0];
            var _local_5:ColorMatrixFilter = new ColorMatrixFilter(_local_4);
            _arg_1.filters = [_local_5];
            if (_arg_2 != 0)
            {
                _local_6 = new Color();
                _local_6.brightness = -(_arg_2 / 100);
                _arg_1.transform.colorTransform = _local_6;
            };
        }

        private static function getCharStore():SharedObject
        {
            try
            {
                return (SharedObject.getLocal("AQWChars", "/", true));
            }
            catch(e:Error)
            {
            };
            try
            {
                return (SharedObject.getLocal("AQWChars", "/"));
            }
            catch(e:Error)
            {
            };
            return (null);
        }


        public function loadAccountCreation(_arg_1:String):*
        {
            this.mcAccount.removeChildAt(0);
            var _local_2:Loader = new AirLoader();
            trace((("newchar " + Game.serverFilePath) + _arg_1));
            _local_2.load(new URLRequest((Game.serverFilePath + _arg_1)), new LoaderContext(false, new ApplicationDomain(null)));
            this.mcAccount.addChild(_local_2);
        }

        public function onCSComplete(_arg_1:Event):void
        {
            trace("Character select loaded");
            if (((_arg_1 == null) || (_arg_1.currentTarget == null)))
            {
                return;
            };
            this.mcCharSelect = (_arg_1.currentTarget.content as MovieClip);
            if (this.mcCharSelect != null)
            {
                this.addChildAt(this.mcCharSelect, 1);
            };
            if (((!(this.csLoader == null)) && (!(this.csLoader.contentLoaderInfo == null))))
            {
                this.csLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onCSComplete);
                this.csLoader.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onCSProgress);
                this.csLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onCSError);
            };
            if (((!(this.loader == null)) && (!(this.loader.parent == null))))
            {
                this.loader.parent.removeChild(this.loader);
                this.loader = null;
            };
        }

        public function onCSProgress(_arg_1:ProgressEvent):void
        {
            var _local_2:int;
            if (_arg_1 == null)
            {
                return;
            };
            this.csbLoaded = _arg_1.bytesLoaded;
            this.csbTotal = _arg_1.bytesTotal;
            if (((this.csbTotal > 0) && (!(this.loader == null))))
            {
                _local_2 = int(int(((this.csbLoaded / this.csbTotal) * 100)));
                if (((!(this.loader.mcPct == null)) && (this.loader.mcPct.hasOwnProperty("text"))))
                {
                    this.loader.mcPct.text = (_local_2 + "%");
                };
            };
        }

        public function onCSError(_arg_1:IOErrorEvent):void
        {
            trace(("Charselect load failed: " + ((_arg_1 != null) ? String(_arg_1) : "unknown error")));
            if (((!(this.csLoader == null)) && (!(this.csLoader.contentLoaderInfo == null))))
            {
                this.csLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onCSComplete);
                this.csLoader.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onCSProgress);
                this.csLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onCSError);
            };
            if (((!(this.loader == null)) && (!(this.loader.parent == null))))
            {
                this.loader.parent.removeChild(this.loader);
                this.loader = null;
            };
            gotoAndPlay("Login");
        }

        public function vswf(_arg_1:String):String
        {
            return (vurl(_arg_1));
        }

        public function monsterTreeWrite(_arg_1:int, _arg_2:Object, _arg_3:*=null):void
        {
            var _local_5:String;
            var _local_6:String;
            var _local_7:*;
            var _local_8:Avatar;
            var _local_9:Avatar;
            var _local_10:Avatar;
            var _local_11:Avatar;
            var _local_12:MovieClip;
            var _local_16:int;
            var _local_17:String;
            var _local_18:int;
            var _local_19:Object;
            var _local_20:String;
            var _local_21:Object;
            var _local_22:*;
            var _local_23:*;
            var _local_4:int;
            var _local_13:* = "";
            var _local_14:Object = {};
            var _local_15:Object = this.world.monTree[_arg_1];
            if (_local_15 != null)
            {
                _local_16 = -1;
                if (((!(_local_15 == null)) && (!(_local_15.intState == null))))
                {
                    _local_16 = _local_15.intState;
                };
                for (_local_17 in _arg_2)
                {
                    _local_6 = _local_17;
                    _local_7 = _arg_2[_local_17];
                    _local_14[_local_6] = _local_7;
                    if (_local_6.toLowerCase().indexOf("int") > -1)
                    {
                        _local_7 = Number(_local_7);
                    };
                    if (_local_6 == "react")
                    {
                        _local_7 = _local_7.split(",");
                        _local_18 = 0;
                        while (_local_18 < _local_7.length)
                        {
                            _local_7[_local_18] = Number(_local_7[_local_18]);
                            _local_18++;
                        };
                    };
                    _local_15[_local_6] = _local_7;
                };
                if (((!(_local_14.intState == null)) && (!(Number(_local_14.intState) == 2))))
                {
                    this.world.hudAuraClear(_local_15, false);
                };
                _local_13 = "";
                for (_local_13 in _local_14)
                {
                    _local_6 = _local_13;
                    _local_7 = _local_14[_local_13];
                    if (_local_6.toLowerCase().indexOf("evt:") < 0)
                    {
                        _local_10 = this.world.getMonster(_arg_1);
                        if (_local_10 != null)
                        {
                            if (_local_6.toLowerCase().indexOf("hp") > -1)
                            {
                                if (((!(_local_10 == null)) && (!(_local_10.objData == null))))
                                {
                                    _local_7 = Number(_local_7);
                                    _local_10.objData[_local_13] = _local_7;
                                    if (this.world.myAvatar.target == _local_10)
                                    {
                                        this.world.updatePortrait(_local_10);
                                    };
                                    if (((!(this.world.objLock == null)) && ((_local_6 == "intHP") && (_local_7 <= 0))))
                                    {
                                        this.world.intKillCount++;
                                        this.world.updatePadNames();
                                    };
                                    if (((!(_local_10.objData == null)) && (!(_local_10.objData.strFrame == undefined))))
                                    {
                                        if (_local_10.objData.strFrame == this.world.strFrame)
                                        {
                                            if (_local_7 <= 0)
                                            {
                                                if (((this.bAnalyzer) && ((_arg_3) || ((!(_local_14["targets"] == null)) && (_local_14["targets"].length > 0)))))
                                                {
                                                    if (this.bAnalyzer.isRunning())
                                                    {
                                                        for each (_local_20 in ((_arg_3) ? _arg_3 : _local_14["targets"]))
                                                        {
                                                            if (this.world.myAvatar.objData.strUsername.toLowerCase() == _local_20.toLowerCase())
                                                            {
                                                                this.bAnalyzer.addKill();
                                                            };
                                                        };
                                                    };
                                                };
                                                if ((((this.litePreference.data.bDisSelfMAnim) && (!(this.world.myAvatar.target == null))) && (this.world.myAvatar.target.dataLeaf.intState == 0)))
                                                {
                                                    this.world.cancelTarget();
                                                };
                                                _local_10.pMC.stopWalking();
                                                this.world.removeAuraFX(_local_10.pMC, "all");
                                                _local_10.pMC.die();
                                                for each (_local_19 in _local_15.auras)
                                                {
                                                    _local_19.casterType = null;
                                                    _local_19.casterId = null;
                                                };
                                                _local_15.auras = [];
                                                _local_15.targets = {};
                                                _local_10.target = null;
                                                if (("eventTrigger" in MovieClip(this.world.map)))
                                                {
                                                    this.world.map.eventTrigger({
                                                        "cmd":"monDeath",
                                                        "args":_arg_1,
                                                        "targets":_arg_2.targets
                                                    });
                                                };
                                                if (this.world.myAvatar.dataLeaf.targets[_local_10.objData.MonMapID] != null)
                                                {
                                                    delete this.world.myAvatar.dataLeaf.targets[_local_10.objData.MonMapID];
                                                };
                                                if (((this.world.strMapName == "trickortreat") && (this.world.strFrame == "Enter")))
                                                {
                                                    this.world.TrickOrTreatMonsterDead = true;
                                                    this.world.loadPlayerNPC();
                                                };
                                                if (((this.world.strMapName == "caroling") && (this.world.strFrame == "Enter")))
                                                {
                                                    this.world.CarolingMonsterKillCount = (this.world.CarolingMonsterKillCount + 1);
                                                    if (this.world.CarolingMonsterKillCount >= 5)
                                                    {
                                                        this.world.setTarget(null);
                                                        this.world.loadPlayerNPC();
                                                    };
                                                };
                                            };
                                        };
                                    };
                                };
                            };
                            if (_local_6.toLowerCase().indexOf("state") > -1)
                            {
                                if (((!(_local_10 == null)) && (!(_local_10.objData == null))))
                                {
                                    _local_7 = Number(_local_7);
                                    _local_10.objData[_local_13] = _local_7;
                                    if (_local_7 != 2)
                                    {
                                        for each (_local_21 in _local_10.dataLeaf.auras)
                                        {
                                            _local_21.casterType = null;
                                            _local_21.casterId = null;
                                        };
                                        _local_10.dataLeaf.auras = [];
                                    };
                                    if (((!(_local_10.objData.strFrame == null)) && (_local_10.objData.strFrame == this.world.strFrame)))
                                    {
                                        if ((((_local_7 == 1) && (!(_local_10.pMC == null))) && ((!(_local_10.pMC.x == _local_10.pMC.ox)) || (!(_local_10.pMC.y == _local_10.pMC.oy)))))
                                        {
                                            _local_10.pMC.walkTo(_local_10.pMC.ox, _local_10.pMC.oy, this.world.WALKSPEED);
                                        };
                                    };
                                    if (_local_7 != 2)
                                    {
                                        _local_15.targets = {};
                                    };
                                };
                            };
                            if (_local_6.toLowerCase().indexOf("dx") > -1)
                            {
                                _local_7 = Number(_local_7);
                                if ((((!(_local_10.objData == null)) && (!(_local_10.objData.strFrame == null))) && (_local_10.objData.strFrame == this.world.strFrame)))
                                {
                                    _local_22 = int(this.world.monTree[_arg_1].dx);
                                    _local_23 = int(this.world.monTree[_arg_1].dy);
                                    _local_10.pMC.walkTo(_local_22, _local_23, this.world.WALKSPEED);
                                };
                            };
                        };
                    };
                };
            };
        }

        public function userTreeWrite(uoName:String, uoLeafO:Object):void
        {
            var typ:String;
            var nam:String;
            var val:* = undefined;
            var monAvt:Avatar;
            var avtAvt:Avatar;
            var Mon:Avatar;
            var avt:Avatar;
            var pMC:MovieClip;
            var s:String;
            var intStateO:int;
            var healIcon:MovieClip;
            var su:* = undefined;
            var healIcon2:MovieClip;
            var i:int;
            var prop:String = "";
            var updated:Object = {};
            if (((uoName == null) || (uoLeafO == null)))
            {
                return;
            };
            var uoLeafSet:Object = {};
            var uoLeaf:Object = this.world.uoTree[uoName.toLowerCase()];
            avt = this.world.getAvatarByUserName(uoName);
            for (s in uoLeafO)
            {
                nam = s;
                val = uoLeafO[s];
                if ((((((nam.toLowerCase().indexOf("int") > -1) || (nam.toLowerCase() == "tx")) || (nam.toLowerCase() == "ty")) || (nam.toLowerCase() == "sp")) || (nam.toLowerCase() == "pvpTeam")))
                {
                    val = int(val);
                };
                if (((((((((((this.sfcSocial) && (!(uoLeaf == null))) && (!(this.world.myAvatar == null))) && (!(this.world.myAvatar.dataLeaf == null))) && (nam.toLowerCase() == "inthp")) && (!(uoName.toLowerCase() == this.sfc.myUserName))) && (uoLeaf.strFrame == this.world.myAvatar.dataLeaf.strFrame)) && ((!(this.world.bPvP)) || (uoLeaf.pvpTeam == this.world.myAvatar.dataLeaf.pvpTeam))) && (val > 0)) && (!(this.world.getFirstHeal() == null))))
                {
                    if (((val <= uoLeaf.intHP) && (((uoLeaf.intHP - val) >= (uoLeaf.intHPMax * 0.15)) || (val <= (uoLeaf.intHPMax * 0.5)))))
                    {
                        try
                        {
                            avt.pMC.showHealIcon();
                        }
                        catch(e:Error)
                        {
                            trace(("[Combat] ERR showHealIcon: " + e.message));
                        };
                    };
                    if (val > Math.round((uoLeaf.intHPMax * 0.5)))
                    {
                        try
                        {
                            healIcon = (avt.pMC.getChildByName("HealIconMC") as MovieClip);
                            if (healIcon != null)
                            {
                                healIcon.fClose();
                            };
                        }
                        catch(e:Error)
                        {
                            trace(("[Combat] ERR hideHealIcon: " + e.message));
                        };
                    };
                };
                if (nam.toLowerCase() == "afk")
                {
                    val = (val == "true");
                };
                updated[nam] = val;
                uoLeafSet[nam] = val;
            };
            intStateO = -1;
            if (this.world.uoTree[uoName.toLowerCase()] != null)
            {
                intStateO = this.world.uoTree[uoName.toLowerCase()].intState;
            };
            this.world.uoTreeLeafSet(uoName, uoLeafSet);
            uoLeaf = this.world.uoTree[uoName.toLowerCase()];
            if (this.world.isPartyMember(uoName))
            {
                this.world.updatePartyFrame({"unm":uoLeaf.strUsername});
            };
            prop = "";
            for (prop in updated)
            {
                val = updated[prop];
                if (prop.toLowerCase() == "strframe")
                {
                    this.world.manageAreaUser(uoName, "+");
                    su = this.world.getUserByName(uoName);
                    pMC = ((su != null) ? this.world.getMCByUserID(su.getId()) : null);
                    if (updated[prop] != this.world.strFrame)
                    {
                        if (((!(pMC == null)) && (!(pMC.stage == null))))
                        {
                            if (this.world.bPvP)
                            {
                                pMC.px = updated.px;
                                pMC.py = updated.py;
                                pMC.mvtd = updated.mvtd;
                                pMC.mvts = updated.mvts;
                                pMC.sp = updated.sp;
                                pMC.walkTo(updated.tx, updated.ty, updated.sp);
                            };
                            if (pMC.pAV != null)
                            {
                                pMC.pAV.hideMC();
                            };
                            if (((!(this.world.myAvatar == null)) && (pMC.pAV == this.world.myAvatar.target)))
                            {
                                this.world.setTarget(null);
                            };
                        };
                    }
                    else
                    {
                        if (updated.sp != null)
                        {
                            if (pMC != null)
                            {
                                pMC.walkTo(updated.tx, updated.ty, updated.sp);
                            };
                        }
                        else
                        {
                            this.world.objectByID(uoLeaf.entID);
                        };
                    };
                };
                if (prop.toLowerCase() == "sp")
                {
                    if (updated.strFrame == this.world.strFrame)
                    {
                    };
                };
                if (avt != null)
                {
                    if (((prop.toLowerCase().indexOf("inthp") > -1) || (prop.toLowerCase().indexOf("intmp") > -1)))
                    {
                        val = Number(val);
                        if (avt.objData != null)
                        {
                            avt.objData[prop] = val;
                        };
                        if (((avt.isMyAvatar) || (this.world.myAvatar.target == avt)))
                        {
                            this.world.updatePortrait(avt);
                        };
                        if (avt.isMyAvatar)
                        {
                            this.world.updateActBar();
                        };
                        if (((!(avt.pMC == null)) && (this.world.showHPBar)))
                        {
                            avt.pMC.updateHPBar();
                        };
                    };
                    if (avt.isMyAvatar)
                    {
                        if (prop.toLowerCase().indexOf("intsp") > -1)
                        {
                            val = Number(val);
                            if (avt.objData != null)
                            {
                                avt.objData[prop] = val;
                            };
                            if (((avt.isMyAvatar) || (this.world.myAvatar.target == avt)))
                            {
                                this.world.updatePortrait(avt);
                            };
                            if (avt.isMyAvatar)
                            {
                                this.world.updateActBar();
                            };
                            if (((!(avt.pMC == null)) && (this.world.showHPBar)))
                            {
                                avt.pMC.updateHPBar();
                            };
                        };
                    };
                    if (prop.toLowerCase().indexOf("intlevel") > -1)
                    {
                        val = Number(val);
                        if (avt.objData != null)
                        {
                            avt.objData[prop] = val;
                            if (((!(avt.isMyAvatar)) && (this.world.myAvatar.target == avt)))
                            {
                                this.showPortraitBox(avt, this.ui.mcPortraitTarget);
                            };
                        };
                    };
                    if (prop.toLowerCase().indexOf("intstate") > -1)
                    {
                        val = int(val);
                        if ((((!(avt.objData == null)) && (!(avt.pMC == null))) && (this.world.uoTree[uoName.toLowerCase()].strFrame == this.world.strFrame)))
                        {
                            if (((val == 1) && (intStateO == 0)))
                            {
                                if (avt.pMC.mcChar != null)
                                {
                                    avt.pMC.mcChar.gotoAndStop("Idle");
                                };
                                avt.pMC.scale(this.world.SCALE);
                            };
                            if (((val == 1) && (intStateO == 2)))
                            {
                                if (("eventTrigger" in MovieClip(this.world.map)))
                                {
                                };
                            };
                        };
                        if (avt.objData != null)
                        {
                            avt.objData[prop] = val;
                        };
                        if ((((val == 0) && (this.world.uoTree[uoName.toLowerCase()].strFrame == this.world.strFrame)) && (!(avt.pMC == null))))
                        {
                            avt.pMC.stopWalking();
                            avt.pMC.mcChar.gotoAndPlay("Feign");
                            this.world.removeAuraFX(avt.pMC, "all");
                            healIcon2 = (avt.pMC.getChildByName("HealIconMC") as MovieClip);
                            if (healIcon2 != null)
                            {
                                healIcon2.fClose();
                            };
                            if (avt.isMyAvatar)
                            {
                                this.world.cancelAutoAttack();
                                this.world.actionReady = false;
                                this.world.bitWalk = false;
                                if (this.world.map != null)
                                {
                                    this.world.map.transform.colorTransform = this.world.deathCT;
                                };
                                this.world.CHARS.transform.colorTransform = this.world.deathCT;
                                avt.pMC.transform.colorTransform = this.world.defaultCT;
                                this.world.showResCounter();
                            };
                        };
                        if (val != 2)
                        {
                            uoLeaf.targets = {};
                        };
                    };
                    if (prop.toLowerCase().indexOf("afk") > -1)
                    {
                        if (avt.pMC != null)
                        {
                            avt.pMC.updateName();
                        };
                    };
                    if (prop == "showCloak")
                    {
                        if (avt.pMC != null)
                        {
                            avt.pMC.setCloakVisibility(val);
                        };
                    };
                    if (prop == "showHelm")
                    {
                        if (avt.pMC != null)
                        {
                            avt.pMC.setHelmVisibility(val);
                        };
                    };
                    if (prop.toLowerCase().indexOf("cast") > -1)
                    {
                        if (avt.pMC != null)
                        {
                            if (((!(val == null)) && (val.t > -1)))
                            {
                                avt.pMC.stopWalking();
                                avt.pMC.queueAnim("Use");
                            }
                            else
                            {
                                avt.pMC.endAction();
                                if (avt == this.world.myAvatar)
                                {
                                    this.ui.mcCastBar.fClose();
                                };
                            };
                        };
                    };
                };
            };
        }

        public function doAnim(anim:Object, isProc:Boolean=false, dur:*=null):void
        {
            var anims:Array;
            var animIndex:uint;
            var animStr:String;
            var pMC:MovieClip;
            var cLeaf:Object;
            var tLeaf:Object;
            var tAvt:Avatar;
            var cAvt:Avatar;
            var aura:Object;
            var sCat:String;
            var buffer:* = undefined;
            var xBuffer:* = undefined;
            var yBuffer:* = undefined;
            var animString:String;
            var i:int;
            var cTyp:String = "";
            var cID:int = -1;
            var tTyp:String = "";
            var tID:int = -1;
            var tAvts:Array = [];
            var tInfA:Array = [];
            var strF:String = "";
            cAvt = null;
            tAvt = null;
            var cReg:Point = new Point(0, 0);
            var tReg:Point = new Point(0, 0);
            if (((!(anim.cInf == null)) && (!(anim.tInf == null))))
            {
                cTyp = String(anim.cInf.split(":")[0]);
                cID = int(anim.cInf.split(":")[1]);
                switch (cTyp)
                {
                    case "p":
                        cAvt = this.world.getAvatarByUserID(cID);
                        cLeaf = this.world.getUoLeafById(cID);
                        break;
                    case "m":
                        cAvt = this.world.getMonster(cID);
                        cLeaf = this.world.monTree[cID];
                        if (anim.msg != null)
                        {
                            if (anim.msg.indexOf("<mon>") > -1)
                            {
                                anim.msg = anim.msg.split("<mon>").join(cAvt.objData.strMonName);
                            };
                            this.addUpdate(anim.msg);
                        };
                        break;
                };
                tInfA = anim.tInf.split(",");
                i = 0;
                while (i < tInfA.length)
                {
                    tTyp = String(tInfA[i].split(":")[0]);
                    tID = int(tInfA[i].split(":")[1]);
                    switch (tTyp)
                    {
                        case "p":
                            tAvt = this.world.getAvatarByUserID(tID);
                            tLeaf = this.world.getUoLeafById(tID);
                            break;
                        case "m":
                            tAvt = this.world.getMonster(tID);
                            tLeaf = this.world.monTree[tID];
                            break;
                    };
                    tAvts.push(tAvt);
                    i = (i + 1);
                };
                if (tAvts[0] != null)
                {
                    tAvt = tAvts[0];
                };
                if (tAvt != null)
                {
                    tLeaf = tAvt.dataLeaf;
                };
                if (((((((!(cAvt == null)) && (!(cAvt.pMC == null))) && (!(tAvt == null))) && (!(tAvt.pMC == null))) && (!(cLeaf == null))) && (!(tLeaf == null))))
                {
                    aura = {};
                    for each (aura in cLeaf.auras)
                    {
                        try
                        {
                            sCat = this.world.auraCatOf(aura);
                            if ((((((sCat == "stun") || (sCat == "stone")) || (sCat == "paralyze")) || (sCat == "disable")) || (sCat == "disabled")))
                            {
                                return;
                            };
                        }
                        catch(e:Error)
                        {
                            trace(("[Combat] ERR doAnim: " + e.message));
                        };
                    };
                    animStr = anim.animStr;
                    switch (cTyp)
                    {
                        case "p":
                            if (cAvt.objData != null)
                            {
                                if (cAvt != this.world.myAvatar)
                                {
                                    cAvt.target = tAvt;
                                };
                                strF = String(cLeaf.strFrame);
                                if ((((!(strF == null)) && (strF == this.world.strFrame)) && (cLeaf.intState > 0)))
                                {
                                    if (cAvt != tAvt)
                                    {
                                        if ((tAvt.pMC.x - cAvt.pMC.x) >= 0)
                                        {
                                            cAvt.pMC.turn("right");
                                        }
                                        else
                                        {
                                            cAvt.pMC.turn("left");
                                        };
                                    };
                                    cAvt.pMC.queueSpFX({
                                        "strl":anim.strl,
                                        "fx":anim.fx,
                                        "avts":tAvts
                                    });
                                    if (!isNaN(dur))
                                    {
                                        cAvt.pMC.spellDur = dur;
                                    };
                                    if (animStr != null)
                                    {
                                        if (animStr.indexOf(",") > -1)
                                        {
                                            animStr = animStr.split(",")[Math.round((Math.random() * (animStr.split(",").length - 1)))];
                                        };
                                        if (((!(animStr == "Thrash")) || (!(cAvt.pMC.mcChar.currentLabel == "Thrash"))))
                                        {
                                            cAvt.pMC.queueAnim(animStr);
                                        };
                                        if (((isProc) && (cAvt.pMC.mcChar.weapon.mcWeapon.isProc)))
                                        {
                                            cAvt.pMC.mcChar.weapon.mcWeapon.gotoAndPlay("Proc");
                                        };
                                    };
                                };
                            };
                            return;
                        case "m":
                            if (cAvt.objData != null)
                            {
                                if (cAvt != this.world.myAvatar)
                                {
                                    cAvt.target = tAvt;
                                };
                                strF = String(cLeaf.strFrame);
                                cReg = cAvt.pMC.mcChar.localToGlobal(new Point(0, 0));
                                tReg = tAvt.pMC.mcChar.localToGlobal(new Point(0, 0));
                                cReg = this.world.CHARS.globalToLocal(cReg);
                                tReg = this.world.CHARS.globalToLocal(tReg);
                                if ((((!(strF == null)) && (strF == this.world.strFrame)) && (cLeaf.intState > 0)))
                                {
                                    if (cAvt != tAvt)
                                    {
                                        if ((tReg.x - cReg.x) >= 0)
                                        {
                                            cAvt.pMC.turn("right");
                                        }
                                        else
                                        {
                                            cAvt.pMC.turn("left");
                                        };
                                    };
                                    if (((((!(anim.fx == "p")) && (!(anim.fx == "w"))) && (!(anim.fx == ""))) && (((Math.abs((cReg.x - tReg.x)) * this.world.SCALE) > 160) || ((Math.abs((cReg.y - tReg.y)) * this.world.SCALE) > 15))))
                                    {
                                        buffer = int((110 + (Math.random() * 50)));
                                        xBuffer = (((tReg.x - cReg.x) >= 0) ? -(buffer) : buffer);
                                        xBuffer = int((xBuffer * this.world.SCALE));
                                        if ((((tReg.x + xBuffer) < 0) || ((tReg.x + xBuffer) > 960)))
                                        {
                                            xBuffer = (xBuffer * -1);
                                        };
                                        buffer = int(((Math.random() * 30) - 15));
                                        yBuffer = (((tReg.y - cReg.y) >= 0) ? -(buffer) : buffer);
                                        yBuffer = int((yBuffer * this.world.SCALE));
                                        cAvt.pMC.walkTo((tReg.x + xBuffer), (tReg.y + yBuffer), 32);
                                    };
                                    if (cAvt.pMC.spFX != null)
                                    {
                                        cAvt.pMC.spFX.avt = cAvt.target;
                                    };
                                    cReg = cAvt.pMC.mcChar.localToGlobal(new Point(0, 0));
                                    tReg = tAvt.pMC.mcChar.localToGlobal(new Point(0, 0));
                                    if (cAvt != tAvt)
                                    {
                                        if ((tReg.x - cReg.x) >= 0)
                                        {
                                            cAvt.pMC.turn("right");
                                        }
                                        else
                                        {
                                            cAvt.pMC.turn("left");
                                        };
                                    };
                                    if (this.litePreference.data.bDisMonAnim)
                                    {
                                        return;
                                    };
                                    if (animStr.length > 1)
                                    {
                                        if (animStr.indexOf(",") > -1)
                                        {
                                            if (this.world.objExtra["bChar"] == 1)
                                            {
                                                animString = cAvt.pMC.Animation;
                                                MovieClip(cAvt.pMC.getChildAt(1)).gotoAndPlay(animString);
                                            }
                                            else
                                            {
                                                anims = animStr.split(",");
                                                animIndex = uint(Math.round((Math.random() * (anims.length - 1))));
                                                MovieClip(cAvt.pMC.getChildAt(1)).gotoAndPlay(anims[animIndex]);
                                            };
                                        }
                                        else
                                        {
                                            if (this.world.objExtra["bChar"] == 1)
                                            {
                                                animString = cAvt.pMC.Animation;
                                                MovieClip(cAvt.pMC.getChildAt(1)).gotoAndPlay(animString);
                                            }
                                            else
                                            {
                                                MovieClip(cAvt.pMC.getChildAt(1)).gotoAndPlay(animStr);
                                            };
                                        };
                                    };
                                };
                            };
                            return;
                    };
                };
            };
        }

        public function key_StageLogin(_arg_1:KeyboardEvent):*
        {
            if (_arg_1.target == stage)
            {
                if ((_arg_1.keyCode == Keyboard.ENTER))
                {
                    stage.focus = this.mcLogin.ni;
                };
            };
        }

        public function hasBankItem():Boolean
        {
            var _local_1:*;
            for each (_local_1 in this.world.myAvatar.items)
            {
                if ((((!(_local_1.sMeta == null)) && (_local_1.sMeta.length > 0)) && (_local_1.sMeta.toLowerCase().indexOf("bank") > -1)))
                {
                    return (true);
                };
            };
            return (false);
        }

        public function key_StageGame(_arg_1:KeyboardEvent):*
        {
            var _local_2:Object;
            var _local_3:String;
            if (GameKeys.firing)
            {
                return;
            };
            if (((_arg_1.target) && (_arg_1.target.name == "btnSetKeybindActive")))
            {
                return;
            };
            if (!((_arg_1.target is TextField) || (_arg_1.currentTarget is TextField)))
            {
                if (((_arg_1.keyCode == Keyboard.ENTER) || (String.fromCharCode(_arg_1.charCode) == "/")))
                {
                    this.chatF.openMsgEntry();
                };
                if (this.isNumpadKey(_arg_1.keyCode))
                {
                    _arg_1.keyCode = (_arg_1.keyCode - 48);
                };
                if (this.isInputFocused())
                {
                    return;
                };
                if ((String.fromCharCode(_arg_1.charCode) == ">"))
                {
                    if (((!(this.chatF.pmSourceA[0] == null)) && (this.chatF.pmSourceA[0].length >= 1)))
                    {
                        this.chatF.openPMsg(this.chatF.pmSourceA[0]);
                        if (this.intChatMode)
                        {
                            this.ui.mcInterface.ncText.text = "> ";
                        }
                        else
                        {
                            this.ui.mcInterface.te.text = "> ";
                        };
                        return;
                    };
                };
                _local_2 = this.litePreference.data.keys;
                for each (_local_3 in BIND_ORDER)
                {
                    if (((_arg_1.keyCode == _local_2[_local_3]) && (!(this.runBind(_local_3)))))
                    {
                        return;
                    };
                };
            };
        }

        public function runBind(_arg_1:String):Boolean
        {
            var _local_2:Array;
            var _local_3:String;
            var _local_4:MovieClip;
            var _local_5:MovieClip;
            var _local_6:int;
            var _local_7:uint;
            switch (_arg_1)
            {
                case "Target Random Monster":
                    _local_2 = this.world.getMonstersByCell(this.world.strFrame);
                    _local_3 = this.world.strFrame;
                    if (_local_2.length > 0)
                    {
                        _local_7 = uint(Math.round((Math.random() * (_local_2.length - 1))));
                        while ((((((_local_2.length > 1) && (!(_local_2[_local_7]))) && (!(_local_2[_local_7].pMC))) && (_local_2[_local_7].dataLeaf.intState == 0)) && (this.world.myAvatar.target == _local_2[_local_7])))
                        {
                            if (this.world.strFrame != _local_3) break;
                            _local_7 = uint(Math.round((Math.random() * (_local_2.length - 1))));
                        };
                        if (this.world.strFrame == _local_3)
                        {
                            if (((((_local_2[_local_7]) && (_local_2[_local_7].pMC)) && (_local_2[_local_7].dataLeaf.strFrame == this.world.strFrame)) && (!(_local_2[_local_7].dataLeaf.intState == 0))))
                            {
                                this.world.setTarget(_local_2[_local_7]);
                            };
                        };
                    };
                    break;
                case "Travel Menu's Travel":
                    if (this.ui.getChildByName("mcTravelMenu"))
                    {
                        (this.ui.getChildByName("mcTravelMenu") as MovieClip).dispatchTravel();
                    };
                    break;
                case "Camera Tool":
                    if (((stage.getChildByName("worldCameraMC")) || (getChildByName("cameraToolMC"))))
                    {
                        return (false);
                    };
                    _local_4 = new cameraTool(this);
                    _local_4.name = "cameraToolMC";
                    _local_4.x = -7;
                    addChild(_local_4);
                    this.world.visible = false;
                    break;
                case "World Camera":
                    if (((stage.getChildByName("worldCameraMC")) || (getChildByName("cameraToolMC"))))
                    {
                        if (stage.getChildByName("worldCameraMC"))
                        {
                            MovieClip(stage.getChildByName("worldCameraMC")).dispatchExit();
                        };
                        return (false);
                    };
                    _local_5 = new worldCamera(this);
                    _local_5.name = "worldCameraMC";
                    stage.addChild(_local_5);
                    break;
                case "Inventory":
                    this.ui.mcInterface.mcMenu.toggleInventory();
                    break;
                case "Bank":
                    if (((this.world.myAvatar.isStaff()) || (this.hasBankItem())))
                    {
                        this.world.toggleBank();
                    };
                    break;
                case "Quest Log":
                    this.world.toggleQuestLog();
                    break;
                case "Friends List":
                    if (this.ui.mcOFrame.isOpen)
                    {
                        this.ui.mcOFrame.fClose();
                    }
                    else
                    {
                        this.world.showFriendsList();
                    };
                    break;
                case "Character Panel":
                    this.toggleCharpanel("overview");
                    break;
                case "Player HP Bar":
                    this.world.toggleHPBar();
                    break;
                case "Options":
                    if (this.ui.mcPopup.currentLabel == "Option")
                    {
                        this.ui.mcPopup.onClose();
                    }
                    else
                    {
                        this.ui.mcPopup.fOpen("Option");
                    };
                    break;
                case "Area List":
                    if (!this.ui.mcOFrame.isOpen)
                    {
                        this.world.sendWhoRequest();
                    }
                    else
                    {
                        this.ui.mcOFrame.fClose();
                    };
                    break;
                case "Jump":
                    if (this.world.myAvatar.pMC != null)
                    {
                        this.world.myAvatar.pMC.mcChar.gotoAndPlay("Jump");
                    };
                    break;
                case "Rest":
                    this.world.rest();
                    break;
                case "Hide Monsters":
                    this.world.toggleMonsters();
                    break;
                case "Hide Players":
                    optionHandler.cmd(MovieClip(this), "Hide Players");
                    break;
                case "Cancel Target":
                    if (this.cancelTargetTimer.running)
                    {
                        return (false);
                    };
                    if (((!(this.world.autoActionTimer == null)) && (this.world.autoActionTimer.running)))
                    {
                        this.world.cancelAutoAttack();
                        this.world.myAvatar.pMC.mcChar.gotoAndStop("Idle");
                    };
                    if (this.world.myAvatar.target != null)
                    {
                        this.world.setTarget(null);
                    };
                    if (!this.cancelTargetTimer.hasEventListener(TimerEvent.TIMER))
                    {
                        this.cancelTargetTimer.addEventListener(TimerEvent.TIMER, this.hasCanceledAlready, false, 0, true);
                    };
                    _local_6 = parseInt(this.world.getActionByRef(String(this.world.actionMap[0])).cd);
                    this.cancelTargetTimer.delay = ((_local_6 < 2000) ? 2000 : _local_6);
                    this.cancelTargetTimer.start();
                    break;
                case "Hide UI":
                case "Battle Analyzer":
                case "Decline All Drops":
                    optionHandler.cmd(MovieClip(this), _arg_1);
                    break;
                case "Stats Overview":
                    this.toggleStatspanel();
                    break;
                case "Battle Analyzer Toggle":
                    if (this.bAnalyzer)
                    {
                        this.bAnalyzer.toggle();
                    };
                    break;
                case "Custom Drops UI":
                    if (((this.ui.mcPortrait.iconDrops) && (this.ui.mcPortrait.iconDrops.visible)))
                    {
                        this.ui.mcPortrait.iconDrops.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
                    };
                    break;
                case "@ Debugger - Cell Menu":
                    if (this.cMenuUI)
                    {
                        this.cMenuUI.toggle();
                    };
                    break;
                case "@ Debugger - Packet Logger":
                    if (((this.pLoggerUI) && (this.litePreference.data.dOptions["debugPacket"])))
                    {
                        this.pLoggerUI.visible = (!(this.pLoggerUI.visible));
                        this.pLoggerUI.toggle();
                    };
                    break;
                case "Dash":
                    if (!this.world.uoTree[this.world.myAvatar.pnm].sta.$dsh)
                    {
                        this.world.uoTree[this.world.myAvatar.pnm].sta.$dsh = 100;
                    };
                    if (this.world.myAvatar.dataLeaf.intSP >= this.world.uoTree[this.world.myAvatar.pnm].sta.$dsh)
                    {
                        this.pDash = true;
                    };
                    break;
                case "Outfits":
                    if (!this.getInterface("outfitSets"))
                    {
                        this.toggleOutfits();
                    };
                    break;
                case "Friendships UI":
                    if (!this.getInterface("Friendships UI"))
                    {
                        this.showFriendshipUI();
                    };
                    break;
            };
            return (true);
        }

        private function hasCanceledAlready(_arg_1:TimerEvent):void
        {
            this.cancelTargetTimer.removeEventListener(TimerEvent.TIMER, this.hasCanceledAlready);
            stage.focus = null;
        }

        public function key_TextLogin(_arg_1:KeyboardEvent):*
        {
            if (_arg_1.target != stage)
            {
                if ((_arg_1.keyCode == Keyboard.ENTER))
                {
                    this.onLoginClick(null);
                };
            };
        }

        public function key_ChatEntry(_arg_1:KeyboardEvent):*
        {
            if (_arg_1.keyCode == Keyboard.ENTER)
            {
                this.chatF.submitMsg(((this.intChatMode) ? this.ui.mcInterface.ncText.text : this.ui.mcInterface.te.text), this.chatF.chn.cur.typ, this.chatF.pmNm);
            };
            if (_arg_1.keyCode == Keyboard.ESCAPE)
            {
                this.chatF.closeMsgEntry();
            };
        }

        public function talk(_arg_1:*):*
        {
            if (_arg_1.accept)
            {
                this.chatF.submitMsg(_arg_1.emote1, "emote", this.sfc.myUserName);
            }
            else
            {
                this.chatF.submitMsg(_arg_1.emote2, "emote", this.sfc.myUserName);
            };
        }

        public function isNumpadKey(_arg_1:uint):Boolean
        {
            return ((_arg_1 >= 96) && (_arg_1 <= 105));
        }

        public function key_actBar(_arg_1:KeyboardEvent):*
        {
            var _local_2:int;
            var _local_3:String;
            var _local_4:*;
            if (GameKeys.firing)
            {
                return;
            };
            if (((_arg_1.target) && (_arg_1.target.name == "btnSetKeybindActive")))
            {
                return;
            };
            if (!this.isInputFocused())
            {
                if (this.isNumpadKey(_arg_1.keyCode))
                {
                    _arg_1.keyCode = (_arg_1.keyCode - 48);
                };
                switch (_arg_1.keyCode)
                {
                    case this.litePreference.data.keys["Auto Attack"]:
                        _local_2 = 0;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (((!(_local_4.auto == null)) && (_local_4.auto == true)))
                            {
                                this.world.approachTarget();
                            }
                            else
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                    case this.litePreference.data.keys["Skill 1"]:
                        _local_2 = 1;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (_local_4.isOK)
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                    case this.litePreference.data.keys["Skill 2"]:
                        _local_2 = 2;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (_local_4.isOK)
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                    case this.litePreference.data.keys["Skill 3"]:
                        _local_2 = 3;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (_local_4.isOK)
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                    case this.litePreference.data.keys["Skill 4"]:
                        _local_2 = 4;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (_local_4.isOK)
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                    case this.litePreference.data.keys["Skill 5"]:
                        _local_2 = 5;
                        if (this.world.actionMap[_local_2] != null)
                        {
                            _local_4 = this.world.getActionByRef(String(this.world.actionMap[_local_2]));
                            if (_local_4.isOK)
                            {
                                this.world.testAction(_local_4);
                            };
                        };
                        return;
                };
            };
        }

        public function isInputFocused():Boolean
        {
            return ((!(stage.focus == null)) && ("text" in stage.focus));
        }

        public function getKeyboardDict():Dictionary
        {
            var _local_6:String;
            var _local_1:XML = describeType(Keyboard);
            var _local_2:XMLList = _local_1.constant.@name;
            var _local_3:Dictionary = new Dictionary();
            var _local_4:int = _local_2.length();
            var _local_5:int;
            while (_local_5 < _local_4)
            {
                _local_6 = _local_2[_local_5];
                if ((((_local_2[_local_5].indexOf("NUMBER_") > -1) || (_local_2[_local_5].indexOf("STRING_") > -1)) || (_local_2[_local_5].indexOf("KEYNAME_") > -1)))
                {
                    _local_6 = _local_2[_local_5].split("_")[1];
                };
                _local_3[Keyboard[_local_2[_local_5]]] = _local_6;
                _local_5++;
            };
            return (_local_3);
        }

        public function decHex(_arg_1:*):*
        {
            return (_arg_1.toString(16));
        }

        public function hexDec(_arg_1:*):*
        {
            return (parseInt(_arg_1, 16));
        }

        public function modColor(_arg_1:*, _arg_2:*, _arg_3:*):String
        {
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_4:* = "";
            var _local_8:* = 0;
            while (_local_8 < 3)
            {
                _local_5 = this.hexDec(_arg_1.substr((_local_8 * 2), 2));
                _local_6 = this.hexDec(_arg_2.substr((_local_8 * 2), 2));
                switch (_arg_3)
                {
                    case "-":
                    default:
                        _local_7 = (_local_5 - _local_6);
                        if (_local_7 < 0)
                        {
                            _local_7 = 0;
                        };
                        _local_7 = this.decHex(_local_7);
                        break;
                    case "+":
                        _local_7 = (_local_5 + _local_6);
                        if (_local_7 > 0xFF)
                        {
                            _local_7 = 0xFF;
                        };
                        _local_7 = this.decHex(_local_7);
                };
                _local_4 = (_local_4 + String(((_local_7.length < 2) ? ("0" + _local_7) : _local_7)));
                _local_8++;
            };
            return (_local_4);
        }

        internal function replaceString(_arg_1:String, _arg_2:String, _arg_3:String):String
        {
            var _local_4:Number = 0;
            var _local_5:Number = 0;
            var _local_6:* = "";
            while ((_local_4 = _arg_1.indexOf(_arg_2, _local_4)) != -1)
            {
                _local_6 = (_local_6 + (_arg_1.substring(_local_5, _local_4) + _arg_3));
                _local_5 = (_local_4 = (_local_4 + _arg_2.length));
            };
            return ((_local_6 == "") ? _arg_1 : _local_6);
        }

        public function stripWhite(_arg_1:String):String
        {
            _arg_1 = _arg_1.split("\r").join("");
            _arg_1 = _arg_1.split("\t").join("");
            return (_arg_1.split(" ").join(""));
        }

        public function stripWhiteStrict(_arg_1:String):String
        {
            _arg_1 = this.stripWhite(_arg_1);
            var _local_2:int;
            while (_local_2 < this.chatF.strictComparisonChars.length)
            {
                _arg_1 = _arg_1.split(this.chatF.strictComparisonChars.substr(_local_2, 1)).join("");
                _local_2++;
            };
            return (_arg_1);
        }

        public function stripWhiteStrictB(_arg_1:String):String
        {
            _arg_1 = this.stripWhite(_arg_1);
            var _local_2:int;
            while (_local_2 < this.chatF.strictComparisonCharsB.length)
            {
                _arg_1 = _arg_1.split(this.chatF.strictComparisonCharsB.substr(_local_2, 1)).join("");
                _local_2++;
            };
            return (_arg_1);
        }

        public function stripMarks(_arg_1:String):String
        {
            var _local_2:int;
            while (_local_2 < this.chatF.markChars.length)
            {
                _arg_1 = _arg_1.split(this.chatF.markChars.substr(_local_2, 1)).join("");
                _local_2++;
            };
            return (_arg_1);
        }

        public function stripDuplicateVowels(_arg_1:String):String
        {
            _arg_1 = _arg_1.replace(this.chatF.regExpA, "a");
            _arg_1 = _arg_1.replace(this.chatF.regExpE, "e");
            _arg_1 = _arg_1.replace(this.chatF.regExpI, "i");
            _arg_1 = _arg_1.replace(this.chatF.regExpO, "o");
            _arg_1 = _arg_1.replace(this.chatF.regExpU, "u");
            return (_arg_1.replace(this.chatF.regExpSPACE, " "));
        }

        public function maskStringBetween(_arg_1:String, _arg_2:Array):String
        {
            var _local_4:int;
            var _local_5:int;
            var _local_3:* = "";
            if (((_arg_2.length > 0) && ((_arg_2.length % 2) == 0)))
            {
                _local_4 = 0;
                _local_5 = 0;
                while (_local_5 < _arg_1.length)
                {
                    if (((_local_5 >= _arg_2[_local_4]) && (_local_5 <= _arg_2[(_local_4 + 1)])))
                    {
                        if (_arg_1.charAt(_local_5) == " ")
                        {
                            _local_3 = (_local_3 + " ");
                        }
                        else
                        {
                            _local_3 = (_local_3 + "*");
                        };
                        if (_local_5 == _arg_2[(_local_4 + 1)])
                        {
                            _local_4 = (_local_4 + 2);
                        };
                    }
                    else
                    {
                        _local_3 = (_local_3 + _arg_1.charAt(_local_5));
                    };
                    _local_5++;
                };
            }
            else
            {
                trace("[Game] ERR maskStringBetween: malformed indeces array");
            };
            return (_local_3);
        }

        public function arraySort(_arg_1:String, _arg_2:String):int
        {
            if (_arg_1 > _arg_2)
            {
                return (1);
            };
            if (_arg_1 < _arg_2)
            {
                return (-1);
            };
            return (0);
        }

        public function convertBubbleText(_arg_1:String):String
        {
            var _local_2:String;
            _local_2 = this.world.myAvatar.objData.strUsername;
            if (_arg_1.indexOf("@name"))
            {
                _arg_1 = _arg_1.split("@name").join(_local_2);
            };
            _local_2 = String(this.world.myAvatar.objData.intLevel);
            if (_arg_1.indexOf("@level"))
            {
                _arg_1 = _arg_1.split("@level").join(_local_2);
            };
            _local_2 = this.world.myAvatar.objData.strClassName;
            if (_arg_1.indexOf("@class"))
            {
                _arg_1 = _arg_1.split("@class").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "Mr." : "Mrs.");
            if (_arg_1.indexOf("@prefix"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "He" : "She");
            if (_arg_1.indexOf("@He"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "Him" : "Her");
            if (_arg_1.indexOf("@Him"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "His" : "Her");
            if (_arg_1.indexOf("@His"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "he" : "she");
            if (_arg_1.indexOf("@he"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "him" : "her");
            if (_arg_1.indexOf("@him"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            _local_2 = ((this.world.myAvatar.objData.strGender.toLowerCase() == "m") ? "his" : "her");
            if (_arg_1.indexOf("@his"))
            {
                _arg_1 = _arg_1.split("@prefix").join(_local_2);
            };
            return (_arg_1);
        }

        public function strToProperCase(_arg_1:String):String
        {
            return (_arg_1.slice(0, 1).toUpperCase() + _arg_1.slice(1, _arg_1.length).toLowerCase());
        }

        public function strSetCharAt(_arg_1:String, _arg_2:int, _arg_3:String):String
        {
            return ((_arg_1.substring(0, _arg_2) + _arg_3) + _arg_1.substring((_arg_2 + 1), _arg_1.length));
        }

        public function strNumWithCommas(_arg_1:Number):String
        {
            var _local_2:* = "";
            var _local_3:String = _arg_1.toString();
            var _local_4:int;
            var _local_5:int;
            _local_4 = (_local_3.length - 1);
            while (_local_4 > -1)
            {
                if (_local_5 == 3)
                {
                    _local_5 = 0;
                    _local_2 = ((_local_3.charAt(_local_4) + ",") + _local_2);
                }
                else
                {
                    _local_2 = (_local_3.charAt(_local_4) + _local_2);
                };
                _local_5++;
                _local_4--;
            };
            return (_local_2);
        }

        public function numToStr(_arg_1:Number, _arg_2:int=2):String
        {
            var _local_3:String = _arg_1.toString();
            if (_local_3.indexOf(".") == -1)
            {
                _local_3 = (_local_3 + ".");
            };
            var _local_4:Array = _local_3.split(".");
            while (_local_4[1].length < _arg_2)
            {
                _local_4[1] = (_local_4[1] + "0");
            };
            if (_local_4[1].length > _arg_2)
            {
                _local_4[1] = _local_4[1].substr(0, _arg_2);
            };
            if (_arg_2 > 0)
            {
                _local_3 = ((_local_4[0] + ".") + _local_4[1]);
            }
            else
            {
                _local_3 = _local_4[0];
            };
            return (_local_3);
        }

        public function copyObj(_arg_1:Object):Object
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeObject(_arg_1);
            _local_2.position = 0;
            return (_local_2.readObject());
        }

        public function copyConstructor(_arg_1:*):*
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeObject(_arg_1);
            _local_2.position = 0;
            return (_local_2.readObject() as Class);
        }

        public function distanceO(_arg_1:*, _arg_2:*):Number
        {
            return (Math.sqrt((Math.pow(int((_arg_2.x - _arg_1.x)), 2) + Math.pow(int((_arg_2.y - _arg_1.y)), 2))));
        }

        public function distanceP(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*):Number
        {
            return (Math.sqrt((Math.pow((_arg_3 - _arg_1), 2) + Math.pow((_arg_4 - _arg_2), 2))));
        }

        public function distanceXY(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*):Object
        {
            return ({
                "dx":(_arg_3 - _arg_1),
                "dy":(_arg_4 - _arg_2)
            });
        }

        public function isHouseItem(_arg_1:Object):Boolean
        {
            return (((_arg_1.sType == "House") || (_arg_1.sType == "Floor Item")) || (_arg_1.sType == "Wall Item"));
        }

        internal function validateArmor(_arg_1:*):*
        {
            var _local_10:uint;
            var _local_11:uint;
            var _local_2:Array = [];
            var _local_3:Object = {};
            var _local_4:int;
            var _local_5:int = 10;
            var _local_6:Boolean = true;
            var _local_7:Boolean;
            var _local_8:Boolean;
            var _local_9:int = _arg_1.ItemID;
            switch (_local_9)
            {
                default:
                    break;
                case 319:
                case 2083:
                    _local_7 = true;
                    _local_2 = [16, 15654, 407, 20, 15651, 409];
                    break;
                case 409:
                    _local_8 = true;
                    _local_2 = [20, 15651];
                    break;
                case 408:
                    _local_8 = true;
                    _local_2 = [17, 15653];
                    break;
                case 410:
                    _local_8 = true;
                    _local_2 = [18, 15652];
                    break;
                case 407:
                    _local_8 = true;
                    _local_2 = [16, 15654];
            };
            if (_local_7)
            {
                _local_10 = 0;
                while (_local_10 < _local_2.length)
                {
                    if (this.world.myAvatar.getCPByID(_local_2[_local_10]) < 302500)
                    {
                        _local_6 = false;
                    }
                    else
                    {
                        _local_6 = true;
                        if (_local_10 < 2)
                        {
                            _local_10 = 2;
                        };
                        if (((_local_10 < 5) && (_local_10 > 2))) break;
                    };
                    _local_10++;
                };
                return (_local_6);
            };
            if (_local_8)
            {
                _local_11 = 0;
                while (_local_11 < _local_2.length)
                {
                    if (this.world.myAvatar.getCPByID(_local_2[_local_11]) >= _arg_1.iReqCP)
                    {
                        return (true);
                    };
                    _local_11++;
                };
                return (false);
            };
            return (!((Number(_arg_1.iClass) > 0) && (this.world.myAvatar.getCPByID(_arg_1.iClass) < _arg_1.iReqCP)));
        }

        public function getItemInfoString(_arg_1:Object):String
        {
            var _local_3:int;
            var _local_4:*;
            var _local_5:int;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            var _local_11:*;
            var _local_12:*;
            var _local_13:*;
            var _local_14:*;
            var _local_15:*;
            var _local_2:* = (("<font size='14'><b>" + _arg_1.sName) + "</b></font><br>");
            if (((!(this.validateArmor(_arg_1))) && (_arg_1.iClass > 0)))
            {
                _local_2 = (_local_2 + "<font size='11' color='#CC0000'>");
                _local_3 = this.getRankFromPoints(_arg_1.iReqCP);
                _local_4 = (_arg_1.iReqCP - this.arrRanks[(_local_3 - 1)]);
                if (_local_4 > 0)
                {
                    _local_2 = (_local_2 + (((((("Requires " + _local_4) + " Class Points on ") + _arg_1.sClass) + ", Rank ") + _local_3) + "."));
                }
                else
                {
                    _local_2 = (_local_2 + (((("Requires " + _arg_1.sClass) + ", Rank ") + _local_3) + "."));
                };
                _local_2 = (_local_2 + "</font><br>");
            };
            if (((_arg_1.FactionID > 1) && (this.world.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep)))
            {
                _local_2 = (_local_2 + "<font size='11' color='#CC0000'>");
                _local_5 = this.getRankFromPoints(_arg_1.iReqRep);
                _local_6 = (_arg_1.iReqRep - this.arrRanks[(_local_5 - 1)]);
                if (_local_6 > 0)
                {
                    _local_2 = (_local_2 + (((((("Requires " + _local_6) + " Reputation on ") + _arg_1.sFaction) + ", Rank ") + _local_5) + "."));
                }
                else
                {
                    _local_2 = (_local_2 + (((("Requires " + _arg_1.sFaction) + ", Rank ") + _local_5) + "."));
                };
                _local_2 = (_local_2 + "</font><br>");
            };
            if (((_arg_1.iQSindex >= 0) && (this.world.getQuestValue(_arg_1.iQSindex) < int(_arg_1.iQSvalue))))
            {
                _local_2 = (_local_2 + (("<font size='11' color='#CC0000'>Requires completion of quest \"" + _arg_1.sQuest) + '".</font><br>'));
            };
            _local_2 = (_local_2 + ("<font color='#009900'><b>" + this.getDisplaysType(_arg_1)));
            if ((((!(_arg_1.sES == "None")) && (!(_arg_1.sES == "co"))) && (!(_arg_1.sES == "mi"))))
            {
                if (_arg_1.EnhID > 0)
                {
                    _local_2 = (_local_2 + (", Lvl " + _arg_1.EnhLvl));
                    if (_arg_1.sES == "Weapon")
                    {
                        _local_7 = this.getBaseHPByLevel(_arg_1.EnhLvl);
                        _local_8 = 20;
                        _local_9 = 1;
                        _local_10 = (_arg_1.iRng / 100);
                        _local_11 = 2;
                        _local_12 = Math.round(((_local_7 / _local_8) * _local_9));
                        _local_13 = Math.round((_local_12 * _local_11));
                        _local_14 = Math.floor((_local_13 - (_local_13 * _local_10)));
                        _local_15 = Math.ceil((_local_13 + (_local_13 * _local_10)));
                        _local_2 = (_local_2 + ((((("<br>" + _local_14) + " - ") + _local_15) + " ") + _arg_1.sElmt));
                    };
                }
                else
                {
                    _local_2 = (_local_2 + " Design");
                };
            };
            _arg_1.sDesc = _arg_1.sDesc.replace(this.regExLineSpace, "\n");
            return (_local_2 + (((("</b></font>" + ((this.litePreference.data.bDebugger) ? (("Item ID: " + _arg_1.ItemID) + "<br>") : "")) + "<br>") + _arg_1.sDesc) + "<br>"));
        }

        public function getItemInfoStringB(_arg_1:Object):String
        {
            var _local_4:int;
            var _local_5:*;
            var _local_6:int;
            var _local_7:*;
            var _local_2:int = ((_arg_1.iRty == 0) ? 25 : _arg_1.iRty);
            var _local_3:* = (("<font size='12'><b>" + _arg_1.sName) + "</b></font><br>");
            if (((!(this.validateArmor(_arg_1))) && (_arg_1.iClass > 0)))
            {
                _local_3 = (_local_3 + "<font size='10' color='#CC0000'>");
                _local_4 = this.getRankFromPoints(_arg_1.iReqCP);
                _local_5 = (_arg_1.iReqCP - this.arrRanks[(_local_4 - 1)]);
                if (_local_5 > 0)
                {
                    _local_3 = (_local_3 + (((((("Requires " + _local_5) + " Class Points on ") + _arg_1.sClass) + ", Rank ") + _local_4) + "."));
                }
                else
                {
                    _local_3 = (_local_3 + (((("Requires " + _arg_1.sClass) + ", Rank ") + _local_4) + "."));
                };
                _local_3 = (_local_3 + "</font><br>");
            };
            if (((_arg_1.FactionID > 1) && (this.world.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep)))
            {
                _local_3 = (_local_3 + "<font size='10' color='#CC0000'>");
                _local_6 = this.getRankFromPoints(_arg_1.iReqRep);
                _local_7 = (_arg_1.iReqRep - this.arrRanks[(_local_6 - 1)]);
                if (_local_7 > 0)
                {
                    _local_3 = (_local_3 + (((((("Requires " + _local_7) + " Reputation on ") + _arg_1.sFaction) + ", Rank ") + _local_6) + "."));
                }
                else
                {
                    _local_3 = (_local_3 + (((("Requires " + _arg_1.sFaction) + ", Rank ") + _local_6) + "."));
                };
                _local_3 = (_local_3 + "</font><br>");
            };
            if (((_arg_1.iQSindex >= 0) && (this.world.getQuestValue(_arg_1.iQSindex) < int(_arg_1.iQSvalue))))
            {
                _local_3 = (_local_3 + (("<font size='11' color='#CC0000'>Requires completion of quest \"" + _arg_1.sQuest) + '".</font><br>'));
            };
            if ((((!(_arg_1.sMeta == null)) && (this.getDisplaysType(_arg_1) == "Pet")) && (_arg_1.sMeta.indexOf("Necromancer") > -1)))
            {
                _local_3 = (_local_3 + ("<font color='#00CCFF'><b>Battle " + this.getDisplaysType(_arg_1)));
            }
            else
            {
                _local_3 = (_local_3 + ("<font color='#00CCFF'><b>" + this.getDisplaysType(_arg_1)));
            };
            if (_arg_1.sType.toLowerCase() == "enhancement")
            {
                _local_3 = (_local_3 + (", Level " + _arg_1.iLvl));
            };
            if (((((!(_arg_1.sES == "None")) && (!(_arg_1.sES == "co"))) && (!(_arg_1.sES == "pe"))) && (!(_arg_1.sES == "mi"))))
            {
                if (_arg_1.EnhID > 0)
                {
                    _local_3 = (_local_3 + (", Level " + _arg_1.EnhLvl));
                    if (_arg_1.sES == "ar")
                    {
                        _local_3 = (_local_3 + ("<br>Rank " + this.getRankFromPoints(_arg_1.iQty)));
                    };
                }
                else
                {
                    if (_arg_1.sType.toLowerCase() != "enhancement")
                    {
                        _local_3 = (_local_3 + " Design");
                    };
                };
            };
            if (_arg_1.iStk > 1)
            {
                _local_3 = (_local_3 + (((" - " + _arg_1.iQty) + "/") + _arg_1.iStk));
            };
            if ((((((((((_arg_1.sES == "Weapon") || (_arg_1.sES == "co")) || (_arg_1.sES == "he")) || (_arg_1.sES == "ba")) || (_arg_1.sES == "pe")) || (_arg_1.sES == "am")) || (_arg_1.sES == "mi")) || (_arg_1.sES == "hi")) || (_arg_1.sES == "ho")))
            {
                if (_arg_1.sType.toLowerCase() != "enhancement")
                {
                    _local_3 = (_local_3 + (("<br>" + this.getRarityString(_local_2)) + " Rarity"));
                };
            };
            if (_arg_1.sType.toLowerCase() != "enhancement")
            {
                _arg_1.sDesc = _arg_1.sDesc.replace(this.regExLineSpace, "\n");
                _local_3 = (_local_3 + ((("</b></font><br><font size='10' color='#FFFFFF'>" + ((this.litePreference.data.bDebugger) ? (("Item ID: " + _arg_1.ItemID) + "<br>") : "")) + _arg_1.sDesc) + "<br></font>"));
            }
            else
            {
                _local_3 = (_local_3 + "</b></font><br><font size='10' color='#FFFFFF'>");
                _local_3 = (_local_3 + "Enhancements are special items which can apply stats to your weapons and armor. Select a weapon or armor item from the list on the right, and click the <font color='#00CCFF'>\"Enhancements\"</font> button that appears below its preview.");
            };
            return (_local_3);
        }

        public function getIconByType(_arg_1:String):String
        {
            var _local_2:* = "";
            switch (_arg_1.toLowerCase())
            {
                case "axe":
                case "bow":
                case "dagger":
                case "gun":
                case "mace":
                case "polearm":
                case "staff":
                case "sword":
                case "wand":
                case "armor":
                    _local_2 = ("iw" + _arg_1.toLowerCase());
                    break;
                case "cape":
                case "helm":
                case "pet":
                case "class":
                    _local_2 = ("ii" + _arg_1.toLowerCase());
                    break;
                default:
                    _local_2 = "iibag";
            };
            return (_local_2);
        }

        public function getIconBySlot(_arg_1:String):String
        {
            var _local_2:* = "";
            switch (_arg_1.toLowerCase())
            {
                case "weapon":
                    _local_2 = "iwsword";
                    break;
                case "back":
                case "ba":
                    _local_2 = "iicape";
                    break;
                case "head":
                case "he":
                    _local_2 = "iihelm";
                    break;
                case "armor":
                case "ar":
                    _local_2 = "iiclass";
                    break;
                case "class":
                    _local_2 = "iiclass";
                    break;
                case "pet":
                case "pe":
                    _local_2 = "iipet";
                    break;
                default:
                    _local_2 = "iibag";
            };
            return (_local_2);
        }

        public function getDisplaysType(_arg_1:Object):*
        {
            var _local_2:String = ((_arg_1.sType != null) ? _arg_1.sType : "Unknown");
            var _local_3:String = _local_2.toLowerCase();
            if (((_local_3 == "clientuse") || (_local_3 == "serveruse")))
            {
                _local_2 = "Item";
            };
            if (_local_3 == "misc")
            {
                _local_2 = "Ground";
            };
            return (_local_2);
        }

        public function stringToDate(_arg_1:String):Date
        {
            var _local_2:* = Number(_arg_1.substr(0, 4));
            var _local_3:* = (Number(_arg_1.substr(5, 2)) - 1);
            var _local_4:* = Number(_arg_1.substr(8, 2));
            var _local_5:* = Number(_arg_1.substr(11, 2));
            var _local_6:* = Number(_arg_1.substr(14, 2));
            var _local_7:* = Number(_arg_1.substr(17));
            return (new Date(_local_2, _local_3, _local_4, _local_5, _local_6, _local_7));
        }

        internal function traceObject(_arg_1:*, _arg_2:*=1):*
        {
            var _local_4:*;
            var _local_5:*;
            var _local_3:* = "";
            while (_local_3.length < _arg_2)
            {
                _local_3 = (_local_3 + " ");
            };
            _arg_2++;
            if (((typeof(_arg_1) == "object") && (!(_arg_1.length == null))))
            {
                _local_4 = 0;
                while (_local_4 < _arg_1.length)
                {
                    trace((((_local_3 + _local_4) + ": ") + _arg_1[_local_4]));
                    _local_4++;
                };
            }
            else
            {
                for (_local_5 in _arg_1)
                {
                    trace((((_local_3 + _local_5) + ": ") + _arg_1[_local_5]));
                    if (typeof(_arg_1[_local_5]) == "object")
                    {
                        this.traceObject(_arg_1[_local_5], _arg_2);
                    };
                };
            };
        }

        public function max(_arg_1:int, _arg_2:int):int
        {
            if (_arg_1 > _arg_2)
            {
                return (_arg_1);
            };
            return (_arg_2);
        }

        public function clamp(_arg_1:Number, _arg_2:Number, _arg_3:Number):Number
        {
            if (_arg_1 < _arg_2)
            {
                return (_arg_2);
            };
            if (_arg_1 > _arg_3)
            {
                return (_arg_3);
            };
            return (_arg_1);
        }

        public function isValidEmail(_arg_1:String):Boolean
        {
            return (Boolean(_arg_1.match(this.EMAIL_REGEX)));
        }

        public function closeToolTip():void
        {
            var _local_1:*;
            try
            {
                _local_1 = MovieClip(stage.getChildAt(0)).ui.ToolTip;
                _local_1.close();
            }
            catch(e:Error)
            {
            };
        }

        public function updateIcons(_arg_1:Array, _arg_2:Array, _arg_3:Object=null):*
        {
            var _local_6:MovieClip;
            var _local_7:Class;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            var _local_11:*;
            var _local_12:*;
            var _local_13:*;
            var _local_4:int;
            var _local_5:int;
            _local_4 = 0;
            while (_local_4 < _arg_1.length)
            {
                _local_6 = _arg_1[_local_4];
                _local_6.cnt.removeChildAt(0);
                _local_6.item = _arg_3;
                if (_local_6.item == null)
                {
                    _local_6.tQty.visible = false;
                };
                while (_local_5 < _arg_2.length)
                {
                    _local_7 = (this.world.getClass(_arg_2[_local_5]) as Class);
                    _local_8 = new (_local_7)();
                    _local_9 = _local_6.cnt.addChild(_local_8);
                    _local_10 = int(((42 - 8) + (4 * _local_5)));
                    _local_11 = int(((39 - 8) + (4 * _local_5)));
                    _local_12 = _local_9.width;
                    _local_13 = _local_9.height;
                    if (_local_12 > _local_13)
                    {
                        _local_9.scaleX = (_local_9.scaleY = (_local_10 / _local_12));
                    }
                    else
                    {
                        _local_9.scaleX = (_local_9.scaleY = (_local_11 / _local_13));
                    };
                    _local_9.x = ((_local_6.bg.width / 2) - (_local_9.width / 2));
                    _local_9.y = ((_local_6.bg.height / 2) - (_local_9.height / 2));
                    _local_5++;
                };
                _local_4++;
            };
        }

        public function updateItemSkill():void
        {
            var _local_1:int;
            while (_local_1 < this.world.actions.active.length)
            {
                if (((this.world.actions.active[_local_1]) && (this.world.actions.active[_local_1].ref == "i1")))
                {
                    this.updateActionObjIcon(this.world.actions.active[_local_1]);
                    return;
                };
                _local_1++;
            };
        }

        public function updateActionObjIcon(_arg_1:Object):void
        {
            var _local_3:MovieClip;
            var _local_4:Object;
            var _local_6:int;
            var _local_7:int;
            var _local_2:Array = this.world.getActIcons(_arg_1);
            var _local_5:* = 0;
            while (_local_5 < _local_2.length)
            {
                _local_3 = _local_2[_local_5];
                _local_4 = _local_3.item;
                if (_local_4 != null)
                {
                    _local_6 = 0;
                    while (_local_7 < this.world.myAvatar.items.length)
                    {
                        if (this.world.myAvatar.items[_local_7].ItemID == _local_4.ItemID)
                        {
                            _local_6 = int(this.world.myAvatar.items[_local_7].iQty);
                        };
                        _local_7++;
                    };
                    if (_local_6 > 0)
                    {
                        _local_3.tQty.visible = true;
                        _local_3.tQty.text = _local_6;
                    }
                    else
                    {
                        this.world.unequipUseableItem(_local_4);
                    };
                };
                _local_5++;
            };
        }

        public function drawChainsSmooth(_arg_1:Array, _arg_2:int, _arg_3:MovieClip):void
        {
            var _local_4:Point;
            var _local_5:Point;
            var _local_6:int;
            var _local_7:Array;
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:Point;
            var _local_12:Array;
            var _local_13:MovieClip;
            var _local_14:int;
            var _local_15:int;
            _local_6 = 1;
            while (_local_6 < _arg_1.length)
            {
                _local_4 = new Point(0, 0);
                _local_5 = new Point(0, 0);
                _local_4 = _arg_1[(_local_6 - 1)].localToGlobal(_local_4);
                _local_5 = _arg_1[_local_6].localToGlobal(_local_5);
                _local_7 = [];
                _local_8 = 0;
                _local_9 = 0;
                _local_10 = int(Math.ceil((Point.distance(_local_4, _local_5) / _arg_2)));
                if ((_local_10 % 2) == 1)
                {
                    _local_10 = (_local_10 + 1);
                };
                _local_11 = new Point();
                _local_12 = [_arg_3.fx0, _arg_3.fx1, _arg_3.fx2];
                _local_14 = -1;
                _local_8 = 0;
                while (_local_8 < _local_12.length)
                {
                    _local_7 = [];
                    _local_14 = int(((Math.random() > 0.5) ? 1 : -1));
                    _local_15 = 0;
                    _local_9 = 1;
                    while (_local_9 < _local_10)
                    {
                        _local_11 = Point.interpolate(_local_4, _local_5, (1 - (_local_9 / _local_10)));
                        if ((++_local_15 % 2) == 1)
                        {
                            _local_11.x = (_local_11.x + (_local_14 * Math.round((Math.random() * 30))));
                            _local_11.y = (_local_11.y + (_local_14 * Math.round((Math.random() * 30))));
                            _local_14 = -(_local_14);
                        };
                        _local_7.push(_local_11);
                        _local_9++;
                    };
                    _local_7.push(_local_5);
                    _local_13 = _local_12[_local_8];
                    _local_13.graphics.lineStyle(2, 0xFFFFFF, 1);
                    _local_13.graphics.moveTo(_local_4.x, _local_4.y);
                    _local_9 = 0;
                    while (_local_9 < _local_7.length)
                    {
                        _local_13.graphics.curveTo(_local_7[_local_9].x, _local_7[_local_9].y, _local_7[(_local_9 + 1)].x, _local_7[(_local_9 + 1)].y);
                        _local_9 = (_local_9 + 2);
                    };
                    _local_8++;
                };
                _local_6++;
            };
        }

        public function drawChainsLinear(_arg_1:Array, _arg_2:int, _arg_3:MovieClip):void
        {
            var _local_4:Point;
            var _local_5:Point;
            var _local_6:MovieClip;
            var _local_7:MovieClip;
            var _local_8:int;
            var _local_9:Array;
            var _local_10:int;
            var _local_11:int;
            var _local_12:int;
            var _local_13:Point;
            var _local_14:Array;
            var _local_15:MovieClip;
            _local_8 = 1;
            while (_local_8 < _arg_1.length)
            {
                _local_6 = _arg_1[(_local_8 - 1)];
                _local_7 = _arg_1[_local_8];
                _local_4 = new Point(0, (-(_local_6.height) * 0.5));
                _local_5 = new Point(0, (-(_local_7.height) * 0.5));
                _local_4 = _local_6.localToGlobal(_local_4);
                _local_5 = _local_7.localToGlobal(_local_5);
                _local_9 = [];
                _local_10 = 0;
                _local_11 = 0;
                _local_12 = int(Math.ceil((Point.distance(_local_4, _local_5) / _arg_2)));
                _local_13 = new Point();
                _local_14 = [_arg_3.fx0, _arg_3.fx1, _arg_3.fx2];
                _local_10 = 0;
                while (_local_10 < _local_14.length)
                {
                    _local_9 = [];
                    _local_11 = 1;
                    while (_local_11 < _local_12)
                    {
                        _local_13 = Point.interpolate(_local_4, _local_5, (1 - (_local_11 / (_local_12 + 1))));
                        _local_13.x = (_local_13.x + Math.round(((Math.random() * 25) - 13)));
                        _local_13.y = (_local_13.y + Math.round(((Math.random() * 25) - 13)));
                        _local_9.push(_local_13);
                        _local_11++;
                    };
                    _local_15 = _local_14[_local_10];
                    _local_15.graphics.clear();
                    _local_15.graphics.lineStyle(5, 0xFFFFFF, 1);
                    _local_15.graphics.moveTo(_local_4.x, _local_4.y);
                    _local_11 = 0;
                    while (_local_11 < _local_9.length)
                    {
                        _local_15.graphics.lineTo(_local_9[_local_11].x, _local_9[_local_11].y);
                        _local_11++;
                    };
                    _local_15.graphics.lineTo(_local_5.x, _local_5.y);
                    _local_10++;
                };
                _local_8++;
            };
        }

        public function drawFunnel(_arg_1:Array, _arg_2:MovieClip):void
        {
            var _local_3:MovieClip;
            _arg_2.numLines = 3;
            _arg_2.lineThickness = 3;
            _arg_2.lineColors = [0x9900AA, 0, 0x220066];
            _arg_2.glowColors = [0];
            _arg_2.glowStrength = 4;
            _arg_2.glowSize = 4;
            _arg_2.dur = 500;
            _arg_2.del = 100;
            _arg_2.p1StartingValue = 0.12;
            _arg_2.p2StartingValue = 0.24;
            _arg_2.p3StartingValue = 0.36;
            _arg_2.p1EndingValue = 0.66;
            _arg_2.p2EndingValue = 0.825;
            _arg_2.p3EndingValue = 0.99;
            _arg_2.p1ScaleFactor = 0.5;
            _arg_2.p3ScaleFactor = 0.5;
            _arg_2.easingExponent = 1.5;
            _arg_2.targetMCs = _arg_1;
            _arg_2.filterArr = [];
            _arg_2.fxArr = [];
            _arg_2.ts = new Date().getTime();
            var _local_4:int;
            var _local_5:int;
            _local_4 = 0;
            while (_local_4 < _arg_2.glowColors.length)
            {
                _arg_2.filterArr.push([new GlowFilter(_arg_2.glowColors[_local_4], 1, _arg_2.glowSize, _arg_2.glowSize, _arg_2.glowStrength, 1, false, false)]);
                _local_4++;
            };
            _local_4 = 0;
            _local_5 = 0;
            var _local_6:int;
            while (_local_6 < _arg_2.numLines)
            {
                _local_3 = (_arg_2.addChild(new MovieClip()) as MovieClip);
                _local_3.filters = _arg_2.filterArr[_local_4];
                if (++_local_4 >= _arg_2.glowColors.length)
                {
                    _local_4 = 0;
                };
                _local_3.lineColor = _arg_2.lineColors[_local_5];
                if (++_local_5 >= _arg_2.lineColors.length)
                {
                    _local_5 = 0;
                };
                _arg_2.fxArr.push(_local_3);
                _local_6++;
            };
            _arg_2.addEventListener(Event.ENTER_FRAME, this.funnelEF, false, 0, true);
        }

        internal function funnelEF(_arg_1:Event):void
        {
            var _local_3:MovieClip;
            var _local_8:Number;
            var _local_9:Number;
            var _local_17:Point;
            var _local_18:Point;
            var _local_19:Point;
            var _local_20:Point;
            var _local_21:Point;
            var _local_22:Point;
            var _local_26:Number;
            var _local_29:Number;
            var _local_30:Number;
            var _local_2:MovieClip = MovieClip(_arg_1.currentTarget);
            var _local_4:Number = new Date().getTime();
            var _local_5:Point = new Point();
            var _local_6:Point = new Point();
            var _local_7:Point = new Point();
            var _local_10:int = 1;
            var _local_11:MovieClip = _local_2.targetMCs[0];
            var _local_12:MovieClip = _local_2.targetMCs[1];
            var _local_13:Point = _local_11.localToGlobal(new Point(0, (-(_local_11.height) / 2)));
            var _local_14:Point = _local_12.localToGlobal(new Point(0, (-(_local_12.height) / 2)));
            var _local_15:* = _local_12.width;
            var _local_16:* = _local_12.height;
            var _local_23:int = -1;
            var _local_24:int;
            var _local_25:int;
            var _local_27:Number = Math.atan2((_local_13.y - _local_14.y), (_local_13.x - _local_14.x));
            _local_27 = (_local_27 - (Math.PI / 2));
            var _local_28:int;
            while (_local_28 < _local_2.fxArr.length)
            {
                _local_3 = _local_2.fxArr[_local_28];
                _local_9 = _local_2.ts;
                _local_8 = (_local_4 - (_local_28 * _local_2.del));
                if (_local_8 > (_local_9 + _local_2.dur))
                {
                    if (_local_3.visible)
                    {
                        _local_3.visible = false;
                        _local_3.graphics.clear();
                    };
                    if (_local_28 == (_local_2.fxArr.length - 1))
                    {
                        _local_2.removeEventListener(Event.ENTER_FRAME, this.funnelEF);
                        if (_local_2.parent != null)
                        {
                            _local_2.parent.removeChild(_local_2);
                        };
                    };
                }
                else
                {
                    if (_local_8 >= _local_2.ts)
                    {
                        _local_29 = ((_local_8 - _local_9) / _local_2.dur);
                        _local_29 = Math.pow((1 - _local_29), _local_2.easingExponent);
                        _local_10 = (((_local_28 % 2) == 0) ? 1 : -1);
                        _local_17 = new Point((Point.interpolate(_local_13, _local_14, _local_2.p1StartingValue).x + Point.polar((_local_10 * (_local_12.height / _local_2.p1ScaleFactor)), _local_27).x), (Point.interpolate(_local_13, _local_14, _local_2.p1StartingValue).y + Point.polar((_local_10 * (_local_12.height / _local_2.p1ScaleFactor)), _local_27).y));
                        _local_18 = new Point(Point.interpolate(_local_13, _local_14, _local_2.p1EndingValue).x, Point.interpolate(_local_13, _local_14, _local_2.p1EndingValue).y);
                        _local_19 = new Point(Point.interpolate(_local_13, _local_14, _local_2.p2StartingValue).x, _local_14.y);
                        _local_20 = new Point(Point.interpolate(_local_13, _local_14, _local_2.p2EndingValue).x, Point.interpolate(_local_13, _local_14, _local_2.p2EndingValue).y);
                        _local_21 = new Point((Point.interpolate(_local_13, _local_14, _local_2.p3StartingValue).x + Point.polar((-(_local_10) * (_local_12.height / _local_2.p3ScaleFactor)), _local_27).x), (Point.interpolate(_local_13, _local_14, _local_2.p3StartingValue).y + Point.polar((-(_local_10) * (_local_12.height / _local_2.p3ScaleFactor)), _local_27).y));
                        _local_22 = new Point(Point.interpolate(_local_13, _local_14, _local_2.p3EndingValue).x, Point.interpolate(_local_13, _local_14, _local_2.p3EndingValue).y);
                        _local_5 = Point.interpolate(_local_17, _local_18, _local_29);
                        _local_6 = Point.interpolate(_local_19, _local_20, _local_29);
                        _local_7 = Point.interpolate(_local_21, _local_22, _local_29);
                        _local_26 = _local_3.lineColor;
                        _local_3.graphics.clear();
                        _local_3.graphics.lineStyle(_local_2.lineThickness, _local_26, 1);
                        _local_3.graphics.moveTo(_local_14.x, _local_14.y);
                        _local_3.graphics.curveTo(_local_5.x, _local_5.y, _local_6.x, _local_6.y);
                        _local_3.graphics.curveTo(_local_7.x, _local_7.y, _local_13.x, _local_13.y);
                        _local_30 = Math.cos(((((_local_8 - _local_9) / _local_2.dur) * Math.PI) * 2));
                        _local_30 = ((_local_30 / 2) + 0.5);
                        _local_30 = (1 - _local_30);
                        _local_3.alpha = _local_30;
                    };
                };
                _local_28++;
            };
        }

        public function updateCoreValues(_arg_1:Object):void
        {
            if (_arg_1.intLevelCap != null)
            {
                this.intLevelCap = _arg_1.intLevelCap;
            };
            if (_arg_1.PCstBase != null)
            {
                this.PCstBase = _arg_1.PCstBase;
            };
            if (_arg_1.PCstRatio != null)
            {
                this.PCstRatio = _arg_1.PCstRatio;
            };
            if (_arg_1.PCstGoal != null)
            {
                this.PCstGoal = _arg_1.PCstGoal;
            };
            if (_arg_1.GstBase != null)
            {
                this.GstBase = _arg_1.GstBase;
            };
            if (_arg_1.GstRatio != null)
            {
                this.GstRatio = _arg_1.GstRatio;
            };
            if (_arg_1.GstGoal != null)
            {
                this.GstGoal = _arg_1.GstGoal;
            };
            if (_arg_1.PChpBase1 != null)
            {
                this.PChpBase1 = _arg_1.PChpBase1;
            };
            if (_arg_1.PChpBase100 != null)
            {
                this.PChpBase100 = _arg_1.PChpBase100;
            };
            if (_arg_1.PChpGoal1 != null)
            {
                this.PChpGoal1 = _arg_1.PChpGoal1;
            };
            if (_arg_1.PChpGoal100 != null)
            {
                this.PChpGoal100 = _arg_1.PChpGoal100;
            };
            if (_arg_1.PChpDelta != null)
            {
                this.PChpDelta = _arg_1.PChpDelta;
            };
            if (_arg_1.intHPperEND != null)
            {
                this.intHPperEND = _arg_1.intHPperEND;
            };
            if (_arg_1.intAPtoDPS != null)
            {
                this.intAPtoDPS = _arg_1.intAPtoDPS;
            };
            if (_arg_1.intSPtoDPS != null)
            {
                this.intSPtoDPS = _arg_1.intSPtoDPS;
            };
            if (_arg_1.bigNumberBase != null)
            {
                this.bigNumberBase = _arg_1.bigNumberBase;
            };
            if (_arg_1.resistRating != null)
            {
                this.resistRating = _arg_1.resistRating;
            };
            if (_arg_1.modRating != null)
            {
                this.modRating = _arg_1.modRating;
            };
            if (_arg_1.baseDodge != null)
            {
                this.baseDodge = _arg_1.baseDodge;
            };
            if (_arg_1.baseBlock != null)
            {
                this.baseBlock = _arg_1.baseBlock;
            };
            if (_arg_1.baseParry != null)
            {
                this.baseParry = _arg_1.baseParry;
            };
            if (_arg_1.baseCrit != null)
            {
                this.baseCrit = _arg_1.baseCrit;
            };
            if (_arg_1.baseHit != null)
            {
                this.baseHit = _arg_1.baseHit;
            };
            if (_arg_1.baseHaste != null)
            {
                this.baseHaste = _arg_1.baseHaste;
            };
            if (_arg_1.baseMiss != null)
            {
                this.baseMiss = _arg_1.baseMiss;
            };
            if (_arg_1.baseResist != null)
            {
                this.baseResist = _arg_1.baseResist;
            };
            if (_arg_1.baseCritValue != null)
            {
                this.baseCritValue = _arg_1.baseCritValue;
            };
            if (_arg_1.baseBlockValue != null)
            {
                this.baseBlockValue = _arg_1.baseBlockValue;
            };
            if (_arg_1.baseResistValue != null)
            {
                this.baseResistValue = _arg_1.baseResistValue;
            };
            if (_arg_1.baseEventValue != null)
            {
                this.baseEventValue = _arg_1.baseEventValue;
            };
            if (_arg_1.PCDPSMod != null)
            {
                this.PCDPSMod = _arg_1.PCDPSMod;
            };
            if (_arg_1.curveExponent != null)
            {
                this.curveExponent = _arg_1.curveExponent;
            };
            if (_arg_1.statsExponent != null)
            {
                this.statsExponent = _arg_1.statsExponent;
            };
        }

        internal function spaceBy(_arg_1:int, _arg_2:int):String
        {
            var _local_3:String = String(_arg_1);
            while (_local_3.length < _arg_2)
            {
                _local_3 = (_local_3 + " ");
            };
            return (_local_3);
        }

        internal function spaceNumBy(_arg_1:Number, _arg_2:int):String
        {
            var _local_3:String = _arg_1.toString();
            _local_3 = _local_3.substr(0, _arg_2);
            while (_local_3.length < _arg_2)
            {
                _local_3 = (_local_3 + " ");
            };
            return (_local_3);
        }

        internal function showRatings():void
        {
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            var _local_11:*;
            var _local_12:*;
            var _local_13:*;
            var _local_14:*;
            var _local_15:*;
            var _local_16:*;
            var _local_1:* = this.world.myAvatar.dataLeaf;
            var _local_2:* = "";
            var _local_3:* = 1;
            var _local_4:* = 0;
            var _local_5:* = 0;
            _local_3 = 1;
            while (_local_3 <= 35)
            {
                if (_local_3 == 0)
                {
                    _local_3 = 1;
                };
                _local_6 = this.getInnateStats(_local_3);
                _local_7 = this.getIBudget(_local_3, 1);
                _local_8 = -1;
                _local_9 = -1;
                _local_10 = -1;
                _local_11 = -1;
                _local_12 = _local_1.sCat;
                _local_13 = this.copyObj(_local_1.sta);
                this.resetTableValues(_local_13);
                _local_14 = this.getBaseHPByLevel(_local_3);
                _local_15 = ((_local_14 / 20) * 0.7);
                _local_16 = (((2.25 * _local_15) / (100 / this.intAPtoDPS)) / 2);
                _local_4 = 0;
                while (_local_4 < this.stats.length)
                {
                    _local_2 = this.stats[_local_4];
                    _local_11 = _local_13[("$" + _local_2)];
                    switch (_local_2)
                    {
                        case "STR":
                            _local_8 = _local_16;
                            _local_13.$ap = (_local_13.$ap + (_local_11 * 2));
                            _local_13.$tcr = (_local_13.$tcr + (((_local_11 / _local_8) / 100) * 0.4));
                            break;
                    };
                    _local_4++;
                };
                _local_3 = (_local_3 + 1);
            };
        }

        public function applyCoreStatRatings(_arg_1:Object, _arg_2:Object):void
        {
            var _local_3:int = 1;
            var _local_4:* = 100;
            var _local_5:Object = this.world.myAvatar.getEquippedItemBySlot("Weapon");
            if (_local_5 != null)
            {
                if (_local_5.EnhLvl != null)
                {
                    _local_3 = _local_5.EnhLvl;
                };
                if (_local_5.EnhDPS != null)
                {
                    _local_4 = Number(_local_5.EnhDPS);
                };
                if (_local_4 == 0)
                {
                    _local_4 = 100;
                };
            };
            _local_4 = (_local_4 / 100);
            var _local_6:int = _arg_2.intLevel;
            var _local_7:* = "";
            var _local_8:int = this.getInnateStats(_local_6);
            var _local_9:Number = -1;
            var _local_10:Number = -1;
            var _local_11:Number = -1;
            var _local_12:int = -1;
            var _local_13:String = this.world.myAvatar.objData.sClassCat;
            var _local_14:int = this.getBaseHPByLevel(_local_6);
            var _local_15:int = 20;
            var _local_16:* = ((_local_14 / 20) * 0.7);
            var _local_17:Number = (((2.25 * _local_16) / (100 / this.intAPtoDPS)) / 2);
            this.resetTableValues(_arg_1);
            var _local_18:int;
            while (_local_18 < this.stats.length)
            {
                _local_7 = this.stats[_local_18];
                _local_12 = (_arg_1[("_" + _local_7)] + _arg_1[("^" + _local_7)]);
                switch (_local_7)
                {
                    case "STR":
                        _local_9 = _local_17;
                        if (_local_13 == "M1")
                        {
                            _arg_1.$sbm = (_arg_1.$sbm - (((_local_12 / _local_9) / 100) * 0.3));
                        };
                        if (_local_13 == "S1")
                        {
                            _arg_1.$ap = (_arg_1.$ap + Math.round((_local_12 * 1.4)));
                        }
                        else
                        {
                            _arg_1.$ap = (_arg_1.$ap + (_local_12 * 2));
                        };
                        if ((((((_local_13 == "M1") || (_local_13 == "M2")) || (_local_13 == "M3")) || (_local_13 == "M4")) || (_local_13 == "S1")))
                        {
                            if (_local_13 == "M4")
                            {
                                _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.7));
                            }
                            else
                            {
                                _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.4));
                            };
                        };
                        break;
                    case "INT":
                        _local_9 = _local_17;
                        _arg_1.$cmi = (_arg_1.$cmi - ((_local_12 / _local_9) / 100));
                        if (((_local_13.substr(0, 1) == "C") || (_local_13 == "M3")))
                        {
                            _arg_1.$cmo = (_arg_1.$cmo + ((_local_12 / _local_9) / 100));
                        };
                        if (_local_13 == "S1")
                        {
                            _arg_1.$sp = (_arg_1.$sp + Math.round((_local_12 * 1.4)));
                        }
                        else
                        {
                            _arg_1.$sp = (_arg_1.$sp + (_local_12 * 2));
                        };
                        if ((((((_local_13 == "C1") || (_local_13 == "C2")) || (_local_13 == "C3")) || (_local_13 == "M3")) || (_local_13 == "S1")))
                        {
                            if (_local_13 == "C2")
                            {
                                _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.5));
                            }
                            else
                            {
                                _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.3));
                            };
                        };
                        break;
                    case "DEX":
                        _local_9 = _local_17;
                        if ((((((_local_13 == "M1") || (_local_13 == "M2")) || (_local_13 == "M3")) || (_local_13 == "M4")) || (_local_13 == "S1")))
                        {
                            if (_local_13.substr(0, 1) != "C")
                            {
                                _arg_1.$thi = (_arg_1.$thi + (((_local_12 / _local_9) / 100) * 0.2));
                            };
                            if (((_local_13 == "M2") || (_local_13 == "M4")))
                            {
                                _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.5));
                            }
                            else
                            {
                                _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.3));
                            };
                            if (_local_13 == "M1")
                            {
                                if (_arg_1._tbl > 0.01)
                                {
                                    _arg_1.$tbl = (_arg_1.$tbl + (((_local_12 / _local_9) / 100) * 0.5));
                                };
                            };
                        };
                        if (((!(_local_13 == "M2")) && (!(_local_13 == "M3"))))
                        {
                            _arg_1.$tdo = (_arg_1.$tdo + (((_local_12 / _local_9) / 100) * 0.3));
                        }
                        else
                        {
                            _arg_1.$tdo = (_arg_1.$tdo + (((_local_12 / _local_9) / 100) * 0.5));
                        };
                        break;
                    case "WIS":
                        _local_9 = _local_17;
                        if (((((_local_13 == "C1") || (_local_13 == "C2")) || (_local_13 == "C3")) || (_local_13 == "S1")))
                        {
                            if (_local_13 == "C1")
                            {
                                _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.7));
                            }
                            else
                            {
                                _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.4));
                            };
                            _arg_1.$thi = (_arg_1.$thi + (((_local_12 / _local_9) / 100) * 0.2));
                        };
                        _arg_1.$tdo = (_arg_1.$tdo + (((_local_12 / _local_9) / 100) * 0.3));
                        break;
                    case "LCK":
                        _local_9 = _local_17;
                        _arg_1.$sem = (_arg_1.$sem + (((_local_12 / _local_9) / 100) * 2));
                        if (_local_13 == "S1")
                        {
                            _arg_1.$ap = (_arg_1.$ap + Math.round((_local_12 * 1)));
                            _arg_1.$sp = (_arg_1.$sp + Math.round((_local_12 * 1)));
                            _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.3));
                            _arg_1.$thi = (_arg_1.$thi + (((_local_12 / _local_9) / 100) * 0.1));
                            _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.3));
                            _arg_1.$tdo = (_arg_1.$tdo + (((_local_12 / _local_9) / 100) * 0.25));
                            _arg_1.$scm = (_arg_1.$scm + (((_local_12 / _local_9) / 100) * 2.5));
                        }
                        else
                        {
                            if (((((_local_13 == "M1") || (_local_13 == "M2")) || (_local_13 == "M3")) || (_local_13 == "M4")))
                            {
                                _arg_1.$ap = (_arg_1.$ap + Math.round((_local_12 * 0.7)));
                            };
                            if (((((_local_13 == "C1") || (_local_13 == "C2")) || (_local_13 == "C3")) || (_local_13 == "M3")))
                            {
                                _arg_1.$sp = (_arg_1.$sp + Math.round((_local_12 * 0.7)));
                            };
                            _arg_1.$tcr = (_arg_1.$tcr + (((_local_12 / _local_9) / 100) * 0.2));
                            _arg_1.$thi = (_arg_1.$thi + (((_local_12 / _local_9) / 100) * 0.1));
                            _arg_1.$tha = (_arg_1.$tha + (((_local_12 / _local_9) / 100) * 0.1));
                            _arg_1.$tdo = (_arg_1.$tdo + (((_local_12 / _local_9) / 100) * 0.1));
                            _arg_1.$scm = (_arg_1.$scm + (((_local_12 / _local_9) / 100) * 5));
                        };
                        break;
                };
                _local_18++;
            };
            _arg_1.wDPS = (Math.round((((this.getBaseHPByLevel(_local_3) / _local_15) * _local_4) * this.PCDPSMod)) + Math.round((_arg_1.$ap / this.intAPtoDPS)));
            _arg_1.mDPS = (Math.round((((this.getBaseHPByLevel(_local_3) / _local_15) * _local_4) * this.PCDPSMod)) + Math.round((_arg_1.$sp / this.intSPtoDPS)));
        }

        public function coeffToPct(_arg_1:Number):String
        {
            return (Number((_arg_1 * 100)).toFixed(2));
        }

        public function getIBudget(_arg_1:int, _arg_2:int):int
        {
            if (_arg_1 < 1)
            {
                _arg_1 = 1;
            };
            if (_arg_1 > this.intLevelCap)
            {
                _arg_1 = this.intLevelCap;
            };
            if (_arg_2 < 1)
            {
                _arg_2 = 1;
            };
            _arg_1 = Math.round(((_arg_1 + _arg_2) - 1));
            return (Math.round((this.GstBase + (Math.pow(((_arg_1 - 1) / (this.intLevelCap - 1)), this.statsExponent) * (this.GstGoal - this.GstBase)))));
        }

        public function getInnateStats(_arg_1:int):int
        {
            if (_arg_1 < 1)
            {
                _arg_1 = 1;
            };
            if (_arg_1 > this.intLevelCap)
            {
                _arg_1 = this.intLevelCap;
            };
            return (Math.round((this.PCstBase + (Math.pow(((_arg_1 - 1) / (this.intLevelCap - 1)), this.statsExponent) * (this.PCstGoal - this.PCstBase)))));
        }

        public function getBaseHPByLevel(_arg_1:*):*
        {
            if (_arg_1 < 1)
            {
                _arg_1 = 1;
            };
            if (_arg_1 > this.intLevelCap)
            {
                _arg_1 = this.intLevelCap;
            };
            return (Math.round((this.PChpBase1 + (Math.pow(((_arg_1 - 1) / (this.intLevelCap - 1)), this.curveExponent) * this.PChpDelta))));
        }

        public function catCodeToName(_arg_1:String):String
        {
            switch (_arg_1)
            {
                case "M1":
                    return ("Fighter");
                case "M2":
                    return ("Thief");
                case "M3":
                    return ("Hybrid");
                case "M4":
                    return ("Armsman");
                case "C1":
                    return ("Wizard");
                case "C2":
                    return ("Healer");
                case "C3":
                    return ("spellbreaker");
                case "S1":
                    return ("Lucky");
                default:
                    return (null);
            };
        }

        public function resetTableValues(_arg_1:Object):void
        {
            _arg_1._ap = 0;
            _arg_1.$ap = 0;
            _arg_1._sp = 0;
            _arg_1.$sp = 0;
            _arg_1._tbl = 0;
            _arg_1._tpa = 0;
            _arg_1._tdo = 0;
            _arg_1._tcr = 0;
            _arg_1._thi = 0;
            _arg_1._tha = 0;
            _arg_1._tre = 0;
            _arg_1.$tbl = this.baseBlock;
            _arg_1.$tpa = this.baseParry;
            _arg_1.$tdo = this.baseDodge;
            _arg_1.$tcr = this.baseCrit;
            _arg_1.$thi = this.baseHit;
            _arg_1.$tha = this.baseHaste;
            _arg_1.$tre = this.baseResist;
            _arg_1._cpo = 1;
            _arg_1._cpi = 1;
            _arg_1._cao = 1;
            _arg_1._cai = 1;
            _arg_1._cmo = 1;
            _arg_1._cmi = 1;
            _arg_1._cdo = 1;
            _arg_1._cdi = 1;
            _arg_1._cho = 1;
            _arg_1._chi = 1;
            _arg_1._cmc = 1;
            _arg_1.$cpo = 1;
            _arg_1.$cpi = 1;
            _arg_1.$cao = 1;
            _arg_1.$cai = 1;
            _arg_1.$cmo = 1;
            _arg_1.$cmi = 1;
            _arg_1.$cdo = 1;
            _arg_1.$cdi = 1;
            _arg_1.$cho = 1;
            _arg_1.$chi = 1;
            _arg_1.$cmc = 1;
            _arg_1._scm = this.baseCritValue;
            _arg_1._sbm = this.baseBlockValue;
            _arg_1._srm = this.baseResistValue;
            _arg_1._sem = this.baseEventValue;
            _arg_1.$scm = this.baseCritValue;
            _arg_1.$sbm = this.baseBlockValue;
            _arg_1.$srm = this.baseResistValue;
            _arg_1.$sem = this.baseEventValue;
            _arg_1._shb = 0;
            _arg_1._smb = 0;
            _arg_1.$shb = 0;
            _arg_1.$smb = 0;
        }

        public function getCategoryStats(_arg_1:String, _arg_2:int):Object
        {
            var _local_3:* = this.getInnateStats(_arg_2);
            var _local_4:* = this.classCatMap[_arg_1].ratios;
            var _local_5:* = {};
            var _local_6:* = "";
            var _local_7:int;
            while (_local_7 < this.stats.length)
            {
                _local_6 = this.stats[_local_7];
                _local_5[_local_6] = Math.round((_local_4[_local_7] * _local_3));
                _local_7++;
            };
            return (_local_5);
        }

        public function applyAuraEffect(_arg_1:*, _arg_2:*):*
        {
            switch (_arg_1.typ)
            {
                case "+":
                    _arg_2[("$" + _arg_1.sta)] = (_arg_2[("$" + _arg_1.sta)] + Number(_arg_1.val));
                    return;
                case "-":
                    _arg_2[("$" + _arg_1.sta)] = (_arg_2[("$" + _arg_1.sta)] - Number(_arg_1.val));
                    return;
                case "*":
                    _arg_2[("$" + _arg_1.sta)] = Math.round((_arg_2[("$" + _arg_1.sta)] * Number(_arg_1.val)));
                    return;
            };
        }

        public function removeAuraEffect(_arg_1:*, _arg_2:*):*
        {
            switch (_arg_1.typ)
            {
                case "+":
                    _arg_2[("$" + _arg_1.sta)] = (_arg_2[("$" + _arg_1.sta)] - Number(_arg_1.val));
                    return;
                case "-":
                    _arg_2[("$" + _arg_1.sta)] = (_arg_2[("$" + _arg_1.sta)] + Number(_arg_1.val));
                    return;
                case "*":
                    _arg_2[("$" + _arg_1.sta)] = Math.round((_arg_2[("$" + _arg_1.sta)] / Number(_arg_1.val)));
            };
        }

        public function getStatsA(_arg_1:Object, _arg_2:String):Object
        {
            var _local_6:Object;
            var _local_3:int = ((_arg_1.sType.toLowerCase() == "enhancement") ? _arg_1.iLvl : _arg_1.EnhLvl);
            var _local_4:int = ((_arg_1.sType.toLowerCase() == "enhancement") ? _arg_1.iRty : _arg_1.EnhRty);
            var _local_5:int = Math.round((this.getIBudget(_local_3, _local_4) * this.ratiosBySlot[_arg_2]));
            var _local_7:* = -1;
            var _local_8:* = ["iEND", "iSTR", "iINT", "iDEX", "iWIS", "iLCK"];
            var _local_9:* = 0;
            var _local_10:* = "";
            var _local_11:* = {};
            var _local_12:* = 0;
            var _local_13:int;
            var _local_14:Object = {};
            this.world.initPatternTree();
            if (_arg_1.PatternID != null)
            {
                _local_6 = this.world.enhPatternTree[_arg_1.PatternID];
            };
            if (_arg_1.EnhPatternID != null)
            {
                _local_6 = this.world.enhPatternTree[_arg_1.EnhPatternID];
            };
            if (_local_6 != null)
            {
                _local_13 = 0;
                while (_local_13 < this.stats.length)
                {
                    _local_10 = ("i" + this.stats[_local_13]);
                    if (_local_6[_local_10] != null)
                    {
                        _local_11[_local_10] = Math.round(((_local_5 * _local_6[_local_10]) / 100));
                        _local_12 = (_local_12 + _local_11[_local_10]);
                    };
                    _local_13++;
                };
                _local_9 = 0;
                while (_local_12 < _local_5)
                {
                    _local_10 = _local_8[_local_9];
                    if (_local_11[_local_10] != null)
                    {
                        _local_11[_local_10]++;
                        _local_12++;
                    };
                    if (++_local_9 > (_local_8.length - 1))
                    {
                        _local_9 = 0;
                    };
                };
                _local_13 = 0;
                while (_local_13 < this.stats.length)
                {
                    _local_7 = _local_11[("i" + this.stats[_local_13])];
                    if (((!(_local_7 == null)) && (!(_local_7 == "0"))))
                    {
                        _local_14[("$" + this.stats[_local_13])] = _local_7;
                    };
                    _local_13++;
                };
            };
            return (_local_14);
        }

        public function getDisplayEnhName(_arg_1:Object):String
        {
            if (((_arg_1) && (_arg_1.hasOwnProperty("DIS"))))
            {
                switch (_arg_1.sName)
                {
                    case "Vim":
                    case "Examen":
                    case "Pneuma":
                    case "Anima":
                        return (_arg_1.sName);
                    case "Hearty":
                        return ("Grimskull");
                    default:
                        return ("Forge");
                };
            };
            if (_arg_1)
            {
                return (_arg_1.sName);
            };
            return ("");
        }

        public function getDisplayEnhTraitName(_arg_1:Object):String
        {
            switch (_arg_1.sName)
            {
                case "Vim":
                case "Examen":
                    return ("Ether");
                case "Pneuma":
                case "Anima":
                    return ("Clairvoyance");
                default:
                    return (_arg_1.sName);
            };
        }

        public function getFullStatName(_arg_1:String):String
        {
            var _local_2:* = "";
            _arg_1 = _arg_1.toLowerCase();
            if (_arg_1.indexOf("str") > -1)
            {
                _local_2 = "Strength";
            };
            if (_arg_1.indexOf("int") > -1)
            {
                _local_2 = "Intellect";
            };
            if (_arg_1.indexOf("dex") > -1)
            {
                _local_2 = "Dexterity";
            };
            if (_arg_1.indexOf("wis") > -1)
            {
                _local_2 = "Wisdom";
            };
            if (_arg_1.indexOf("end") > -1)
            {
                _local_2 = "Endurance";
            };
            if (_arg_1.indexOf("lck") > -1)
            {
                _local_2 = "Luck";
            };
            if (_arg_1.indexOf("tha") > -1)
            {
                _local_2 = "Haste";
            };
            if (_arg_1.indexOf("thi") > -1)
            {
                _local_2 = "Hit";
            };
            if (_arg_1.indexOf("tcr") > -1)
            {
                _local_2 = "Critcal Hit";
            };
            if (_arg_1.indexOf("tcm") > -1)
            {
                _local_2 = "Crit Value";
            };
            if (_arg_1.indexOf("tdo") > -1)
            {
                _local_2 = "Evasion";
            };
            return (_local_2);
        }

        public function getRarityString(_arg_1:int):String
        {
            switch (_arg_1)
            {
                case 0:
                case 10:
                    return ("Unknown");
                case 1:
                    return ("Enhancement +0");
                case 2:
                    return ("Enhancement +1");
                case 3:
                    return ("Enhancement +2");
                case 4:
                    return ("Enhancement +3");
                case 5:
                    return ("Enhancement +4");
                case 6:
                    return ("Enhancement +5");
                case 7:
                    return ("Enhancement +6");
                case 8:
                    return ("Enhancement +100");
                case 9:
                    return ("Enhancement +200");
                case 11:
                    return ("Common");
                case 12:
                    return ("Weird");
                case 13:
                    return ("Awesome");
                case 14:
                    return ("1% Drop");
                case 15:
                    return ("5% Drop");
                case 16:
                    return ("Boss Drop");
                case 17:
                    return ("Hidden Secret");
                case 18:
                    return ("Junk");
                case 19:
                    return ("Impossible");
                case 20:
                    return ("Artifact");
                case 21:
                    return ("Limited Time Drop");
                case 23:
                    return ("Crazy");
                case 24:
                    return ("Expensive");
                case 25:
                    return ("Placeholder");
                case 30:
                    return ("Rare");
                case 35:
                    return ("Epic");
                case 36:
                    return ("Champion");
                case 40:
                    return ("Verification Shop");
                case 50:
                    return ("Seasonal");
                case 55:
                    return ("Seasonal Rare");
                case 60:
                    return ("Event");
                case 65:
                    return ("Event Rare");
                case 67:
                    return ("Infinity");
                case 68:
                    return ("New Collection Chest");
                case 70:
                    return ("Limited Rare");
                case 75:
                    return ("Collector");
                case 80:
                    return ("Promo");
                case 81:
                    return ("Founder");
                case 88:
                    return ("Benevolent");
                case 90:
                    return ("Ultra Rare");
                case 91:
                    return ("Achievement Tracker");
                case 92:
                    return ("Upgrade Pack");
                case 93:
                    return ("Limited Quantity");
                case 94:
                    return ("Frostval Gifting");
                case 95:
                    return ("Super Ultra Rare");
                case 96:
                    return ("Kickstarter Backer");
                case 99:
                    return ("Custom Item");
                case 100:
                    return ("Legendary");
            };
            return ("Unknown");
        }

        public function toggleItemEquip(_arg_1:Object):Boolean
        {
            var _local_2:* = this.world.getUoLeafById(this.world.myAvatar.uid);
            var _local_3:Boolean;
            if (_local_2.intState != 1)
            {
                this.MsgBox.notify("Action cannot be performed during combat!");
            }
            else
            {
                if (this.world.bPvP)
                {
                    this.MsgBox.notify("Items may not be equipped or unequipped during a PvP match!");
                }
                else
                {
                    if (_arg_1.bEquip == 1)
                    {
                        if (((_arg_1.sES == "Weapon") || (_arg_1.sES == "ar")))
                        {
                            this.MsgBox.notify("Selected Item cannot be unequipped!");
                        }
                        else
                        {
                            _local_3 = true;
                            if (_arg_1.sType.toLowerCase() != "item")
                            {
                                this.world.sendUnequipItemRequest(_arg_1);
                            }
                            else
                            {
                                this.world.unequipUseableItem(_arg_1);
                            };
                        };
                    }
                    else
                    {
                        if (((_arg_1.bUpg == 1) && (!(this.world.myAvatar.isUpgraded()))))
                        {
                            this.showUpgradeWindow();
                        }
                        else
                        {
                            if (int(_arg_1.EnhLvl) > int(this.world.myAvatar.objData.intLevel))
                            {
                                this.MsgBox.notify("Level requirement not met!");
                            }
                            else
                            {
                                if (((!(_arg_1.sType.toLowerCase() == "item")) && (((((!(_arg_1.sES == "mi")) && (!(_arg_1.sES == "co"))) && (!(_arg_1.sES == "pe"))) && (!(_arg_1.sES == "am"))) && (!(_arg_1.EnhID > 0)))))
                                {
                                    this.MsgBox.notify("Selected item requires enhancement!");
                                }
                                else
                                {
                                    if (_arg_1.sType.toLowerCase() != "item")
                                    {
                                        _local_3 = this.world.sendEquipItemRequest(_arg_1);
                                    }
                                    else
                                    {
                                        _local_3 = true;
                                        this.world.equipUseableItem(_arg_1);
                                    };
                                };
                            };
                        };
                    };
                };
            };
            return (_local_3);
        }

        public function tryEnhance(_arg_1:Array, _arg_2:Object, _arg_3:Boolean=false):void
        {
            if (((!(_arg_1 == null)) && (!(_arg_2 == null))))
            {
                if (_arg_2.iLvl > this.world.myAvatar.objData.intLevel)
                {
                    this.MsgBox.notify("Level requirement not met!");
                }
                else
                {
                    if (_arg_1.EnhID == _arg_2.ItemID)
                    {
                        this.MsgBox.notify("Selected Enhancement already applied to item!");
                    }
                    else
                    {
                        if (_arg_3)
                        {
                            this.world.sendEnhItemRequestShop(_arg_1, _arg_2);
                        }
                        else
                        {
                            this.world.sendEnhItemRequestLocal(_arg_1, _arg_2);
                        };
                    };
                };
            };
        }

        public function doIHaveEnhancements():Boolean
        {
            var _local_1:Object;
            for each (_local_1 in this.world.myAvatar.items)
            {
                if (_local_1.sType.toLowerCase() == "enhancement")
                {
                    return (true);
                };
            };
            return (false);
        }

        public function isItemEnhanceable(_arg_1:Object):Boolean
        {
            return (["Weapon", "he", "ba", "pe", "ar"].indexOf(_arg_1.sES) >= 0);
        }

        public function resetInvTreeByItemID(ItemID:int):*
        {
            var item:Object;
            try
            {
                item = this.world.invTree[ItemID];
                if (("EnhID" in item))
                {
                    item.EnhID = -1;
                };
                if (("EnhRty" in item))
                {
                    item.EnhRty = -1;
                };
                if (("EnhDPS" in item))
                {
                    item.EnhDPS = -1;
                };
                if (("EnhRng" in item))
                {
                    item.EnhRng = -1;
                };
                if (("EnhLvl" in item))
                {
                    item.EnhLvl = -1;
                };
                if (("EnhPatternID" in item))
                {
                    item.EnhPatternID = -1;
                };
            }
            catch(e:Error)
            {
                trace(("[Game] ERR resetInvTreeByItemID: " + e.message));
            };
        }

        public function isMergeShop(_arg_1:Object):Boolean
        {
            var _local_2:Object;
            for each (_local_2 in _arg_1.items)
            {
                if (("turnin" in _local_2))
                {
                    return (true);
                };
            };
            return (false);
        }

        public function recursiveStop(_arg_1:MovieClip):void
        {
            var _local_3:MovieClip;
            var _local_4:int;
            var _local_5:DisplayObject;
            var _local_6:MovieClip;
            var _local_2:Array = [_arg_1];
            while (_local_2.length > 0)
            {
                _local_3 = _local_2.pop();
                _local_4 = 0;
                while (_local_4 < _local_3.numChildren)
                {
                    _local_5 = _local_3.getChildAt(_local_4);
                    if ((_local_5 is MovieClip))
                    {
                        _local_6 = MovieClip(_local_5);
                        if (_local_6.totalFrames > 1)
                        {
                            _local_6.gotoAndStop(_local_6.totalFrames);
                        }
                        else
                        {
                            _local_6.stop();
                        };
                        _local_2.push(_local_6);
                    };
                    _local_4++;
                };
            };
        }

        public function recursiveStopSafe(mc:MovieClip):void
        {
            var current:MovieClip;
            var i:int;
            var child:DisplayObject;
            var stack:Array = [mc];
            while (stack.length > 0)
            {
                current = stack.pop();
                try
                {
                    current.stop();
                }
                catch(e:Error)
                {
                };
                i = (current.numChildren - 1);
                for (;i >= 0;(i = (i - 1)))
                {
                    child = null;
                    try
                    {
                        child = current.getChildAt(i);
                    }
                    catch(e2:Error)
                    {
                        continue;
                    };
                    if ((child is MovieClip))
                    {
                        stack.push(MovieClip(child));
                    };
                };
            };
        }

        public function getTravelMapData():void
        {
            if (this.travelMapData != null)
            {
                this.showMapUI();
                return;
            };
            if (this.ui.getChildByName("travelLoaderMC"))
            {
                return;
            };
            this.travelLoaderMC = new ((this.world.getClass("mcLoader") as Class))();
            this.travelLoaderMC.x = 400;
            this.travelLoaderMC.y = 211;
            this.travelLoaderMC.name = "travelLoaderMC";
            this.ui.addChild(this.travelLoaderMC);
            var _local_1:String = ("api/data/travelmap?v=" + this.world.objInfo["sVersion"]);
            var _local_2:URLLoader = new URLLoader();
            if ((((String(this.loaderInfo.url).toLowerCase().indexOf("file://") >= 0) || (String(this.loaderInfo.url).toLowerCase().indexOf("cdn.aq.com") >= 0)) || (String(this.loaderInfo.url).toLowerCase().indexOf("aqworldscdn.aq.com") >= 0)))
            {
                _local_1 = ("https://game.aq.com/game/" + _local_1);
            }
            else
            {
                _local_1 = (this.params.sURL + _local_1);
            };
            var _local_3:URLRequest = new URLRequest(_local_1);
            _local_3.method = URLRequestMethod.GET;
            _local_2.addEventListener(Event.COMPLETE, this.onTravelMapComplete, false, 0, true);
            _local_2.addEventListener(ProgressEvent.PROGRESS, this.onTravelMapProgress, false, 0, true);
            _local_2.addEventListener(IOErrorEvent.IO_ERROR, this.onTravelError, false, 0, true);
            _local_2.load(_local_3);
        }

        private function onTravelMapComplete(_arg_1:Event):void
        {
            this.dropTravelLoader();
            var _local_2:String = String(_arg_1.target.data);
            var _local_3:Object = JSON.parse(_local_2);
            this.travelMapData = _local_3;
            this.WorldMapData = new worldMap(this.travelMapData);
            this.showMapUI();
        }

        private function showMapUI():void
        {
            var _local_1:MovieClip = ((this.ui.mcPopup.currentLabel == "Map") ? (this.ui.mcPopup.mcMap as MovieClip) : null);
            if (_local_1 == null)
            {
                return;
            };
            if (this.mapUILoader != null)
            {
                try
                {
                    this.mapUILoader.close();
                }
                catch(errC:Error)
                {
                };
                try
                {
                    this.mapUILoader.unloadAndStop();
                }
                catch(err:Error)
                {
                };
                this.mapUILoader = null;
            };
            if (_local_1.numChildren > 0)
            {
                _local_1.removeChildAt(0);
            };
            this.mapUILoader = new AirLoader();
            this.mapUILoader.load(new URLRequest(vurl((serverFilePath + this.world.objInfo.sMap))), new LoaderContext(false, AirLoader.trust(ApplicationDomain.currentDomain)));
            _local_1.addChild(this.mapUILoader);
        }

        private function dropTravelLoader():void
        {
            if (((!(this.travelLoaderMC == null)) && (!(this.travelLoaderMC.parent == null))))
            {
                this.travelLoaderMC.parent.removeChild(this.travelLoaderMC);
            };
            this.travelLoaderMC = null;
        }

        private function onTravelMapProgress(_arg_1:ProgressEvent):void
        {
            this.bLoaded = _arg_1.bytesLoaded;
            this.bTotal = _arg_1.bytesTotal;
            var _local_2:int = int(((this.bLoaded / this.bTotal) * 100));
            var _local_3:Number = (this.bLoaded / this.bTotal);
            if (this.travelLoaderMC == null)
            {
                return;
            };
            this.travelLoaderMC.mcPct.text = (_local_2 + "%");
            if (this.bLoaded >= this.bTotal)
            {
                if (this.travelLoaderMC.parent != null)
                {
                    this.travelLoaderMC.parent.removeChild(this.travelLoaderMC);
                };
                this.travelLoaderMC = null;
            };
        }

        private function onTravelError(_arg_1:IOErrorEvent):void
        {
            trace(("[Load] ERR travel map load failed: " + _arg_1.text));
            this.dropTravelLoader();
        }

        public function checkPasswordStrength(_arg_1:String):int
        {
            var _local_2:Number = 0;
            var _local_3:Array = _arg_1.split("");
            var _local_4:Array = [];
            var _local_5:uint;
            var _local_6:String = _local_3[0];
            var _local_7:Boolean;
            var _local_8:String = _arg_1.toLowerCase();
            var _local_9:uint;
            while (_local_9 < this.weakPass.length)
            {
                if (_local_8 == this.weakPass[_local_9])
                {
                    return (-1);
                };
                _local_9++;
            };
            var _local_10:uint;
            while (_local_10 < _local_3.length)
            {
                if (((!(_local_7)) && (!(_local_6 == _local_3[_local_10]))))
                {
                    _local_7 = true;
                };
                if (_local_10 == 0)
                {
                    _local_2 = (_local_2 + 4);
                    _local_4.push(_local_3[_local_10]);
                }
                else
                {
                    if (_local_10 < 8)
                    {
                        if (!this.isRepeat(_local_4, _local_3[_local_10]))
                        {
                            _local_4.push(_local_3[_local_10]);
                            _local_2 = (_local_2 + 2);
                        }
                        else
                        {
                            _local_2 = (_local_2 + 2);
                        };
                    }
                    else
                    {
                        if (_local_10 < 21)
                        {
                            if (!this.isRepeat(_local_4, _local_3[_local_10]))
                            {
                                _local_4.push(_local_3[_local_10]);
                                _local_2 = (_local_2 + 1.5);
                            }
                            else
                            {
                                _local_2 = (_local_2 + 1.5);
                            };
                        }
                        else
                        {
                            if (!this.isRepeat(_local_4, _local_3[_local_10]))
                            {
                                _local_4.push(_local_3[_local_10]);
                                _local_2 = (_local_2 + 1);
                            }
                            else
                            {
                                _local_2 = (_local_2 + 1);
                            };
                        };
                    };
                };
                if (((_local_5 < 6) && (!(this.isAlphaChar(_local_3[_local_10])))))
                {
                    _local_2++;
                    _local_5++;
                };
                _local_10++;
            };
            return ((_local_7) ? _local_2 : -1);
        }

        private function isAlphaChar(_arg_1:String):Boolean
        {
            var _local_2:uint = _arg_1.charCodeAt(0);
            return ((((_local_2 >= 65) && (_local_2 < 123)) || ((_local_2 >= 48) && (_local_2 < 58))) ? true : false);
        }

        private function isRepeat(_arg_1:Array, _arg_2:String):Boolean
        {
            var _local_3:uint;
            while (_local_3 < _arg_1.length)
            {
                if (_arg_1[_local_3] == _arg_2)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function loadGameMenu():void
        {
            if (((!(this.gameMenuLoader == null)) || (!(this.mcGameMenu == null))))
            {
                return;
            };
            if ((((this.world == null) || (this.world.objInfo == null)) || (this.world.objInfo.gMenu == null)))
            {
                return;
            };
            if ((((this.gameMenuBuildPending) && (!(this.assetsDomain == null))) && (this.assetsDomain.hasDefinition("GameMenu"))))
            {
                this.buildGameMenuInstance();
                return;
            };
            this.gameMenuURL = vurl((serverFilePath + this.world.objInfo.gMenu));
            this.gameMenuRetried = false;
            this.startGameMenuLoad(this.gameMenuURL);
        }

        private function startGameMenuLoad(sURL:String):void
        {
            trace(("[UI] loadGameMenu: " + sURL));
            this.gameMenuLoader = new AirLoader();
            this.gameMenuLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, this.gameMenuCallBack, false, 0, true);
            this.gameMenuLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.gameMenuErrorHandler, false, 0, true);
            this.gameMenuLoader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.gameMenuErrorHandler, false, 0, true);
            try
            {
                this.gameMenuLoader.load(new URLRequest(sURL), this.assetsContext);
            }
            catch(e:Error)
            {
                trace(("[UI] ERR loadGameMenu: " + e.message));
                gameMenuLoader = null;
            };
        }

        private function buildGameMenuInstance():void
        {
            try
            {
                if (((!(this.mcGameMenu == null)) && (!(this.mcGameMenu.parent == null))))
                {
                    this.mcGameMenu.parent.removeChild(this.mcGameMenu);
                };
            }
            catch(eR:Error)
            {
            };
            this.mcGameMenu = null;
            if (((this.ui == null) || (this.world == null)))
            {
                return;
            };
            if (((this.world.myAvatar == null) || (this.world.myAvatar.objData == null)))
            {
                this.gameMenuBuildPending = true;
                trace("[UI] gameMenu build deferred: avatar not ready");
                return;
            };
            this.gameMenuBuildPending = false;
            if (!this.assetsDomain.hasDefinition("GameMenu"))
            {
                trace("[Load] ERR missing linkage GameMenu");
                return;
            };
            try
            {
                if (this.world.objInfo != null)
                {
                    delete this.world.objInfo["gameNewsJSON"];
                    delete this.world.objInfo["gameNewsVersion"];
                };
            }
            catch(eN:Error)
            {
            };
            var _local_1:* = (this.assetsDomain.getDefinition("GameMenu") as Class);
            this.mcGameMenu = MovieClip(new (_local_1)());
            this.mcGameMenu.name = "gameMenu";
            this.mcGameMenu.visible = (!(this.world.strMapName == "reenstest"));
            this.mcGameMenu.x = 750;
            this.ui.addChild(this.mcGameMenu);
        }

        private function gameMenuReady():Boolean
        {
            if (this.mcGameMenu == null)
            {
                return (false);
            };
            if (!("menuBG" in this.mcGameMenu))
            {
                return (true);
            };
            return ((!(this.mcGameMenu.menuBG == null)) && (!(this.mcGameMenu.menuBG.getChildByName("mc") == null)));
        }

        public function resetGameMenu():void
        {
            if (this.gameMenuLoader != null)
            {
                try
                {
                    this.gameMenuLoader.close();
                }
                catch(eC:Error)
                {
                };
                this.gameMenuLoader = null;
            };
            this.gameMenuURL = null;
            this.gameMenuBuildPending = false;
            try
            {
                if (((!(this.mcGameMenu == null)) && (!(this.mcGameMenu.parent == null))))
                {
                    this.mcGameMenu.parent.removeChild(this.mcGameMenu);
                };
            }
            catch(eR:Error)
            {
            };
            this.mcGameMenu = null;
        }

        public function MenuShow():void
        {
            try
            {
                if (this.mcGameMenu == null)
                {
                    this.loadGameMenu();
                    return;
                };
                if (this.mcGameMenu.currentLabel == "Open")
                {
                    if (((this.mcGameMenu.visible) && (this.gameMenuReady())))
                    {
                        this.mcGameMenu.gotoAndPlay("Close");
                    }
                    else
                    {
                        this.buildGameMenuInstance();
                    };
                }
                else
                {
                    this.mcGameMenu.gotoAndStop("Open");
                };
            }
            catch(e:Error)
            {
                trace(("[UI] ERR MenuShow: " + e.message));
            };
        }

        private function gameMenuCallBack(_arg_1:Event):void
        {
            this.gameMenuLoader = null;
            this.buildGameMenuInstance();
        }

        private function gameMenuErrorHandler(_arg_1:ErrorEvent):void
        {
            trace(("[UI] ERR gameMenu load failed: " + _arg_1.text));
            this.gameMenuLoader = null;
            if (((!(this.gameMenuRetried)) && (!(this.gameMenuURL == null))))
            {
                this.gameMenuRetried = true;
                this.startGameMenuLoad(((this.gameMenuURL + ((this.gameMenuURL.indexOf("?") < 0) ? "?r=" : "&r=")) + getTimer()));
            };
        }

        public function menuClose():void
        {
            try
            {
                if (this.firstMenu)
                {
                    this.firstMenu = false;
                }
                else
                {
                    if (((this.mcGameMenu == null) || (!(this.gameMenuReady()))))
                    {
                        return;
                    };
                    if (this.mcGameMenu.currentLabel != "Close")
                    {
                        this.mcGameMenu.gotoAndPlay("Close");
                    };
                };
            }
            catch(e:Error)
            {
                trace(("[UI] ERR menuClose: " + e.message));
            };
        }

        public function openMenu():void
        {
            try
            {
                if (this.mcGameMenu == null)
                {
                    this.loadGameMenu();
                    return;
                };
                if (this.mcGameMenu.currentLabel == "Open")
                {
                    if (((!(this.mcGameMenu.visible)) || (!(this.gameMenuReady()))))
                    {
                        this.buildGameMenuInstance();
                    };
                }
                else
                {
                    this.mcGameMenu.gotoAndStop("Open");
                };
            }
            catch(e:Error)
            {
                trace(("[UI] ERR openMenu: " + e.message));
            };
        }

        public function getFilePath():String
        {
            return (serverFilePath);
        }

        public function getGamePath():String
        {
            return (serverGamePath);
        }

        public function initWorld():void
        {
            if (this.world != null)
            {
                this.world.killTimers();
                this.world.killListeners();
                this.world.clearLoaders(true);
                this.world.clearMonstersAndProps();
                this.world.destroyAllAvatars();
                this.removeChild(this.world);
                this.world = null;
            };
            this.world = new World(MovieClip(this));
            if (((!(this.ui == null)) && (this.ui.parent == this)))
            {
                this.addChildAt(this.world, getChildIndex(this.ui));
            }
            else
            {
                this.addChild(this.world);
            };
        }

        public function grayAll(_arg_1:DisplayObjectContainer):void
        {
            var _local_2:DisplayObjectContainer;
            var _local_3:int;
            var _local_4:int;
            if (_arg_1 == null)
            {
                return;
            };
            if (((_arg_1 is MovieClip) && (!(_arg_1 == this))))
            {
                (_arg_1 as MovieClip).stop();
            };
            if (_arg_1.numChildren)
            {
                _local_4 = _arg_1.numChildren;
                while (_local_3 < _local_4)
                {
                    if ((_arg_1.getChildAt(_local_3) is DisplayObjectContainer))
                    {
                        _local_2 = (_arg_1.getChildAt(_local_3) as DisplayObjectContainer);
                        if (_local_2.numChildren)
                        {
                            makeGrayscale(_local_2);
                        }
                        else
                        {
                            if ((_local_2 is MovieClip))
                            {
                                makeGrayscale((_local_2 as MovieClip));
                            };
                        };
                    };
                    _local_3++;
                };
            };
        }

        public function testJSCallback():void
        {
            trace("[Game] testJSCallback: callback received from webpage");
        }

        public function onAddedToStage(_arg_1:Event):void
        {
            Game.root = this;
            this.registerErrorSuppression();
            MinigameSkip.init(this);
            this.stage.showDefaultContextMenu = false;
            stage.stageFocusRect = false;
            this.mcConnDetail = new ConnDetailMC(this);
            serverFilePath = ((this.params.sFilePath != null) ? String(this.params.sFilePath) : this.loaderInfo.url.substring(0, (this.loaderInfo.url.lastIndexOf("/") + 1)));
            serverGamePath = (serverFilePath.slice(0, serverFilePath.lastIndexOf("/gamefiles")) + "/");
            this.sFilePath = serverFilePath;
            trace(("[Game] serverFilePath: " + serverFilePath));
            gotoAndPlay((((this.charCount() > 0) && (this.litePreference.data.bCharSelect)) ? "Select" : "Login"));
            if (this.userPreference.data.quality != "AUTO")
            {
                stage.quality = this.userPreference.data.quality;
            };
            this.applyMaxFPS();
        }

        public function init():void
        {
            var _local_1:*;
            ISWEB = this.params.isWeb;
            this.extCall = new ExternalCalls(true, this.params.strSourceID, (this as MovieClip));
            for (_local_1 in this.params)
            {
            };
            if (this.MsgBox)
            {
                (this.MsgBox.visible = false);
            };
            (this.IsEU = this.params.isEU);
            this.readQueryString();
            if (((this.mcLogin) && (this.mcLogin.fbConnect)))
            {
                (this.mcLogin.fbConnect.visible = this.showFB);
            };
            this.extCall.setGameObject(this.swfObj);
            if (this.params.sURL == null)
            {
                (this.params.sURL = "https://saerune.test/");
            };
            (this.serverPath = this.params.sURL);
            FacebookConnect.RegisterGame(this);
            if (this.params.doSignup)
            {
                (this.params.doSignup = false);
                gotoAndPlay("Account");
            };
        }

        public function FBMessage(_arg_1:*, _arg_2:*):*
        {
            trace(((("[Game] FBMessage: " + _arg_1) + " retVal: ") + _arg_2));
            FacebookConnect.handleFBMessage(_arg_1, _arg_2);
        }

        public function SendMessage(_arg_1:*, _arg_2:*):*
        {
        }

        public function FB_showFeedDialog(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            if (ISWEB)
            {
                this.extCall.showFeedDialog(_arg_1, _arg_2, _arg_3);
            };
        }

        public function toggleFullScreen():void
        {
            var screenRectangle:Rectangle;
            if (stage["displayState"] == StageDisplayState.NORMAL)
            {
                screenRectangle = new Rectangle(0, 0, 960, 550);
                try
                {
                    (stage["fullScreenSourceRect"] = screenRectangle);
                    (stage["displayState"] = StageDisplayState.FULL_SCREEN_INTERACTIVE);
                }
                catch(error:Error)
                {
                    try
                    {
                        (stage["displayState"] = StageDisplayState.FULL_SCREEN);
                    }
                    catch(errFS:Error)
                    {
                    };
                };
            }
            else
            {
                (stage["displayState"] = StageDisplayState.NORMAL);
            };
        }

        public function showBallyhooAd(_arg_1:String):void
        {
            (stage["displayState"] = StageDisplayState.NORMAL);
            this.extCall.showIt(_arg_1);
        }

        public function callJSFunction(_arg_1:String):void
        {
            this.extCall.callJSFunction(_arg_1);
        }

        private function readQueryString():*
        {
            var _local_1:*;
            var _local_2:Array;
            var _local_3:*;
            var _local_4:*;
            var _local_5:String;
            var _local_6:String;
            var _local_7:String;
            try
            {
                _local_1 = "";
                if (ISWEB)
                {
                    (_local_1 = this.extCall.getQueryString());
                };
                if (_local_1)
                {
                    _local_2 = _local_1.split("&");
                    _local_3 = 0;
                    _local_4 = -1;
                    while (_local_3 < _local_2.length)
                    {
                        _local_5 = _local_2[_local_3];
                        if ((_local_4 = _local_5.indexOf("=")) > 0)
                        {
                            _local_6 = _local_5.substring(0, _local_4);
                            _local_7 = _local_5.substring((_local_4 + 1));
                            (this.querystring[_local_6] = _local_7);
                        };
                        _local_3++;
                    };
                };
            }
            catch(e:Error)
            {
            };
        }

        public function initLogin():void
        {
            var curTS:Number;
            var iDiff:Number;
            stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.key_StageLogin);
            (this.mcLogin.ni.tabIndex = 1);
            (this.mcLogin.pi.tabIndex = 2);
            this.mcLogin.ni.removeEventListener(FocusEvent.FOCUS_IN, this.onUserFocus);
            this.mcLogin.ni.removeEventListener(KeyboardEvent.KEY_DOWN, this.key_TextLogin);
            this.mcLogin.pi.removeEventListener(KeyboardEvent.KEY_DOWN, this.key_TextLogin);
            this.mcLogin.btnLogin.removeEventListener(MouseEvent.CLICK, this.onLoginClick);
            this.mcLogin.btnFBLogin.removeEventListener(MouseEvent.CLICK, this.onFBLoginClick);
            this.mcLogin.mcForgotPassword.removeEventListener(MouseEvent.CLICK, this.onForgotPassword);
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.key_StageLogin);
            this.mcLogin.ni.addEventListener(FocusEvent.FOCUS_IN, this.onUserFocus);
            this.mcLogin.ni.addEventListener(KeyboardEvent.KEY_DOWN, this.key_TextLogin);
            this.mcLogin.pi.addEventListener(KeyboardEvent.KEY_DOWN, this.key_TextLogin);
            this.mcLogin.btnLogin.addEventListener(MouseEvent.CLICK, this.onLoginClick);
            this.mcLogin.btnFBLogin.addEventListener(MouseEvent.CLICK, this.onFBLoginClick);
            this.mcLogin.mcForgotPassword.addEventListener(MouseEvent.CLICK, this.onForgotPassword);
            this.mcLogin.mcManageAccount.addEventListener(MouseEvent.CLICK, this.onManageClick);
            this.loadUserPreference();
            (this.mcLogin.warning.s = String("Sorry! You have been disconnected. \n You will be able to login after $s seconds."));
            (this.mcLogin.warning.visible = false);
            (this.mcLogin.warning.alpha = 0);
            if (this.params.sURL != null)
            {
                (this.mcLogin.mcLogo.txtTitle.htmlText = ('<font color="#FFB231">New Release:</font> ' + this.params.sTitle));
            };
            if (("logoutWarningTS" in this.userPreference.data))
            {
                curTS = new Date().getTime();
                iDiff = ((this.userPreference.data.logoutWarningTS + (this.userPreference.data.logoutWarningDur * 1000)) - curTS);
                if (iDiff > 60000)
                {
                    (this.userPreference.data.logoutWarningDur = 60);
                    (this.userPreference.data.logoutWarningTS = curTS);
                    try
                    {
                        this.userPreference.flush();
                    }
                    catch(e:Error)
                    {
                        trace(("[Game] ERR userPreference flush: " + e.message));
                    };
                };
                if (iDiff > 1000)
                {
                    this.initLoginWarning();
                };
            };
        }

        public function onBtnDn(_arg_1:MouseEvent):void
        {
            var _local_2:String;
            _local_2 = ((this.params.test) ? "https://www.aq.com/gamedesignnotes/AQW-Spider-OMGClient-PatchNotess-8456" : "https://www.aq.com/gamedesignnotes/AQW-Spider-AQWClient2-PatchNotes-8484");
            navigateToURL(new URLRequest(_local_2), "_blank");
        }

        public function loadTitle():void
        {
            var _local_1:String;
            var _local_2:String;
            var _local_3:String;
            _local_1 = "Generic2.swf";
            _local_2 = "The Skyguard";
            _local_3 = "https://saerune.test/";
            if (this.params.sURL != null)
            {
                (_local_3 = this.params.sURL);
                (_local_1 = this.params.sBG);
                (_local_2 = this.params.sTitle);
            }
            else
            {
                (this.params.sURL = _local_3);
            };
            trace(((("[Load] LoadBG: sURL: " + _local_3) + " sBG: ") + _local_1));
            BGLoader.LoadBG(_local_3, this.mcLogin, _local_1, _local_2);
            (this.mcLogin.testClientAssets.visible = false);
            (this.mcLogin.testClientAssets.cVersion.text = ("Version " + this.cVersion));
            this.mcLogin.testClientAssets.dnBtn.addEventListener(MouseEvent.CLICK, this.onBtnDn, false, 0, true);
            (this.mcLogin.testClientAssets.banner.visible = (this.params.test as Boolean));
        }

        private function initLoginWarning():void
        {
            var _local_1:MovieClip;
            var _local_2:Number;
            var _local_3:Number;
            var _local_4:Number;
            _local_1 = (this.mcLogin.warning as MovieClip);
            (_local_1.visible = true);
            (_local_1.alpha = 100);
            (this.mcLogin.btnLogin.visible = false);
            (this.mcLogin.mcOr.visible = false);
            (this.mcLogin.btnFBLogin.visible = false);
            (this.mcLogin.mcForgotPassword.visible = false);
            (this.mcLogin.mcPassword.visible = false);
            _local_2 = new Date().getTime();
            _local_3 = this.userPreference.data.logoutWarningTS;
            _local_4 = this.userPreference.data.logoutWarningDur;
            (_local_1.n = Math.round((((_local_3 + (_local_4 * 1000)) - _local_2) / 1000)));
            (_local_1.ti.text = ((_local_1.s.split("$s")[0] + _local_1.n) + _local_1.s.split("$s")[1]));
            (_local_1.timer = new Timer(1000));
            _local_1.timer.addEventListener(TimerEvent.TIMER, this.loginWarningTimer, false, 0, true);
            _local_1.timer.start();
        }

        private function loginWarningTimer(_arg_1:TimerEvent):void
        {
            var _local_2:MovieClip;
            _local_2 = (this.mcLogin.warning as MovieClip);
            if (_local_2.n-- < 1)
            {
                (_local_2.visible = false);
                (_local_2.alpha = 0);
                (this.mcLogin.mcPassword.visible = true);
                (this.mcLogin.btnLogin.visible = true);
                (this.mcLogin.mcOr.visible = true);
                (this.mcLogin.btnFBLogin.visible = true);
                (this.mcLogin.mcForgotPassword.visible = true);
                _local_2.timer.removeEventListener(TimerEvent.TIMER, this.loginWarningTimer);
            }
            else
            {
                (_local_2.ti.text = ((_local_2.s.split("$s")[0] + _local_2.n) + _local_2.s.split("$s")[1]));
                _local_2.timer.reset();
                _local_2.timer.start();
            };
        }

        private function onFocusGuardRemoved(_arg_1:Event):void
        {
            var _local_2:InteractiveObject;
            var _local_3:DisplayObject;
            if (((this.focusGuardPending) || (stage == null)))
            {
                return;
            };
            _local_2 = stage.focus;
            if (_local_2 == null)
            {
                return;
            };
            _local_3 = (_arg_1.target as DisplayObject);
            if (_local_3 == null)
            {
                return;
            };
            if (((_local_3 == _local_2) || ((_local_3 is DisplayObjectContainer) && (DisplayObjectContainer(_local_3).contains(_local_2)))))
            {
                (this.focusGuardPending = true);
                stage.addEventListener(Event.ENTER_FRAME, this.onFocusGuardFrame, false, 0, true);
            };
        }

        private function onFocusGuardFrame(_arg_1:Event):void
        {
            var _local_2:InteractiveObject;
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(Event.ENTER_FRAME, this.onFocusGuardFrame);
            (this.focusGuardPending = false);
            _local_2 = stage.focus;
            if (((!(_local_2 == null)) && (_local_2.stage == null)))
            {
                (stage.focus = stage);
            };
        }

        private function onFocusGuardMouse(_arg_1:MouseEvent):void
        {
            var _local_2:InteractiveObject;
            if (stage == null)
            {
                return;
            };
            _local_2 = stage.focus;
            if (((!(_local_2 == null)) && (_local_2.stage == null)))
            {
                (stage.focus = stage);
            };
        }

        private function onStageLeave(_arg_1:Event):void
        {
            (stage.focus = null);
        }

        private function initInterface():*
        {
            var _local_1:int;
            var _local_2:*;
            this.updateCoreValues(this.coreValues);
            if (this.ctr_watermark != null)
            {
                (this.ctr_watermark.visible = false);
                (this.ctr_watermark.mouseEnabled = (this.ctr_watermark.mouseChildren = false));
            };
            if (this.ui == null)
            {
                trace("[UI] ERR initInterface: ui is null");
                return;
            };
            if (((((!(this.world == null)) && (this.world.parent == this)) && (this.ui.parent == this)) && (getChildIndex(this.world) > getChildIndex(this.ui))))
            {
                setChildIndex(this.world, getChildIndex(this.ui));
            };
            if (this.ui.mcFPS != null)
            {
                (this.ui.mcFPS.visible = false);
            };
            if (this.ui.mcRes != null)
            {
                (this.ui.mcRes.visible = false);
            };
            if (this.ui.mcPopup != null)
            {
                (this.ui.mcPopup.visible = false);
            };
            if (this.ui.mcPortrait != null)
            {
                (this.ui.mcPortrait.visible = false);
                if (this.ui.mcPortrait.iconBoostXP != null)
                {
                    (this.ui.mcPortrait.iconBoostXP.visible = false);
                };
                if (this.ui.mcPortrait.iconBoostG != null)
                {
                    (this.ui.mcPortrait.iconBoostG.visible = false);
                };
                if (this.ui.mcPortrait.iconBoostRep != null)
                {
                    (this.ui.mcPortrait.iconBoostRep.visible = false);
                };
                if (this.ui.mcPortrait.iconBoostCP != null)
                {
                    (this.ui.mcPortrait.iconBoostCP.visible = false);
                };
            };
            this.hidePortraitTarget();
            (this.ui.visible = false);
            if (this.ui.mcInterface != null)
            {
                if (((!(this.ui.mcInterface.mcXPBar == null)) && (!(this.ui.mcInterface.mcXPBar.mcXP == null))))
                {
                    (this.ui.mcInterface.mcXPBar.mcXP.scaleX = 0);
                };
                if (((!(this.ui.mcInterface.mcRepBar == null)) && (!(this.ui.mcInterface.mcRepBar.mcRep == null))))
                {
                    (this.ui.mcInterface.mcRepBar.mcRep.scaleX = 0);
                };
            };
            if (this.ui.mcUpdates != null)
            {
                if (this.ui.mcUpdates.uproto != null)
                {
                    (this.ui.mcUpdates.uproto.visible = false);
                    (this.ui.mcUpdates.uproto.y = -400);
                };
                (this.ui.mcUpdates.mouseChildren = (this.ui.mcUpdates.mouseEnabled = false));
            };
            this.hideMCPVPQueue();
            if (stage != null)
            {
                stage.removeEventListener(Event.MOUSE_LEAVE, this.onStageLeave);
                stage.removeEventListener(KeyboardEvent.KEY_UP, this.key_actBar);
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.key_StageGame);
            };
            if (this.ui.mcInterface != null)
            {
                if (this.ui.mcInterface.mcXPBar != null)
                {
                    this.ui.mcInterface.mcXPBar.removeEventListener(MouseEvent.MOUSE_OVER, this.xpBarMouseOver);
                    this.ui.mcInterface.mcXPBar.removeEventListener(MouseEvent.MOUSE_OUT, this.xpBarMouseOut);
                };
                if (this.ui.mcInterface.mcRepBar != null)
                {
                    this.ui.mcInterface.mcRepBar.removeEventListener(MouseEvent.MOUSE_OVER, this.onRepBarMouseOver);
                    this.ui.mcInterface.mcRepBar.removeEventListener(MouseEvent.MOUSE_OUT, this.onRepBarMouseOut);
                };
            };
            if (this.ui.mcPortraitTarget != null)
            {
                this.ui.mcPortraitTarget.removeEventListener(MouseEvent.CLICK, this.portraitClick);
            };
            if (this.ui.mcPortrait != null)
            {
                this.ui.mcPortrait.removeEventListener(MouseEvent.CLICK, this.portraitClick);
                if (this.ui.mcPortrait.iconBoostXP != null)
                {
                    this.ui.mcPortrait.iconBoostXP.removeEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostXPOver);
                    this.ui.mcPortrait.iconBoostXP.removeEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut);
                };
                if (this.ui.mcPortrait.iconBoostG != null)
                {
                    this.ui.mcPortrait.iconBoostG.removeEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostGoldOver);
                    this.ui.mcPortrait.iconBoostG.removeEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut);
                };
                if (this.ui.mcPortrait.iconBoostRep != null)
                {
                    this.ui.mcPortrait.iconBoostRep.removeEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostRepOver);
                    this.ui.mcPortrait.iconBoostRep.removeEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut);
                };
                if (this.ui.mcPortrait.iconBoostCP != null)
                {
                    this.ui.mcPortrait.iconBoostCP.removeEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostCPOver);
                    this.ui.mcPortrait.iconBoostCP.removeEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut);
                };
            };
            if (this.ui.btnTargetPortraitClose != null)
            {
                this.ui.btnTargetPortraitClose.removeEventListener(MouseEvent.CLICK, this.onTargetPortraitCloseClick);
            };
            if (this.ui.btnMonster != null)
            {
                this.ui.btnMonster.removeEventListener(MouseEvent.CLICK, this.onBtnMonsterClick);
            };
            if (this.ui.mcPVPQueue != null)
            {
                this.ui.mcPVPQueue.removeEventListener(MouseEvent.CLICK, this.onMCPVPQueueClick);
            };
            if (((!(this.ui.mcInterface == null)) && (!(this.ui.mcInterface.tl == null))))
            {
                (this.ui.mcInterface.tl.mouseEnabled = false);
            };
            if (this.chatF != null)
            {
                this.chatF.init();
            };
            if (stage != null)
            {
                stage.addEventListener(Event.MOUSE_LEAVE, this.onStageLeave, false, 0, true);
                stage.addEventListener(KeyboardEvent.KEY_UP, this.key_actBar, false, 0, true);
                Mobile.init(this);
                MoveInput.init(this);
                GamePad.init(this);
                stage.addEventListener(Event.REMOVED, this.onFocusGuardRemoved, true, 0, true);
                stage.addEventListener(MouseEvent.MOUSE_DOWN, this.onFocusGuardMouse, true, 0, true);
            };
            if (this.ui.mcInterface != null)
            {
                if (this.ui.mcInterface.mcXPBar != null)
                {
                    if (this.ui.mcInterface.mcXPBar.strXP != null)
                    {
                        (this.ui.mcInterface.mcXPBar.strXP.visible = false);
                    };
                    this.ui.mcInterface.mcXPBar.addEventListener(MouseEvent.MOUSE_OVER, this.xpBarMouseOver, false, 0, true);
                    this.ui.mcInterface.mcXPBar.addEventListener(MouseEvent.MOUSE_OUT, this.xpBarMouseOut, false, 0, true);
                };
                if (this.ui.mcInterface.mcRepBar != null)
                {
                    if (this.ui.mcInterface.mcRepBar.strRep != null)
                    {
                        (this.ui.mcInterface.mcRepBar.strRep.visible = false);
                    };
                    this.ui.mcInterface.mcRepBar.addEventListener(MouseEvent.MOUSE_OVER, this.onRepBarMouseOver, false, 0, true);
                    this.ui.mcInterface.mcRepBar.addEventListener(MouseEvent.MOUSE_OUT, this.onRepBarMouseOut, false, 0, true);
                };
            };
            if (this.ui.mcPortraitTarget != null)
            {
                this.ui.mcPortraitTarget.addEventListener(MouseEvent.CLICK, this.portraitClick, false, 0, true);
            };
            if (this.ui.mcPortrait != null)
            {
                this.ui.mcPortrait.addEventListener(MouseEvent.CLICK, this.portraitClick, false, 0, true);
                if (this.ui.mcPortrait.iconBoostXP != null)
                {
                    this.ui.mcPortrait.iconBoostXP.addEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostXPOver, false, 0, true);
                    this.ui.mcPortrait.iconBoostXP.addEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut, false, 0, true);
                };
                if (this.ui.mcPortrait.iconBoostG != null)
                {
                    this.ui.mcPortrait.iconBoostG.addEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostGoldOver, false, 0, true);
                    this.ui.mcPortrait.iconBoostG.addEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut, false, 0, true);
                };
                if (this.ui.mcPortrait.iconBoostRep != null)
                {
                    this.ui.mcPortrait.iconBoostRep.addEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostRepOver, false, 0, true);
                    this.ui.mcPortrait.iconBoostRep.addEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut, false, 0, true);
                };
                if (this.ui.mcPortrait.iconBoostCP != null)
                {
                    this.ui.mcPortrait.iconBoostCP.addEventListener(MouseEvent.MOUSE_OVER, this.oniconBoostCPOver, false, 0, true);
                    this.ui.mcPortrait.iconBoostCP.addEventListener(MouseEvent.MOUSE_OUT, this.oniconBoostOut, false, 0, true);
                };
            };
            if (this.ui.btnTargetPortraitClose != null)
            {
                this.ui.btnTargetPortraitClose.addEventListener(MouseEvent.CLICK, this.onTargetPortraitCloseClick, false, 0, true);
            };
            if (this.ui.btnMonster != null)
            {
                this.ui.btnMonster.addEventListener(MouseEvent.CLICK, this.onBtnMonsterClick, false, 0, true);
            };
            if (this.ui.mcPVPQueue != null)
            {
                this.ui.mcPVPQueue.addEventListener(MouseEvent.CLICK, this.onMCPVPQueueClick, false, 0, true);
            };
            if (this.ui.iconQuest != null)
            {
                (this.ui.iconQuest.visible = false);
                (this.ui.iconQuest.buttonMode = true);
                this.ui.iconQuest.addEventListener(MouseEvent.CLICK, this.oniconQuestClick, false, 0, true);
            };
            if (this.ui.mcInterface != null)
            {
                if (this.ui.mcInterface.tl != null)
                {
                    (this.ui.mcInterface.tl.mouseEnabled = false);
                };
                if (this.ui.mcInterface.areaList != null)
                {
                    (this.ui.mcInterface.areaList.mouseEnabled = false);
                    if (this.ui.mcInterface.areaList.title != null)
                    {
                        (this.ui.mcInterface.areaList.title.mouseEnabled = false);
                        if (this.ui.mcInterface.areaList.title.bMinMax != null)
                        {
                            this.ui.mcInterface.areaList.title.bMinMax.addEventListener(MouseEvent.CLICK, this.areaListClick, false, 0, true);
                        };
                    };
                };
            };
            if (this.litePreference.data.bCustomDrops)
            {
                if (this.cDropsUI)
                {
                    this.cDropsUI.cleanup();
                };
                (this.cDropsUI = new customDrops(this));
            };
            if (this.litePreference.data.bDebugger)
            {
                if (this.cMenuUI)
                {
                    this.cMenuUI.cleanup();
                };
                (this.cMenuUI = new cellMenu(this));
                if (this.pLoggerUI)
                {
                    this.pLoggerUI.cleanup();
                };
                if (this.litePreference.data.dOptions["debugPacket"])
                {
                    (this.pLoggerUI = new packetlogger(this));
                };
            };
            if (this.pAurasUI)
            {
                this.pAurasUI.cleanup();
            };
            if (this.tAurasUI)
            {
                this.tAurasUI.cleanup();
            };
            (this.pAurasUI = null);
            (this.tAurasUI = null);
            if (this.litePreference.data.bAuras)
            {
                (this.pAurasUI = new playerAuras(this));
                (this.tAurasUI = new targetAuras(this));
            };
            if (this.partyDrag)
            {
                this.partyDrag.detach();
            };
            (this.partyDrag = ((this.ui.mcPartyFrame != null) ? new HudDrag(this.ui.mcPartyFrame, this, "posParty", {
    "backdrop":true,
    "caption":"YOUR PARTY",
    "measure":this.partyBounds,
    "bottom":488
}) : null));
            if (this.intChatMode)
            {
                (this.ui.mcInterface.bMinMax.visible = false);
                (this.ui.mcInterface.bShortTall.visible = false);
                (this.ui.mcInterface.bCannedChat.visible = false);
                (this.ui.mcInterface.tt.visible = false);
                (this.ui.mcInterface.tebg.visible = false);
                (this.ui.mcInterface.bsend.visible = false);
                (this.ui.nc.visible = true);
                (this.ui.mcInterface.ncModeChat.visible = true);
                (this.ui.mcInterface.ncCannedChat.visible = true);
                (this.ui.mcInterface.ncHistory.visible = true);
                (this.ui.mcInterface.ncTxtBG.visible = true);
                (this.ui.mcInterface.ncPrefix.visible = true);
                (this.ui.mcInterface.ncText.visible = true);
                (this.ui.mcInterface.ncSendText.visible = true);
            }
            else
            {
                (this.ui.mcInterface.bMinMax.visible = true);
                (this.ui.mcInterface.bShortTall.visible = true);
                (this.ui.mcInterface.bCannedChat.visible = true);
                (this.ui.mcInterface.tt.visible = true);
                (this.ui.mcInterface.tebg.visible = true);
                (this.ui.mcInterface.bsend.visible = true);
                (this.ui.nc.visible = false);
                (this.ui.mcInterface.ncModeChat.visible = false);
                (this.ui.mcInterface.ncCannedChat.visible = false);
                (this.ui.mcInterface.ncHistory.visible = false);
                (this.ui.mcInterface.ncTxtBG.visible = false);
                (this.ui.mcInterface.ncPrefix.visible = false);
                (this.ui.mcInterface.ncText.visible = false);
                (this.ui.mcInterface.ncSendText.visible = false);
            };
            (this.keyDict = this.getKeyboardDict());
            _local_1 = 0;
            while (_local_1 < 6)
            {
                _local_2 = this.ui.mcInterface.getChildByName(("keyA" + _local_1));
                if (_local_1 == 0)
                {
                    (_local_2.text = ((this.litePreference.data.keys["Auto Attack"]) ? this.keyDict[this.litePreference.data.keys["Auto Attack"]] : " "));
                }
                else
                {
                    (_local_2.text = ((this.litePreference.data.keys[("Skill " + _local_1)]) ? this.keyDict[this.litePreference.data.keys[("Skill " + _local_1)]] : " "));
                };
                (_local_2.mouseEnabled = false);
                _local_1++;
            };
            if ((((!(this.world == null)) && (!(this.world.myAvatar == null))) && (!(this.world.myAvatar.objData == null))))
            {
                this.updateXPBar();
                this.updateRepBar();
                this.setGoldDisplay(this.world.myAvatar.objData.intGold);
            };
        }

        public function traceHack(_arg_1:String):void
        {
            this.chatF.pushMsg("server", _arg_1, "SERVER", "", 0);
        }

        private function onUserFocus(_arg_1:FocusEvent):*
        {
            if (this.mcLogin.ni.text == "click here")
            {
                (this.mcLogin.ni.text = "");
            };
        }

        private function loadUserPreference():*
        {
            if (this.userPreference.data.bitCheckedUsername)
            {
                (this.mcLogin.ni.text = ((this.TempLoginName != "") ? this.TempLoginName : this.userPreference.data.strUsername));
                (this.mcLogin.chkUserName.bitChecked = true);
            };
            if (this.userPreference.data.bitCheckedPassword)
            {
                (this.mcLogin.pi.text = ((this.TempLoginPass != "") ? this.TempLoginPass : this.userPreference.data.strPassword));
                (this.mcLogin.chkPassword.bitChecked = true);
            };
            (this.mcLogin.chkUserName.checkmark.visible = this.mcLogin.chkUserName.bitChecked);
            (this.mcLogin.chkPassword.checkmark.visible = this.mcLogin.chkPassword.bitChecked);
        }

        private function saveUserPreference():*
        {
            (this.userPreference.data.bitCheckedUsername = this.mcLogin.chkUserName.bitChecked);
            (this.userPreference.data.bitCheckedPassword = this.mcLogin.chkPassword.bitChecked);
            if (this.mcLogin.chkUserName.bitChecked)
            {
                (this.userPreference.data.strUsername = this.mcLogin.ni.text);
            }
            else
            {
                (this.userPreference.data.strUsername = "");
            };
            if (this.mcLogin.chkPassword.bitChecked)
            {
                (this.userPreference.data.strPassword = this.mcLogin.pi.text);
            }
            else
            {
                (this.userPreference.data.strPassword = "");
            };
            try
            {
                this.userPreference.flush();
            }
            catch(e:Error)
            {
                trace(("[Game] ERR saveUserPreference: flush: " + e.message));
            };
        }

        private function onCreateNewAccount(_arg_1:MouseEvent):void
        {
            this.mixer.playSound("Click");
            gotoAndPlay("Account");
        }

        private function onForgotPassword(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://account.aq.com/Login/Forgot"));
        }

        private function onManageClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://account.aq.com/"));
        }

        private function onAccountRecovery(_arg_1:MouseEvent):void
        {
            this.mixer.playSound("Click");
            navigateToURL(new URLRequest("https://www.aq.com/help/aw-account-recovery.asp"));
        }

        private function onLoginClick(_arg_1:MouseEvent):void
        {
            if ((("btnLogin" in this.mcLogin) && (this.mcLogin.btnLogin.visible)))
            {
                if (((!(this.mcLogin.ni.text == "")) && (!(this.mcLogin.pi.text == ""))))
                {
                    try
                    {
                        this.saveUserPreference();
                    }
                    catch(e)
                    {
                    };
                    if (FacebookConnect.isLoggedIn)
                    {
                        FacebookConnect.Logout();
                    };
                    this.login(this.mcLogin.ni.text.toLowerCase(), this.mcLogin.pi.text);
                };
            };
        }

        public function CallFBConnect(_arg_1:Function):void
        {
            this.addEventListener(FacebookConnectEvent.ONCONNECT, this.FBLoginCreate);
            (this.FBConnectCallback = _arg_1);
            FacebookConnect.RequestFBConnect();
        }

        public function GetFBMe():Object
        {
            return (FacebookConnect.Me);
        }

        public function isFBLoggedIn():Boolean
        {
            return (FacebookConnect.isLoggedIn);
        }

        public function FBIP():String
        {
            return (FacebookConnect.IPAddr);
        }

        public function GetFBToken():String
        {
            return (FacebookConnect.AccessToken);
        }

        private function onFBLoginClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://account.aq.com/login/facebookinfo"), "_blank");
        }

        public function FBLogin(_arg_1:FacebookConnectEvent):void
        {
            var _local_2:Number;
            var _local_3:URLRequest;
            var _local_4:URLVariables;
            var _local_5:URLLoader;
            this.removeEventListener(FacebookConnectEvent.ONCONNECT, this.FBLogin);
            if (_arg_1.params.success)
            {
                (this.params.FBID = FacebookConnect.Me.id);
                (this.params.token = FacebookConnect.AccessToken);
                _local_2 = this.rn.rand();
                this.mcConnDetail.showConn("Loading Server List...");
                _local_3 = new URLRequest(this.params.loginURL);
                _local_4 = new URLVariables();
                (_local_4.fbid = FacebookConnect.Me.id);
                (_local_4.fbtoken = FacebookConnect.AccessToken);
                (FacebookConnect.isLoggedIn = true);
                (_local_3.data = _local_4);
                (_local_3.method = URLRequestMethod.POST);
                _local_5 = new URLLoader();
                _local_5.addEventListener(Event.COMPLETE, this.onLoginComplete);
                _local_5.load(_local_3);
            }
            else
            {
                this.mcConnDetail.showError(_arg_1.params.message);
            };
        }

        public function FBLoginCreate(fbevt:FacebookConnectEvent):void
        {
            this.removeEventListener(FacebookConnectEvent.ONCONNECT, this.FBLoginCreate);
            if (this.FBConnectCallback != null)
            {
                try
                {
                    this.FBConnectCallback();
                }
                catch(e:Error)
                {
                    trace(("[Game] ERR FBConnectCallback: " + e.message));
                };
            };
            (this.FBConnectCallback = null);
        }

        public function getFBUser():void
        {
            if (ISWEB)
            {
                this.extCall.getFBUser();
            };
        }

        public function login(strUsername:String, strPassword:String):*
        {
            var rand:Number;
            var url:String;
            var request:URLRequest;
            var variables:URLVariables;
            var arrAllowLocal:Array = new Array("zhoom", "ztest00", "ztest01", "ztest02", "iterator", "zdhz", "yorumi");
            this.mcConnDetail.showConn("Authenticating Account Info...");
            (loginInfo.strUsername = strUsername);
            (loginInfo.strPassword = strPassword);
            rand = this.rn.rand();
            url = ("cf-userlogin.asp?ran=" + rand);
            (url = ((this.params.loginURL + "?ran=") + rand));
            trace(("[Game] LoginURL: " + url));
            request = new URLRequest(url);
            variables = new URLVariables();
            (variables.user = strUsername);
            (variables.pass = strPassword);
            (variables.option = ((ISWEB) ? "0" : "1"));
            if (this.checkPasswordStrength(strPassword) < 18)
            {
                (this.bPassword = false);
            };
            if (this.params.strSourceID == "FACEBOOK")
            {
                (variables.strSourceID = this.params.strSourceID);
                (variables.fbid = this.params.FBID);
                (variables.fbtoken = this.params.token);
            }
            else
            {
                if (this.params.strSourceID == "TAGGED")
                {
                    (variables.strSourceID = this.params.strSourceID);
                    (variables.SrcUserID = this.params.SrcUserID);
                    (variables.token = this.params.token);
                };
            };
            (request.data = variables);
            (request.method = URLRequestMethod.POST);
            this.loginLoader.removeEventListener(Event.COMPLETE, this.onLoginComplete);
            this.loginLoader.addEventListener(Event.COMPLETE, this.onLoginComplete);
            this.loginLoader.addEventListener(IOErrorEvent.IO_ERROR, this.onLoginError, false, 0, true);
            try
            {
                this.loginLoader.load(request);
            }
            catch(error:Error)
            {
                trace(("[Game] ERR login: unable to load URL: " + error.message));
            };
        }

        public function onLoginError(_arg_1:Event):void
        {
            trace(("[Game] ERR onLoginError: " + _arg_1));
        }

        public function onLoginComplete(event:Event):void
        {
            var _obj:Object;
            trace("[Game] LoginComplete");
            try
            {
                _obj = JSON.parse(event.target.data);
                if (_obj.login)
                {
                    (objLogin = _obj.login);
                    (objLogin.servers = _obj.servers);
                    (this.playerPollData = _obj.polldata);
                }
                else
                {
                    (objLogin = _obj);
                };
                this.loginLoader.removeEventListener(Event.COMPLETE, this.onLoginComplete);
                if (objLogin.bSuccess == 1)
                {
                    try
                    {
                        (loginInfo.strUsername = objLogin.unm.toLowerCase());
                    }
                    catch(e)
                    {
                        trace("[Game] ERR LoginComplete: loginInfo.strUsername null");
                    };
                    if (loginInfo.strUsername != null)
                    {
                        if (((((loginInfo.strUsername.toLowerCase() == "iterator") || (loginInfo.strUsername.toLowerCase() == "iterator2")) || (loginInfo.strUsername.toLowerCase() == "iterator3")) || (loginInfo.strUsername.toLowerCase() == "iterator4")))
                        {
                            (this.serialCmdMode = true);
                        }
                        else
                        {
                            (this.serialCmdMode = false);
                        };
                    }
                    else
                    {
                        (this.serialCmdMode = false);
                    };
                    if (objLogin.FBID != null)
                    {
                        if (FacebookConnect.Me == null)
                        {
                            (FacebookConnect.Me = new Object());
                        };
                        (FacebookConnect.Me.id = objLogin.FBID);
                        if (objLogin.FBName != null)
                        {
                            (FacebookConnect.Me.name = objLogin.FBName);
                        };
                    };
                    if (this.fbL != null)
                    {
                        this.fbL.destroy();
                    };
                    if (ISWEB)
                    {
                        this.extCall.getFBUser();
                    };
                    this.mcConnDetail.hideConn();
                    (loginInfo.strToken = objLogin.sToken);
                    (this.sToken = loginInfo.strToken);
                    (strToken = loginInfo.strToken);
                    if (ISWEB)
                    {
                        this.extCall.setToken(loginInfo);
                    };
                    if (this.serialCmdMode)
                    {
                        (this.mcLogin.testClientAssets.visible = false);
                        this.mcLogin.gotoAndStop("Iterator");
                    }
                    else
                    {
                        this.mcLogin.gotoAndStop("Servers");
                    };
                }
                else
                {
                    if (objLogin.sMsg.indexOf("Facebook") > -1)
                    {
                        this.mcConnDetail.hideConn();
                        (this.fbL = new fbLinkWindow(this.mcLogin.fbConnect, (this as MovieClip)));
                        (this.mcLogin.fbConnect.visible = true);
                    }
                    else
                    {
                        this.mcConnDetail.showError(objLogin.sMsg);
                    };
                };
            }
            catch(e)
            {
                trace(("[Game] ERR LoginComplete: " + e));
            };
            this.resetsOnNewSession();
        }

        public function resetsOnNewSession():void
        {
            if (this.extCall == null)
            {
                this.init();
            };
            if (((this.litePreference.data.bDebugger) && (objLogin.iAccess < 30)))
            {
                optionHandler.cmd(MovieClip(this), "@ Debugger");
            };
        }

        public function deepCopy(_arg_1:*, _arg_2:*):void
        {
            var _local_3:*;
            for (var _local_6:* in _arg_2)
            {
                _local_3 = _local_6;
                _local_6;
                if (typeof((_arg_2 as Object)[_local_3]) == "object")
                {
                    ((_arg_1 as Object)[_local_3] = new Object());
                    this.deepCopy((_arg_1 as Object)[_local_3], (_arg_2 as Object)[_local_3]);
                }
                else
                {
                    if ((_arg_2 as Object)[_local_3])
                    {
                        ((_arg_1 as Object)[_local_3] = (_arg_2 as Object)[_local_3]);
                    };
                };
            };
        }

        public function deepCopyArr(_arg_1:*, _arg_2:*):void
        {
            var _local_3:*;
            for each (var _local_6:* in _arg_2)
            {
                _local_3 = _local_6;
                _local_6;
                _arg_1.push(_local_3);
            };
        }

        public function saveChar():void
        {
            var _local_1:Object;
            var _local_2:int;
            var _local_3:*;
            var _local_4:Object;
            if ((((this.characters == null) || (FacebookConnect.isLoggedIn)) || (!(this.litePreference.data.bCharSelect))))
            {
                return;
            };
            _local_1 = new Object();
            (_local_1["strGender"] = this.world.myAvatar.objData.strGender);
            (_local_1["strHairFilename"] = this.world.myAvatar.objData.strHairFilename);
            (_local_1["strHairName"] = this.world.myAvatar.objData.strHairName);
            (_local_1["eqp"] = {});
            this.deepCopy(_local_1["eqp"], this.world.myAvatar.objData.eqp);
            (_local_1["intGold"] = this.world.myAvatar.objData.intGold);
            (_local_1["intCoins"] = this.world.myAvatar.objData.intCoins);
            (_local_1["strClassName"] = this.world.myAvatar.objData.strClassName);
            (_local_1["iCP"] = this.world.myAvatar.objData.iCP);
            (_local_1["intLevel"] = this.world.myAvatar.objData.intLevel);
            (_local_1["strUsername"] = this.world.myAvatar.objData.strUsername);
            (_local_1["intAccessLevel"] = this.world.myAvatar.objData.intAccessLevel);
            (_local_1["iUpgDays"] = this.world.myAvatar.objData.iUpgDays);
            (_local_1["intColorSkin"] = this.world.myAvatar.objData.intColorSkin);
            (_local_1["intColorHair"] = this.world.myAvatar.objData.intColorHair);
            (_local_1["intColorEye"] = this.world.myAvatar.objData.intColorEye);
            (_local_1["intColorBase"] = this.world.myAvatar.objData.intColorBase);
            (_local_1["intColorTrim"] = this.world.myAvatar.objData.intColorTrim);
            (_local_1["intColorAccessory"] = this.world.myAvatar.objData.intColorAccessory);
            if (this.world.myAvatar.objData.guild != null)
            {
                (_local_1["guild"] = {});
                (_local_1["guild"]["Name"] = this.world.myAvatar.objData.guild.Name);
            };
            (_local_1["showHelm"] = this.world.myAvatar.dataLeaf.showHelm);
            (_local_1["showCloak"] = this.world.myAvatar.dataLeaf.showCloak);
            if (((this.characters.data.users) && (this.characters.data.users[this.world.myAvatar.pnm.toLowerCase()])))
            {
                ((this.characters.data.users[this.world.myAvatar.pnm.toLowerCase()] as Object).data = _local_1);
                ((this.characters.data.users[this.world.myAvatar.pnm.toLowerCase()] as Object).server = this.objServerInfo.sName);
            }
            else
            {
                _local_2 = 0;
                for (var _local_7:* in this.characters.data.users)
                {
                    _local_3 = _local_7;
                    _local_7;
                    _local_2++;
                };
                if (_local_2 >= 5)
                {
                    return;
                };
                ((loginInfo as Object).bAsk = false);
                _local_4 = new Object();
                this.deepCopy(_local_4, loginInfo);
                (this.characters.data.users[this.world.myAvatar.pnm.toLowerCase()] = {
                    "index":-1,
                    "data":_local_1,
                    "server":this.objServerInfo.sName,
                    "loginInfo":_local_4
                });
            };
            this.characters.flush();
        }

        public function charCount():int
        {
            var _local_1:int;
            var _local_2:*;
            if (this.characters == null)
            {
                return (0);
            };
            if (!this.characters.data.users)
            {
                (this.characters.data.users = new Object());
                (this.characters.data.retro = true);
                this.characters.flush();
                return (0);
            };
            _local_1 = 0;
            for (var _local_5:* in this.characters.data.users)
            {
                _local_2 = _local_5;
                _local_5;
                _local_1++;
            };
            return (_local_1);
        }

        public function retroLowercase():void
        {
            var _local_1:Boolean;
            var _local_2:*;
            var _local_3:int;
            if (this.charCount() == 0)
            {
                return;
            };
            if (this.characters.data.retro)
            {
                return;
            };
            trace("[Game] retroLowercase: migrating saved char names");
            _local_1 = false;
            for (var _local_6:* in this.characters.data.users)
            {
                _local_2 = _local_6;
                _local_6;
                _local_3 = 0;
                while (_local_3 < _local_2.length)
                {
                    if (_local_2.charAt(_local_3) != _local_2.charAt(_local_3).toLowerCase())
                    {
                        (_local_1 = true);
                        break;
                    };
                    _local_3++;
                };
                if (_local_1) break;
            };
            if (_local_1)
            {
                this.resetChars();
            }
            else
            {
                (this.characters.data.retro = true);
            };
        }

        public function resetChars():void
        {
            if (this.characters == null)
            {
                return;
            };
            (this.characters.data.users = null);
            delete this.characters.data.users;
            this.characters.flush();
        }

        private function loadExternalAssets():void
        {
            var _local_1:String;
            var _local_2:*;
            trace("[Load] loadExternalAssets");
            this.mcConnDetail.showConn("Initializing Client...");
            (this.assetsLoader = new AirLoader());
            _local_1 = ((((!(this.world == null)) && (!(this.world.objInfo == null))) && (!(this.world.objInfo["sAssets"] == null))) ? String(this.world.objInfo["sAssets"]) : "Assets_20260702.swf");
            (this.pendingAssetsFile = _local_1);
            _local_2 = new URLRequest(vurl(((serverFilePath + "interface/Assets/") + _local_1)));
            this.assetsLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, this.assetsLoaderCallback, false, 0, true);
            this.assetsLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.assetsLoaderErrorHandler, false, 0, true);
            this.assetsLoader.load(_local_2, this.assetsContext);
        }

        private function assetsLoaderCallback(_arg_1:Event):void
        {
            var _local_2:LoaderInfo;
            trace("[Load] external assets loaded");
            _local_2 = (_arg_1.currentTarget as LoaderInfo);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.assetsLoaderCallback);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.assetsLoaderErrorHandler);
            };
            (this.assetsLoader = null);
            (ASSETS_READY = this.pendingAssetsFile);
            this.resumeOnLoginResponse();
        }

        private function resumeOnLoginResponse():void
        {
            var _local_1:int;
            this.mcConnDetail.showConn("Joining Lobby..");
            this.sfc.sendXtMessage("zm", "firstJoin", [], "str", 1);
            if (this.chatF.ignoreList.data.users.length > 0)
            {
                _local_1 = 0;
                while (_local_1 < this.chatF.ignoreList.data.users.length)
                {
                    if (this.chatF.ignoreList.data.users[_local_1].toLowerCase() == loginInfo.strUsername.toLowerCase())
                    {
                        this.chatF.ignoreList.data.users.splice(_local_1, 1);
                        break;
                    };
                    _local_1++;
                };
                this.sfc.sendXtMessage("zm", "cmd", ["ignoreList", this.chatF.ignoreList.data.users], "str", 1);
            }
            else
            {
                this.sfc.sendXtMessage("zm", "cmd", ["ignoreList", "$clearAll"], "str", 1);
            };
        }

        private function assetsLoaderErrorHandler(_arg_1:IOErrorEvent):void
        {
            var _local_2:LoaderInfo;
            _local_2 = (_arg_1.currentTarget as LoaderInfo);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.assetsLoaderCallback);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.assetsLoaderErrorHandler);
            };
            (this.assetsLoader = null);
            trace(("[Load] ERR external assets failed: " + _arg_1.text));
            this.mcConnDetail.showError("Client Initialization Failed!");
        }

        public function connectTo(_arg_1:String, _arg_2:int=5588):*
        {
            trace(("[Game] connectTo: " + _arg_1));
            (serverIP = _arg_1);
            this.mixer.playSound("ClickBig");
            this.mcConnDetail.showConn("Connecting to game server...");
            if (this.sfc.isConnected)
            {
                this.sfc.disconnect();
            };
            this.sfc.connect(_arg_1, _arg_2);
            gotoAndPlay("Game");
        }

        public function displayCharPage(_arg_1:String):void
        {
            var _local_2:*;
            _local_2 = new _local_2(this, _arg_1);
            this.ui.addChild(_local_2);
        }

        public function togglePolls():void
        {
            this.requestInterface("polls/pollingsystem.swf", "pollingSystem");
        }

        public function requestInterface(_arg_1:String, _arg_2:String):void
        {
            this.removeDeadInterfaces();
            this.interfaceQueue.push({
                "nam":_arg_2,
                "intrf":_arg_1
            });
            if (this.interfaceQueue.length == 1)
            {
                this.checkInterfaceQueue();
            };
        }

        public function checkInterfaceQueue():void
        {
            var _local_1:Loader;
            if (this.interfaceQueue.length < 1)
            {
                return;
            };
            (this.visualLoader = new mcLoader());
            (this.visualLoader.x = 400);
            (this.visualLoader.y = 211);
            this.addChild(this.visualLoader);
            _local_1 = new AirLoader();
            _local_1.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onInterfaceComplete, false, 0, true);
            _local_1.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS, this.onInterfaceProgress, false, 0, true);
            _local_1.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onInterfaceError, false, 0, true);
            _local_1.load(new URLRequest(vurl(((this.getFilePath() + "interface/") + this.interfaceQueue[0].intrf))), new LoaderContext(false, AirLoader.trust(new ApplicationDomain(ApplicationDomain.currentDomain))));
        }

        public function onInterfaceComplete(_arg_1:Event):void
        {
            var _local_2:LoaderInfo;
            var _local_3:*;
            var _local_4:*;
            _local_2 = (_arg_1.currentTarget as LoaderInfo);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.onInterfaceComplete);
                _local_2.removeEventListener(ProgressEvent.PROGRESS, this.onInterfaceProgress);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.onInterfaceError);
            };
            _local_3 = new MovieClip();
            _local_3.addChild(_arg_1.currentTarget.content);
            (_local_3.name = this.interfaceQueue[0].nam);
            _local_4 = this.addChild(_local_3);
            if (this.interfaceRef.hasOwnProperty(this.interfaceQueue[0].nam))
            {
                if (this.interfaceRef[this.interfaceQueue[0].nam])
                {
                    if (this.interfaceRef[this.interfaceQueue[0].nam].parent)
                    {
                        MovieClip(this.interfaceRef[this.interfaceQueue[0].nam].parent).removeChild(this.interfaceRef[this.interfaceQueue[0].nam]);
                    };
                };
            };
            (this.interfaceRef[this.interfaceQueue[0].nam] = _local_4);
            this.interfaceQueue.shift();
            this.checkInterfaceQueue();
            this.setChildIndex(this.MsgBox, (numChildren - 1));
            if (_local_3.name == "pony_engine")
            {
                this.world.myAvatar.swapMorphs(true);
            };
        }

        public function cleanupInterfaces():void
        {
            var _local_1:*;
            for each (var _local_4:* in this.interfaceRef)
            {
                _local_1 = _local_4;
                _local_4;
                if (_local_1)
                {
                    if (_local_1.parent)
                    {
                        MovieClip(_local_1.parent).removeChild(_local_1);
                    };
                };
            };
            (this.interfaceRef = new Object());
        }

        public function mailStart():void
        {
            this.mailStop();
            (this.mailHub = new MailHub(this));
            this.mailHub.start();
            Mobile.hudStart();
            this.mailHub.placeHud();
        }

        public function mailStop():void
        {
            try
            {
                Mobile.hudStop();
            }
            catch(e:Error)
            {
            };
            if (this.mailHub != null)
            {
                try
                {
                    this.mailHub.destroy();
                }
                catch(e:Error)
                {
                };
                (this.mailHub = null);
            };
        }

        public function removeDeadInterfaces():void
        {
            var _local_1:String;
            var _local_2:Array;
            var _local_3:*;
            _local_2 = [];
            for (var _local_6:* in this.interfaceRef)
            {
                _local_1 = _local_6;
                _local_6;
                _local_3 = this.interfaceRef[_local_1];
                if (_local_3)
                {
                    if (!_local_3.parent)
                    {
                        _local_2.push(_local_1);
                    };
                };
            };
            for each (_local_6 in _local_2)
            {
                _local_1 = _local_6;
                _local_6;
                delete this.interfaceRef[_local_1];
            };
        }

        public function getInterface(_arg_1:String):*
        {
            var _local_2:*;
            _local_2 = this.interfaceRef[_arg_1];
            if (_local_2)
            {
                if (!_local_2.parent)
                {
                    delete this.interfaceRef[_arg_1];
                }
                else
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function onInterfaceProgress(_arg_1:ProgressEvent):void
        {
            var _local_2:int;
            (this.interfaceLoaded = _arg_1.bytesLoaded);
            (this.interfaceTotal = _arg_1.bytesTotal);
            _local_2 = int(((this.interfaceLoaded / this.interfaceTotal) * 100));
            var _local_3:Number = (this.interfaceLoaded / this.interfaceTotal);
            (this.visualLoader.mcPct.text = (_local_2 + "%"));
            if (this.interfaceLoaded >= this.interfaceTotal)
            {
                this.visualLoader.parent.removeChild(this.visualLoader);
                (this.visualLoader = null);
            };
        }

        public function onInterfaceError(_arg_1:IOErrorEvent):void
        {
            var _local_2:LoaderInfo;
            _local_2 = (_arg_1.currentTarget as LoaderInfo);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.onInterfaceComplete);
                _local_2.removeEventListener(ProgressEvent.PROGRESS, this.onInterfaceProgress);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.onInterfaceError);
            };
            trace(("[Load] ERR interface load failed: " + _arg_1.text));
        }

        public function requestAPI(_arg_1:String, _arg_2:*, _arg_3:*, _arg_4:*, _arg_5:Boolean=false):void
        {
            var _local_6:URLLoader;
            var _local_7:Array;
            var _local_8:URLVariables;
            var _local_9:URLRequest;
            var _local_10:*;
            _local_6 = new URLLoader();
            _local_6.addEventListener(Event.COMPLETE, _arg_3, false, 0, true);
            _local_6.addEventListener(IOErrorEvent.IO_ERROR, _arg_4, false, 0, true);
            _local_7 = [new URLRequestHeader("ccid", this.world.myAvatar.objData.CharID), new URLRequestHeader("token", loginInfo.strToken)];
            _local_8 = new URLVariables();
            if (_arg_2 != null)
            {
                for (var _local_13:* in _arg_2)
                {
                    _local_10 = _local_13;
                    _local_13;
                    (_local_8[_local_10] = ((_local_10 == "layout") ? JSON.stringify(_arg_2[_local_10]) : _arg_2[_local_10]));
                };
            };
            _local_9 = new URLRequest((((serverGamePath + "api/char/") + _arg_1) + ((_arg_5) ? ("?v=" + Math.random()) : "")));
            (_local_9.requestHeaders = _local_7);
            if (_arg_2 != null)
            {
                (_local_9.data = _local_8);
            };
            (_local_9.method = URLRequestMethod.POST);
            _local_6.load(_local_9);
        }

        public function getBank():void
        {
            this.requestAPI("bank", {"layout":{"cat":"all"}}, this.onBankComplete, this.onBankError, true);
        }

        public function onBankComplete(_arg_1:Event):void
        {
            var _local_2:MovieClip;
            trace("[Load] bank data loaded");
            this.world.addItemsToBank((JSON.parse(_arg_1.target.data) as Array));
            if (this.world.myAvatar != null)
            {
                (this.world.myAvatar.bank = []);
            };
            if ((((!(this.ui == null)) && (!(this.ui.mcPopup == null))) && (this.ui.mcPopup.currentLabel == "Bank")))
            {
                _local_2 = (this.ui.mcPopup.getChildByName("mcBank") as MovieClip);
                if (_local_2 != null)
                {
                    _local_2.update({"eventType":"refreshBank"});
                };
            };
        }

        public function onBankError(_arg_1:IOErrorEvent):void
        {
            this.mcConnDetail.showConn("Error loading bank information");
        }

        public function retrieveInfo(_arg_1:Array):void
        {
            var _local_2:URLLoader;
            var _local_3:*;
            if (this.world == null)
            {
                this.initWorld();
            };
            if (serverGamePath.indexOf("content.aq") == -1)
            {
                for each (var _local_6:* in _arg_1)
                {
                    _local_3 = _local_6;
                    _local_6;
                    (this.world.objInfo[_local_3.split("=")[0]] = _local_3.substr((_local_3.indexOf("=") + 1)));
                };
                (this.iMaxBagSlots = Number(this.world.objInfo["iMaxBagSlots"]));
                (this.iMaxBankSlots = Number(this.world.objInfo["iMaxBankSlots"]));
                (this.iMaxHouseSlots = Number(this.world.objInfo["iMaxHouseSlots"]));
                (this.iMaxFriends = Number(this.world.objInfo["iMaxFriends"]));
                (this.iMaxLoadoutSlots = Number(this.world.objInfo["iMaxLoadoutSlots"]));
                if (ASSETS_READY == this.world.objInfo["sAssets"])
                {
                    (this.bookJson = null);
                    this.resumeOnLoginResponse();
                }
                else
                {
                    (this.bookJson = null);
                    this.loadExternalAssets();
                };
                return;
            };
            _local_2 = new URLLoader();
            _local_2.addEventListener(Event.COMPLETE, this.onInfoComplete, false, 0, true);
            _local_2.addEventListener(IOErrorEvent.IO_ERROR, this.onInfoError, false, 0, true);
            _local_2.load(new URLRequest(((serverGamePath + "api/data/clientvars?v=") + Math.random())));
        }

        public function retrieveBook():void
        {
            var _local_1:URLLoader;
            if (this.bookJson != null)
            {
                this.showBook();
                return;
            };
            if (((!(this.bookLoaderMC == null)) && (!(this.bookLoaderMC.parent == null))))
            {
                return;
            };
            (this.bookLoaderMC = new ((this.world.getClass("mcLoader") as Class))());
            (this.bookLoaderMC.x = 400);
            (this.bookLoaderMC.y = 211);
            (this.bookLoaderMC.name = "bookLoaderMC");
            this.ui.addChild(this.bookLoaderMC);
            _local_1 = new URLLoader();
            _local_1.addEventListener(Event.COMPLETE, this.onBoLComplete, false, 0, true);
            _local_1.addEventListener(ProgressEvent.PROGRESS, this.onBoLProgress, false, 0, true);
            _local_1.addEventListener(IOErrorEvent.IO_ERROR, this.onBoLError, false, 0, true);
            _local_1.load(new URLRequest(((serverGamePath + "api/data/booklore?v=") + this.world.objInfo["sVersion"])));
        }

        public function onInfoComplete(_arg_1:Event):void
        {
            var _local_2:URLLoader;
            var _local_3:Object;
            var _local_4:*;
            _local_2 = (_arg_1.target as URLLoader);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.onInfoComplete);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.onInfoError);
            };
            if (this.world == null)
            {
                this.initWorld();
            };
            _local_3 = JSON.parse(_arg_1.target.data);
            for (var _local_7:* in _local_3)
            {
                _local_4 = _local_7;
                _local_7;
                (this.world.objInfo[_local_4] = _local_3[_local_4]);
            };
            (this.iMaxBagSlots = Number(_local_3["iMaxBagSlots"]));
            (this.iMaxBankSlots = Number(_local_3["iMaxBankSlots"]));
            (this.iMaxHouseSlots = Number(_local_3["iMaxHouseSlots"]));
            (this.iMaxFriends = Number(_local_3["iMaxFriends"]));
            (this.iMaxLoadoutSlots = Number(_local_3["iMaxLoadoutSlots"]));
            if (ASSETS_READY == _local_3["sAssets"])
            {
                (this.bookJson = null);
                this.resumeOnLoginResponse();
            }
            else
            {
                (this.bookJson = null);
                this.loadExternalAssets();
            };
        }

        public function onInfoError(_arg_1:IOErrorEvent):void
        {
            var _local_2:URLLoader;
            _local_2 = (_arg_1.target as URLLoader);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.onInfoComplete);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this.onInfoError);
            };
            this.mcConnDetail.showConn("Error loading client vars");
        }

        public function onBoLComplete(_arg_1:Event):void
        {
            var _local_2:URLLoader;
            _local_2 = (_arg_1.target as URLLoader);
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.COMPLETE, this.onBoLComplete);
                _local_2.removeEventListener(ProgressEvent.PROGRESS, this.onBoLProgress);
            };
            this.dropBookLoader();
            (this.bookJson = String(_arg_1.target.data));
            this.showBook();
        }

        private function showBook():void
        {
            (this.world.bookData = JSON.parse(this.bookJson));
            this.dropBook();
            (this.bolLoader = new AirLoader());
            this.bolLoader.contentLoaderInfo.addEventListener(Event.INIT, this.onBoLContentComplete, false, 0, true);
            this.bolLoader.load(new URLRequest(vurl((Game.serverFilePath + this.world.objInfo.sBook))), new LoaderContext(false, AirLoader.trust(new ApplicationDomain(ApplicationDomain.currentDomain))));
        }

        private function dropBook():void
        {
            var _local_1:Function;
            if (this.bolContent != null)
            {
                _local_1 = (this.bolContent["dispose"] as Function);
                if (_local_1 != null)
                {
                    try
                    {
                        _local_1.call(this.bolContent);
                    }
                    catch(errDispose:Error)
                    {
                    };
                };
            };
            if (((!(this.bolContent == null)) && (!(this.bolContent.parent == null))))
            {
                this.bolContent.parent.removeChild(this.bolContent);
            };
            (this.bolContent = null);
            if (this.bolLoader == null)
            {
                return;
            };
            this.bolLoader.contentLoaderInfo.removeEventListener(Event.INIT, this.onBoLContentComplete);
            try
            {
                this.bolLoader.close();
            }
            catch(errC:Error)
            {
            };
            try
            {
                this.bolLoader.unloadAndStop();
            }
            catch(err:Error)
            {
            };
            (this.bolLoader = null);
        }

        public function onBoLContentComplete(_arg_1:Event):void
        {
            var _local_2:LoaderInfo;
            var _local_3:MovieClip;
            var _local_4:Function;
            trace("[Load] BoL content loaded");
            _local_2 = (_arg_1.currentTarget as LoaderInfo);
            _local_2.removeEventListener(Event.INIT, this.onBoLContentComplete);
            if (((this.bolLoader == null) || (!(_local_2.loader == this.bolLoader))))
            {
                return;
            };
            _local_3 = ((this.ui.mcPopup.currentLabel == "Book") ? (this.ui.mcPopup.mcBook as MovieClip) : null);
            if (_local_3 == null)
            {
                this.dropBook();
                return;
            };
            (this.bolContent = (_local_2.content as MovieClip));
            if (_local_3.numChildren > 0)
            {
                _local_3.removeChildAt(0);
            };
            _local_4 = (this.bolContent["start"] as Function);
            if (_local_4 != null)
            {
                try
                {
                    _local_4.call(this.bolContent, this.world.bookData);
                }
                catch(errStart:Error)
                {
                };
            };
            _local_3.addChild(this.bolContent);
        }

        private function onBoLProgress(_arg_1:ProgressEvent):void
        {
            var _local_2:int;
            (this.bLoaded = _arg_1.bytesLoaded);
            (this.bTotal = _arg_1.bytesTotal);
            _local_2 = int(((this.bLoaded / this.bTotal) * 100));
            var _local_3:Number = (this.bLoaded / this.bTotal);
            if (this.bookLoaderMC == null)
            {
                return;
            };
            (this.bookLoaderMC.mcPct.text = (_local_2 + "%"));
            if (this.bLoaded >= this.bTotal)
            {
                this.dropBookLoader();
            };
        }

        private function onBoLError(_arg_1:IOErrorEvent):void
        {
            trace(("[Load] ERR BoL load failed: " + _arg_1.text));
            this.dropBookLoader();
        }

        private function dropBookLoader():void
        {
            if (((!(this.bookLoaderMC == null)) && (!(this.bookLoaderMC.parent == null))))
            {
                this.bookLoaderMC.parent.removeChild(this.bookLoaderMC);
            };
            (this.bookLoaderMC = null);
        }

        public function serialCmdInit(_arg_1:String):void
        {
            var _local_2:*;
            var _local_3:*;
            _local_2 = this.mcLogin.il;
            _local_3 = _local_2.cmd;
            (_local_3.btnUnselectAll.visible = false);
            (_local_3.btnSelectAll.visible = false);
            (_local_3.btnGo.visible = false);
            (this.serialCmd.si = 0);
            (this.serialCmd.cmd = _arg_1);
            (this.serialCmd.active = true);
            this.serialCmdNext();
        }

        private function serialCmdNext():void
        {
            var _local_1:Date;
            var _local_2:*;
            var _local_4:*;
            _local_1 = new Date();
            _local_2 = this.mcLogin.il.iClass;
            var _local_3:* = this.mcLogin.il.cmd;
            if (this.serialCmd.si > 0)
            {
                _local_4 = _local_2.getServerItemByIP(this.serialCmd.servers[(this.serialCmd.si - 1)].sIP, this.serialCmd.servers[(this.serialCmd.si - 1)].iPort);
                if (_local_4 != null)
                {
                    _local_2.serverOn(_local_4);
                    (_local_4.t3.text = (((_local_1.getTime() - this.serialCmd.ts) / 1000) + " s"));
                    (_local_4.t3.visible = true);
                };
            };
            if (this.serialCmd.si < this.serialCmd.servers.length)
            {
                trace(("[Game] serial connecting to: " + this.serialCmd.servers[this.serialCmd.si].sName));
                this.sfc.connect(this.serialCmd.servers[this.serialCmd.si].sIP, this.serialCmd.servers[this.serialCmd.si].iPort);
                this.serialCmd.si++;
                (this.serialCmd.ts = _local_1.getTime());
            }
            else
            {
                this.serialCmdDone();
            };
        }

        private function serialCmdDone():void
        {
            var _local_1:*;
            var _local_2:*;
            _local_1 = this.mcLogin.il;
            _local_2 = _local_1.cmd;
            (_local_2.btnUnselectAll.visible = true);
            (_local_2.btnSelectAll.visible = true);
            (_local_2.btnGo.visible = true);
            (this.serialCmd.active = false);
        }

        public function readIA1Preferences():void
        {
            (this.uoPref.bCloak = (this.world.getAchievement("ia1", 0) == 0));
            (this.uoPref.bHelm = (this.world.getAchievement("ia1", 1) == 0));
            (this.uoPref.bPet = (this.world.getAchievement("ia1", 2) == 0));
            (this.uoPref.bWAnim = (this.world.getAchievement("ia1", 3) == 0));
            (this.uoPref.bGoto = (this.world.getAchievement("ia1", 4) == 0));
            (this.uoPref.bMusicOn = (this.world.getAchievement("ia1", 6) == 0));
            (this.uoPref.bFriend = (this.world.getAchievement("ia1", 7) == 0));
            (this.uoPref.bParty = (this.world.getAchievement("ia1", 8) == 0));
            (this.uoPref.bGuild = (this.world.getAchievement("ia1", 9) == 0));
            (this.uoPref.bWhisper = (this.world.getAchievement("ia1", 10) == 0));
            (this.uoPref.bTT = (this.world.getAchievement("ia1", 11) == 0));
            (this.uoPref.bFBShare = (this.world.getAchievement("ia1", 12) == 1));
            (this.uoPref.bDuel = (this.world.getAchievement("ia1", 13) == 0));
            (this.world.hideAllCapes = (this.world.getAchievement("ia1", 14) == 1));
            (this.world.hideOtherPets = (this.world.getAchievement("ia1", 15) == 1));
            (this.world.showAnimations = (this.world.getAchievement("ia1", 17) == 0));
            (this.uoPref.bProf = (this.world.getAchievement("ia1", 18) == 0));
            (this.uoPref.bFBShard = false);
            VolumePanel.applyAll(this);
        }

        public function inituoPref():void
        {
            (this.uoPref.bCloak = true);
            (this.uoPref.bHelm = true);
            (this.uoPref.bPet = true);
            (this.uoPref.bWAnim = true);
            (this.uoPref.bGoto = true);
            (this.uoPref.bMusicOn = true);
            (this.uoPref.bFriend = true);
            (this.uoPref.bParty = true);
            (this.uoPref.bGuild = true);
            (this.uoPref.bWhisper = true);
            (this.uoPref.bTT = true);
            (this.uoPref.bFBShare = false);
            (this.uoPref.bDuel = true);
        }

        public function initKeybindPref(_arg_1:Boolean=false):void
        {
            var _local_2:Array;
            var _local_3:Array;
            var _local_4:int;
            var _local_5:Boolean;
            var _local_6:*;
            if (((this.litePreference.data.keys) && (!("Dash" in this.litePreference.data.keys))))
            {
                (this.litePreference.data.keys["Dash"] = 32);
                (this.litePreference.data.keys["Jump"] = null);
            };
            if (this.litePreference.data.keys)
            {
                _local_2 = ["Move Up", "Move Left", "Move Down", "Move Right"];
                _local_3 = [87, 65, 83, 68];
                _local_4 = 0;
                while (_local_4 < 4)
                {
                    if (!(_local_2[_local_4] in this.litePreference.data.keys))
                    {
                        _local_5 = true;
                        for each (var _local_9:* in this.litePreference.data.keys)
                        {
                            _local_6 = _local_9;
                            _local_9;
                            if (_local_6 == _local_3[_local_4])
                            {
                                (_local_5 = false);
                                break;
                            };
                        };
                        (this.litePreference.data.keys[_local_2[_local_4]] = ((_local_5) ? _local_3[_local_4] : null));
                    };
                    _local_4++;
                };
            };
            if (((this.litePreference.data.keys) && (!(_arg_1))))
            {
                return;
            };
            (this.litePreference.data.keys = {});
            (this.litePreference.data.keys["Camera Tool"] = 219);
            (this.litePreference.data.keys["World Camera"] = 221);
            (this.litePreference.data.keys["Target Random Monster"] = 84);
            (this.litePreference.data.keys["Inventory"] = 73);
            (this.litePreference.data.keys["Bank"] = 66);
            (this.litePreference.data.keys["Quest Log"] = 76);
            (this.litePreference.data.keys["Friends List"] = 70);
            (this.litePreference.data.keys["Character Panel"] = 67);
            (this.litePreference.data.keys["Player HP Bar"] = 86);
            (this.litePreference.data.keys["Options"] = 79);
            (this.litePreference.data.keys["Area List"] = 85);
            (this.litePreference.data.keys["Jump"] = null);
            (this.litePreference.data.keys["Auto Attack"] = 49);
            (this.litePreference.data.keys["Skill 1"] = 50);
            (this.litePreference.data.keys["Skill 2"] = 51);
            (this.litePreference.data.keys["Skill 3"] = 52);
            (this.litePreference.data.keys["Skill 4"] = 53);
            (this.litePreference.data.keys["Skill 5"] = 54);
            (this.litePreference.data.keys["Travel Menu's Travel"] = 89);
            (this.litePreference.data.keys["World Camera's Hide"] = 72);
            (this.litePreference.data.keys["Rest"] = 88);
            (this.litePreference.data.keys["Hide Monsters"] = null);
            (this.litePreference.data.keys["Hide Players"] = null);
            (this.litePreference.data.keys["Cancel Target"] = 27);
            (this.litePreference.data.keys["Hide UI"] = null);
            (this.litePreference.data.keys["Battle Analyzer"] = null);
            (this.litePreference.data.keys["Decline All Drops"] = null);
            (this.litePreference.data.keys["Stats Overview"] = null);
            (this.litePreference.data.keys["Battle Analyzer Toggle"] = null);
            (this.litePreference.data.keys["Custom Drops UI"] = null);
            (this.litePreference.data.keys["@ Debugger - Cell Menu"] = 192);
            (this.litePreference.data.keys["@ Debugger - Packet Logger"] = null);
            (this.litePreference.data.keys["Dash"] = 32);
            (this.litePreference.data.keys["Outfits"] = null);
            (this.litePreference.data.keys["Friendships UI"] = null);
            (this.litePreference.data.keys["Move Up"] = 87);
            (this.litePreference.data.keys["Move Left"] = 65);
            (this.litePreference.data.keys["Move Down"] = 83);
            (this.litePreference.data.keys["Move Right"] = 68);
        }

        public function debugMessage(_arg_1:String):void
        {
            if (!this.litePreference.data.bDebugger)
            {
                return;
            };
            this.chatF.pushMsg("warning", _arg_1, "SERVER", "", 0);
        }

        private function registerErrorSuppression():void
        {
            var _local_1:LoaderInfo;
            this.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onUncaughtError);
            try
            {
                if ((this.parent is Loader))
                {
                    Loader(this.parent).uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onUncaughtError);
                };
            }
            catch(e1:Error)
            {
            };
            try
            {
                _local_1 = DisplayObject(stage.getChildAt(0)).loaderInfo;
                if (((!(_local_1 == null)) && (!(_local_1 == this.loaderInfo))))
                {
                    _local_1.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onUncaughtError);
                };
            }
            catch(e2:Error)
            {
            };
        }

        private function uncaughtText(_arg_1:*):String
        {
            var _local_2:Error;
            var _local_3:String;
            _local_2 = (_arg_1 as Error);
            if (_local_2 == null)
            {
                return (String(_arg_1));
            };
            _local_3 = _local_2.getStackTrace();
            if (_local_3 == null)
            {
                return (_local_2.message);
            };
            return (_local_3);
        }

        private function onUncaughtError(_arg_1:UncaughtErrorEvent):void
        {
            var _local_2:String;
            var _local_3:int;
            _arg_1.preventDefault();
            _arg_1.stopImmediatePropagation();
            _local_2 = "uncaught";
            try
            {
                (_local_2 = this.uncaughtText(_arg_1.error));
            }
            catch(e3:Error)
            {
            };
            _local_3 = getTimer();
            if (((!(this.uncaughtSeen[_local_2] == undefined)) && ((_local_3 - this.uncaughtSeen[_local_2]) < 5000)))
            {
                return;
            };
            if (++this.uncaughtCount > 64)
            {
                (this.uncaughtSeen = {});
                (this.uncaughtCount = 1);
            };
            (this.uncaughtSeen[_local_2] = _local_3);
            trace(("[Game] ERR uncaught: " + _local_2));
            try
            {
                this.debugMessage(("suppressed error: " + _local_2));
            }
            catch(e4:Error)
            {
            };
        }

        private function partyBounds(_arg_1:DisplayObject):Rectangle
        {
            var _local_2:MovieClip;
            var _local_3:Rectangle;
            var _local_4:int;
            var _local_5:DisplayObjectContainer;
            var _local_6:Rectangle;
            _local_2 = this.ui.mcPartyFrame;
            _local_3 = null;
            _local_4 = 0;
            while (_local_4 < _local_2.numChildren)
            {
                _local_5 = (_local_2.getChildAt(_local_4) as DisplayObjectContainer);
                if (!(((_local_5 == null) || (!(_local_5.visible))) || (_local_5.numChildren == 0)))
                {
                    _local_6 = _local_5.getChildAt(0).getBounds(_arg_1);
                    (_local_3 = ((_local_3 == null) ? _local_6 : _local_3.union(_local_6)));
                };
                _local_4++;
            };
            return (_local_3);
        }

        private function defaultFPS():Number
        {
            if (((this.authoredFPS <= 0) && (!(stage == null))))
            {
                (this.authoredFPS = stage.frameRate);
            };
            return ((this.authoredFPS > 0) ? this.authoredFPS : 24);
        }

        public function maxFPSLabel():String
        {
            var _local_1:int;
            _local_1 = int(this.litePreference.data.nMaxFPS);
            return ("Max FPS: " + ((((_local_1 == 30) || (_local_1 == 48)) || (_local_1 == 60)) ? _local_1 : Math.round(this.defaultFPS())));
        }

        public function cycleMaxFPS():String
        {
            var _local_1:int;
            _local_1 = int(this.litePreference.data.nMaxFPS);
            (this.litePreference.data.nMaxFPS = ((_local_1 == 30) ? 48 : ((_local_1 == 48) ? 60 : ((_local_1 == 60) ? 0 : 30))));
            this.litePreference.flush();
            this.applyMaxFPS();
            return (this.maxFPSLabel());
        }

        public function crowdLabel():String
        {
            var _local_1:String;
            _local_1 = String(this.litePreference.data.sCrowd);
            return ("Crowd Mode: " + ((_local_1 == "on") ? "On" : ((_local_1 == "auto") ? "Auto" : "Off")));
        }

        public function cycleCrowd():String
        {
            var _local_1:String;
            _local_1 = String(this.litePreference.data.sCrowd);
            (this.litePreference.data.sCrowd = ((_local_1 == "auto") ? "on" : ((_local_1 == "on") ? "off" : "auto")));
            this.litePreference.flush();
            (this.crowdLow = 0);
            this.setCrowd((this.litePreference.data.sCrowd == "on"));
            return (this.crowdLabel());
        }

        public function cacheOthers():Boolean
        {
            return ((this.crowdOn) || (this.litePreference.data.bCachePlayers == true));
        }

        public function applyPlayerCache():void
        {
            var _local_1:*;
            if (((this.world == null) || (this.world.avatars == null)))
            {
                return;
            };
            for each (var _local_4:* in this.world.avatars)
            {
                _local_1 = _local_4;
                _local_4;
                if (!(((_local_1 == null) || (_local_1.isMyAvatar)) || (_local_1.pMC == null)))
                {
                    try
                    {
                        _local_1.pMC.crowdSync();
                    }
                    catch(e:Error)
                    {
                    };
                };
            };
        }

        private function setCrowd(_arg_1:Boolean):void
        {
            if (_arg_1 == this.crowdOn)
            {
                return;
            };
            (this.crowdOn = _arg_1);
            if (_arg_1)
            {
                (this.crowdCell = this.crowdKey());
                (this.crowdN0 = this.crowdCount());
            };
            this.applyPlayerCache();
        }

        private function crowdKey():String
        {
            return ((this.world == null) ? "" : ((this.world.strMapName + "|") + this.world.strFrame));
        }

        private function crowdCount():int
        {
            var _local_1:int;
            var _local_2:*;
            _local_1 = 0;
            if (((this.world == null) || (this.world.avatars == null)))
            {
                return (0);
            };
            for each (var _local_5:* in this.world.avatars)
            {
                _local_2 = _local_5;
                _local_5;
                if (((((!(_local_2 == null)) && (!(_local_2.isMyAvatar))) && (!(_local_2.dataLeaf == null))) && (_local_2.dataLeaf.strFrame == this.world.strFrame)))
                {
                    _local_1++;
                };
            };
            return (_local_1);
        }

        public function crowdSample(_arg_1:Number):void
        {
            var _local_2:String;
            var _local_3:int;
            _local_2 = String(this.litePreference.data.sCrowd);
            if (_local_2 == "on")
            {
                this.setCrowd(true);
                return;
            };
            if (_local_2 != "auto")
            {
                this.setCrowd(false);
                return;
            };
            if ((((this.world == null) || (this.world.myAvatar == null)) || (stage == null)))
            {
                return;
            };
            _local_3 = this.crowdCount();
            if (this.crowdOn)
            {
                if (((!(this.crowdKey() == this.crowdCell)) || ((_local_3 * 3) < (this.crowdN0 * 2))))
                {
                    (this.crowdLow = 0);
                    this.setCrowd(false);
                };
                return;
            };
            if (((_local_3 > 0) && (_arg_1 < (stage.frameRate * 0.8))))
            {
                if (++this.crowdLow >= 2)
                {
                    (this.crowdLow = 0);
                    this.setCrowd(true);
                };
            }
            else
            {
                (this.crowdLow = 0);
            };
        }

        public function applyMaxFPS():void
        {
            var _local_1:int;
            var _local_2:Number;
            _local_1 = int(this.litePreference.data.nMaxFPS);
            _local_2 = this.defaultFPS();
            if (stage != null)
            {
                (stage.frameRate = ((((_local_1 == 30) || (_local_1 == 48)) || (_local_1 == 60)) ? _local_1 : _local_2));
            };
        }

        public function initlitePref():void
        {
            if (this.litePreference.data.dOptions == null)
            {
                (this.litePreference.data.dOptions = {});
            };
            if (this.litePreference.data.dOptions["termsAgree"] == null)
            {
                (this.litePreference.data.dOptions["termsAgree"] = true);
            };
            (this.litePref = [{
                "strName":"@ Debugger",
                "bEnabled":this.litePreference.data.bDebugger,
                "sDesc":"Debug Mode!\nPress ` (Changeable in Keybinds) to hide/show the cell & pads menu!",
                "minAccess":30,
                "extra":[{
                    "strName":"Disable Linkage Errors",
                    "bEnabled":this.litePreference.data.dOptions["debugLinkage"],
                    "sDesc":"Avoid receiving linkage error messages"
                }, {
                    "strName":"Disable Color Coded Items",
                    "bEnabled":this.litePreference.data.dOptions["debugColor"],
                    "sDesc":"Prevents color coding of item entries\nRed item = costs 0 ac/gold\nRed item = item is AC and > 12k\nYellow item = is staff"
                }, {
                    "strName":"Packet Logger",
                    "bEnabled":this.litePreference.data.dOptions["debugPacket"],
                    "sDesc":"View all packets sent to the client.\nMust be enabled to use.\nSet a keybind to hide/show the packet logger window."
                }]
            }, {
                "strName":"Allow Quest Log Turn-Ins",
                "bEnabled":this.litePreference.data.bQuestLog,
                "sDesc":"Allows you to turn-in quests using your quest log on the bottom right screen!"
            }, {
                "strName":"Auto-Untarget Dead Targets",
                "bEnabled":this.litePreference.data.bUntargetDead,
                "sDesc":"This will untarget targets that are dead."
            }, {
                "strName":"Auto-Untarget Self",
                "bEnabled":this.litePreference.data.bUntargetSelf,
                "sDesc":"This will prevent you from targetting yourself."
            }, {
                "strName":"Battle Analyzer",
                "extra":"btn",
                "sDesc":"This will allow you to monitor your damage dealt, gold earned, and many more!"
            }, {
                "strName":VolumePanel.touchLabel(),
                "btn":true,
                "sDesc":"Click to cycle Auto, On and Off.\nAuto enables mobile controls on the mobile app only; On enables them on any platform.",
                "extra":[{
                    "strName":"Hide Mobile Menu Tab",
                    "bEnabled":this.litePreference.data.dOptions["bTabHidden"],
                    "sDesc":"Hides the mobile controls' pull tab and its Joy, Skills, Move, Reset, Mouse and Hide buttons.\nWhatever you left turned on (joystick, skills, mouse) stays on screen. Uncheck this to bring the tab back and change them."
                }]
            }, {
                "strName":Mobile.sizeLabel(),
                "btn":true,
                "sDesc":"Click to cycle the size of the on-screen mobile controls: the bottom bar, skill buttons and joystick area.\nPick a smaller size if they cover too much of a small phone screen."
            }, {
                "strName":"Gamepad Controls",
                "extra":"btn",
                "sDesc":"Choose which controller button does what."
            }, {
                "strName":this.maxFPSLabel(),
                "extra":"btn",
                "sDesc":"Caps the game's frame rate. AQW art is animated at 24 FPS, so anything above 24 makes animations play faster and can look wonky."
            }, {
                "strName":"Battlepets",
                "bEnabled":this.litePreference.data.bBattlepet,
                "sDesc":"Allows your battlepet to fight alongside you without a battlepet class equipped."
            }, {
                "strName":"Static Player Art",
                "bEnabled":this.litePreference.data.bCachePlayers,
                "sDesc":"Freezes other players and their ground items as static art for the benefit of performance.\nPlayers freeze shortly after they finish loading, keeping their colors. You will not see their animations or equipment changes while this is enabled. Pets stay animated.\nToggling this on or off applies instantly."
            }, {
                "strName":this.crowdLabel(),
                "extra":"btn",
                "sDesc":"Freezes other players' animations (poses, gear and skill effects) to keep the game smooth in busy areas. Your own animations always play.\nClick to cycle Off, Auto and On. Auto turns it on when your frame rate drops and back off when you change areas or the crowd thins out."
            }, {
                "strName":"Char Page",
                "special":1,
                "sDesc":"Search Character Pages"
            }, {
                "strName":"Character Select Screen",
                "bEnabled":this.litePreference.data.bCharSelect,
                "sDesc":"Allows you to replace the login screen with a character select screen."
            }, {
                "strName":"Comic Sans Font",
                "bEnabled":this.litePreference.data.bComicSans,
                "sDesc":"Displays all player nameplates (name + guild) and monster nameplates (name + race) in Comic Sans MS."
            }, {
                "strName":"Chat Settings",
                "bEnabled":this.litePreference.data.bChatFilter,
                "sDesc":"Allow the customization of the game's chat window with the options below!",
                "extra":[{
                    "strName":"Timestamps",
                    "bEnabled":this.litePreference.data.dOptions["timeStamps"],
                    "sDesc":"Adding timestamps to chat messages (Server Time)\nOnly works on the old chat ui!"
                }, {
                    "strName":"Disable Red Messages",
                    "bEnabled":this.litePreference.data.dOptions["disRed"],
                    "sDesc":"Avoid receiving combat warning messages in chat"
                }]
            }, {
                "strName":"Chat UI",
                "bEnabled":this.litePreference.data.bChatUI,
                "sDesc":"If enabled, you will switch to the new Chat UI.",
                "extra":[{
                    "strName":"Minimal Mode",
                    "bEnabled":this.litePreference.data.dOptions["chatMinimal"],
                    "sDesc":"Less intrusive on your gameplay!\nHover over the message box to make the messages visible\nScroll over the message box to scroll!"
                }, {
                    "strName":"Disable AutoScroll to Bottom",
                    "bEnabled":this.litePreference.data.dOptions["chatScroll"],
                    "sDesc":"The Chat UI will not automatically scroll to the bottom on a new message"
                }]
            }, {
                "strName":"Class Actives/Auras UI",
                "bEnabled":this.litePreference.data.bAuras,
                "sDesc":"Shows your buffs/auras and your target's, with stacks and timers from the server.\nHover to see the labels, drag them anywhere. Use \"Reset UI Positions\" if one goes off-screen.",
                "extra":[{
                    "strName":"Disable ToolTips",
                    "bEnabled":this.litePreference.data.dOptions["disAuraTips"],
                    "sDesc":"Prevents you from seeing tooltips when hovering over an aura."
                }, {
                    "strName":"Disable Aura Text",
                    "bEnabled":this.litePreference.data.dOptions["disAuraText"],
                    "sDesc":"Prevents you from seeing the yellow aura text on you or other players."
                }]
            }, {
                "strName":"Color Sets",
                "bEnabled":this.litePreference.data.bColorSets,
                "sDesc":"Save your colors with this tool that appears when you go customizing your hair or armor colors!"
            }, {
                "strName":"Custom Drops UI",
                "bEnabled":this.litePreference.data.bCustomDrops,
                "sDesc":"Shift+Click to block an item drop!\nYour bank items must be loaded to detect if you already have an item",
                "extra":[{
                    "strName":"Invert Menu",
                    "bEnabled":this.litePreference.data.dOptions["invertMenu"],
                    "sDesc":"The drop menu will appear at the top of the screen rather than appearing at the bottom"
                }, {
                    "strName":"Warn When Declining A Drop",
                    "bEnabled":this.litePreference.data.dOptions["warnDecline"],
                    "sDesc":"A confirmation box will appear to confirm if you want to decline an item drop"
                }, {
                    "strName":"Hide Drop Notifications",
                    "bEnabled":this.litePreference.data.dOptions["hideDrop"],
                    "sDesc":"This will hide regular drop notifications"
                }, {
                    "strName":"Hide Temporary Drop Notifications",
                    "bEnabled":this.litePreference.data.dOptions["hideTemp"],
                    "sDesc":"This will hide temporary drop notifications"
                }, {
                    "strName":"Opened Menu",
                    "bEnabled":this.litePreference.data.dOptions["openMenu"],
                    "sDesc":"The Custom Drops UI will start up opened rather than closed"
                }, {
                    "strName":"Draggable Mode",
                    "bEnabled":this.litePreference.data.dOptions["dragMode"],
                    "sDesc":"The Custom Drops UI will be draggable rather than being attached to the screen"
                }, {
                    "strName":"Lock Position",
                    "bEnabled":this.litePreference.data.dOptions["lockMode"],
                    "sDesc":"The draggable Custom Drops UI will not be moved from where it was last placed"
                }, {
                    "strName":"Reset Position",
                    "extra":"btn",
                    "sDesc":"If the Drop UI somehow goes off-screen and you can't see it, then use this to get it back!\nWorks only for \"Draggable Mode\""
                }, {
                    "strName":"Quantity Warnings",
                    "bEnabled":this.litePreference.data.dOptions["termsAgree"],
                    "sDesc":"By disabling this feature you understand help from player support for unaccepted drops will be limited"
                }, {
                    "strName":"Classic Drops on Mobile",
                    "bEnabled":(this.litePreference.data.dOptions["classicDropsMobile"] == true),
                    "sDesc":"In mobile mode, keep this Custom Drops UI instead of the mobile drop tray and loot notifications"
                }, {
                    "strName":"Mobile Loot Notifications",
                    "bEnabled":(!(this.litePreference.data.dOptions["lootFeedOff"] == true)),
                    "sDesc":"In mobile mode, show an animated notification on the right side whenever you get a drop"
                }]
            }, {
                "strName":"Disable Chat Scrolling",
                "bEnabled":this.litePreference.data.bDisChatScroll,
                "sDesc":"Prevents you from scrolling the chat\nOnly works on the old chat ui!"
            }, {
                "strName":"Disable Damage Numbers",
                "bEnabled":this.litePreference.data.bDisDmgDisplay,
                "sDesc":"Disables all damage numbers from showing as well as the white flash/strobe effect"
            }, {
                "strName":"Disable Damage Strobe",
                "bEnabled":this.litePreference.data.bDisDmgStrobe,
                "sDesc":"Prevents the white flash/strobe effect whenever a monster or player is damaged!"
            }, {
                "strName":"Disable Monster Animations",
                "bEnabled":this.litePreference.data.bDisMonAnim,
                "sDesc":"Disables monster animations with the benefit of performance"
            }, {
                "strName":"Disable Self Animations",
                "bEnabled":this.litePreference.data.bDisSelfMAnim,
                "sDesc":"Disables your player's movement animations except for walking for the benefit of performance"
            }, {
                "strName":"Disable Skill Animations",
                "bEnabled":this.litePreference.data.bDisSkillAnim,
                "sDesc":'There are two types of animations: Class Skill Animations & Player Movement Animations\nThis feature disables Class Skill Animations only while the regular "Animations" setting will disable both Class Skill Animations & Player Movement Animations',
                "extra":[{
                    "strName":"Show Your Skill Animations Only",
                    "bEnabled":this.litePreference.data.dOptions["animSelf"],
                    "sDesc":'Only works if "Disable Skill Animations" is enabled!\nAdds an exception to "Disable Skill Animations" to show your skill animations only'
                }]
            }, {
                "strName":"Disable Quest Popup",
                "bEnabled":this.litePreference.data.bDisQPopup,
                "sDesc":"Prevent the Quest Complete Popup if it becomes too intrusive"
            }, {
                "strName":"Disable Quest Tracker",
                "bEnabled":this.litePreference.data.bDisQTracker,
                "sDesc":"Prevent the Quest Tracker from opening"
            }, {
                "strName":"Disable Weapon Animations",
                "bEnabled":this.litePreference.data.bDisWepAnim,
                "sDesc":"Disables weapon animations\nYou can disable a specific player's weapon animations by targetting them and clicking on their portrait!",
                "extra":[{
                    "strName":"Keep Your Weapon Animations Only",
                    "bEnabled":this.litePreference.data.dOptions["wepSelf"],
                    "sDesc":'Only works if "Disable Weapon Animation" is enabled!\nHaving this enabled will allow your weapon animations to continue working while others have theirs disabled'
                }]
            }, {
                "strName":"Decline All Drops",
                "extra":"btn",
                "sDesc":"Declines all the drops on your screen"
            }, {
                "strName":"Display FPS",
                "extra":"btn",
                "sDesc":"Toggles the Frames Per Second Display"
            }, {
                "strName":"Draggable Drops",
                "bEnabled":this.litePreference.data.bDraggable,
                "sDesc":'Allows you to drag, or move around, the drops on your screen\nToggling this on with drops already on your screen will not make those drops draggable\nOnly works if "Custom Drops UI" is not enabled'
            }, {
                "strName":"Freeze / Lock Monster Position",
                "bEnabled":this.litePreference.data.bFreezeMons,
                "sDesc":"This will freeze monsters on the map in place to prevent players from luring/dragging monsters all over the map"
            }, {
                "strName":"Invisible Monsters",
                "bEnabled":this.litePreference.data.bHideMons,
                "sDesc":"Make monsters invisible. You can target them by clicking on their shadow"
            }, {
                "strName":"Hide Players",
                "bEnabled":this.litePreference.data.bHidePlayers,
                "sDesc":"This will hide players on the map\nYou can hide specific players by clicking on their portraits (targetting them)!",
                "extra":[{
                    "strName":"Show Name Tags",
                    "bEnabled":this.litePreference.data.dOptions["showNames"],
                    "sDesc":"Only works if \"Hide Players\" is enabled!\nHaving this enabled will allow you to still see name tags of players even though they're hidden."
                }, {
                    "strName":"Show Shadows",
                    "bEnabled":this.litePreference.data.dOptions["showShadows"],
                    "sDesc":'Only works if "Hide Players" is enabled!\nHaving this enabled will allow you to still see player shadows and clicking on the shadows will target them.'
                }]
            }, {
                "strName":"Hide Player Names",
                "bEnabled":this.litePreference.data.bHideNames,
                "sDesc":"Hides player names\nHover over a player to reveal their name & guild",
                "extra":[{
                    "strName":"Hide Guild Names Only",
                    "bEnabled":this.litePreference.data.dOptions["hideGuild"],
                    "sDesc":"Player names will be visible, and guild names will be hidden"
                }, {
                    "strName":"Hide Your Name Only",
                    "bEnabled":this.litePreference.data.dOptions["hideSelf"],
                    "sDesc":'Only your name will be hidden.\nEnabling this setting will not make "Hide Guild Names Only" work.'
                }]
            }, {
                "strName":"Hide UI",
                "bEnabled":this.litePreference.data.bHideUI,
                "sDesc":"Hides player & target portraits located on the top left as well as the map name & area list located on the bottom right"
            }, {
                "strName":"Item Drops Block List",
                "extra":"btn",
                "sDesc":'Hold (or Shift+Click) a dropped item in "Custom Drops UI" to block it.\nOn the mobile drop tray, tap a drop and press Block.'
            }, {
                "strName":"Keybinds",
                "extra":"btn",
                "sDesc":"Customize game keybinds.\nYou can not bind ENTER or /.\nUse BACKSPACE to delete a bind."
            }, {
                "strName":"Quick Actions",
                "extra":"btn",
                "sDesc":"Put keybind actions on screen as buttons: pin them to the quick actions tray, or add them as their own buttons.\nUse Move in the Quick Actions window to place them."
            }, {
                "strName":"Reaccept Quest After Turn-In",
                "bEnabled":this.litePreference.data.bReaccept,
                "sDesc":"After turning in a quest, it will try to reaccept the quest if possible"
            }, {
                "strName":"Reset UI Positions",
                "extra":"btn",
                "sDesc":"If your aura, party or Monster Drops window gets dragged off-screen or you lose track of it, this puts them all back in their default spots."
            }, {
                "strName":"Show Monster Type",
                "bEnabled":this.litePreference.data.bMonsType,
                "sDesc":"Display the monster's type as a tag under their name"
            }, {
                "strName":"Smooth Background",
                "bEnabled":this.litePreference.data.bSmoothBG,
                "sDesc":"Removes map background pixelation by disabling the map background rasterizer.\nMay reduce performance on slower computers."
            }, {
                "strName":"Travel Menu",
                "extra":"btn",
                "sDesc":'Jump between multiple maps with a press of a button!\nThe keybind to jump maps is rebindable within "Keybinds"!'
            }, {
                "strName":"Quest Pinner",
                "bEnabled":this.litePreference.data.bQuestPin,
                "sDesc":'1. Open quests from any NPC\n2. Press the "Pin Quests" button (left)\n3. You can now access it from anywhere by clicking on the yellow (!) quest log icon at the top left!\nShift+Click the yellow (!) quest log icon to open the Quest Tracker!\nShift+Click the quest pinner icon to clear your pinned quests!'
            }, {
                "strName":"Quest Progress Notifications",
                "bEnabled":this.litePreference.data.bQuestNotif,
                "sDesc":"Quest Progress will continue to notify/update you even when you've completed the quest"
            }, {
                "strName":"Visual Skill CDs",
                "bEnabled":this.litePreference.data.bSkillCD,
                "sDesc":"Visual skill cooldowns!"
            }, {
                "strName":"Hide Ground Items",
                "bEnabled":this.litePreference.data.bDisGround,
                "sDesc":"Hides the item type 'Ground' from other players",
                "extra":[{
                    "strName":"Show Your Ground Item Only",
                    "bEnabled":this.litePreference.data.dOptions["groundSelf"],
                    "sDesc":"Other players' ground items will be hidden, while yours remains visible"
                }]
            }, {
                "strName":"Hide Healing Bubbles",
                "bEnabled":this.litePreference.data.bDisHealBubble,
                "sDesc":"Hides the green healing bubbles above players when they're low on health"
            }, {
                "strName":"Disable Aura Animations",
                "bEnabled":this.litePreference.data.bDisAuraAnim,
                "sDesc":"Disables all animations that activate on aura that some classes have from showing",
                "extra":[{
                    "strName":"Show Your Aura Animation Only",
                    "bEnabled":this.litePreference.data.dOptions["auraAnimSelf"],
                    "sDesc":"Other players' aura animations will be hidden, while yours remains visible. Recommended to leave on."
                }]
            }]);
        }

        public function isTestClient():Boolean
        {
            var _local_1:Array;
            var _local_2:*;
            _local_1 = ["Dev Grotto", "Dev04"];
            for each (var _local_5:* in _local_1)
            {
                _local_2 = _local_5;
                _local_5;
                if (this.objServerInfo.sName.toLowerCase() == _local_2.toLowerCase())
                {
                    return (true);
                };
            };
            return (false);
        }

        public function castSpellFX(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*):*
        {
            this.cameraToolMC.castSpellFX();
        }

        public function movieClipStopAll(_arg_1:MovieClip):void
        {
            var _local_2:uint;
            _local_2 = 0;
            while (_local_2 < _arg_1.numChildren)
            {
                if ((_arg_1.getChildAt(_local_2) is MovieClip))
                {
                    try
                    {
                        (_arg_1.getChildAt(_local_2) as MovieClip).gotoAndStop(0);
                        this.movieClipStopAll((_arg_1.getChildAt(_local_2) as MovieClip));
                    }
                    catch(exception)
                    {
                    };
                };
                _local_2++;
            };
        }

        public function rasterizePart(_arg_1:DisplayObject):Bitmap
        {
            var _local_2:Matrix;
            var _local_3:Rectangle;
            var _local_4:Point;
            var _local_5:Number;
            var _local_6:BitmapData;
            var _local_7:Bitmap;
            var _local_8:Matrix;
            _local_2 = _arg_1.transform.matrix;
            _local_3 = _arg_1.getBounds(_arg_1.parent);
            _local_4 = new Point((_arg_1.x - _local_3.left), (_arg_1.y - _local_3.top));
            _local_5 = 1;
            if (_arg_1.parent != null)
            {
                _local_8 = _arg_1.parent.transform.concatenatedMatrix;
                (_local_5 = Math.max(Math.sqrt(((_local_8.a * _local_8.a) + (_local_8.b * _local_8.b))), Math.sqrt(((_local_8.c * _local_8.c) + (_local_8.d * _local_8.d)))));
            };
            if (!(_local_5 > 1))
            {
                (_local_5 = 1);
            };
            if (_local_5 > 4)
            {
                (_local_5 = 4);
            };
            if ((_local_3.width * _local_5) > 4095)
            {
                (_local_5 = Math.max(1, (4095 / _local_3.width)));
            };
            if ((_local_3.height * _local_5) > 4095)
            {
                (_local_5 = Math.max(1, (4095 / _local_3.height)));
            };
            (_local_2.tx = _local_4.x);
            (_local_2.ty = _local_4.y);
            (_local_2.a = (_local_2.a * _local_5));
            (_local_2.b = (_local_2.b * _local_5));
            (_local_2.c = (_local_2.c * _local_5));
            (_local_2.d = (_local_2.d * _local_5));
            (_local_2.tx = (_local_2.tx * _local_5));
            (_local_2.ty = (_local_2.ty * _local_5));
            _local_6 = new BitmapData((_local_3.width * _local_5), (_local_3.height * _local_5), true, 0);
            _local_6.draw(_arg_1, _local_2, _arg_1.transform.colorTransform, null, null, true);
            _local_7 = new Bitmap(_local_6);
            (_local_7.smoothing = true);
            (_local_7.scaleX = (_local_7.scaleY = (1 / _local_5)));
            (_local_7.x = (_local_7.x - _local_4.x));
            (_local_7.y = (_local_7.y - _local_4.y));
            return (_local_7);
        }

        public function rasterize(_arg_1:MovieClip):void
        {
            this.movieClipRasterizeInner(_arg_1);
        }

        public function fixInputHeight(_arg_1:*):void
        {
            var _local_2:Number;
            if (_arg_1 == null)
            {
                return;
            };
            try
            {
                _local_2 = (_arg_1.getLineMetrics(0).height + 4);
                if (_arg_1.height < _local_2)
                {
                    (_arg_1.height = _local_2);
                };
            }
            catch(e:Error)
            {
            };
        }

        public function setGoldDisplay(_arg_1:*):void
        {
            var _local_2:*;
            try
            {
                _local_2 = this.ui.mcInterface.mcGold.strGold;
                (_local_2.text = String(_arg_1));
                this.fixInputHeight(_local_2);
                if (_local_2.width < (_local_2.textWidth + 4))
                {
                    (_local_2.width = (_local_2.textWidth + 4));
                };
            }
            catch(e:Error)
            {
            };
        }

        private function findComicSansEmbedded():String
        {
            var _local_1:Array;
            var _local_2:int;
            var _local_3:Font;
            if (this.csFontChecked)
            {
                return (this.csFontName);
            };
            (this.csFontChecked = true);
            _local_1 = Font.enumerateFonts(false);
            _local_2 = 0;
            while (_local_2 < _local_1.length)
            {
                _local_3 = _local_1[_local_2];
                if (_local_3.fontType == FontType.EMBEDDED)
                {
                    if (((_local_3.fontName == "Comic Sans MS") && (_local_3.fontStyle == FontStyle.REGULAR)))
                    {
                        (this.csFontName = _local_3.fontName);
                        return (this.csFontName);
                    };
                };
                _local_2++;
            };
            _local_2 = 0;
            while (_local_2 < _local_1.length)
            {
                (_local_3 = _local_1[_local_2]);
                if (_local_3.fontType == FontType.EMBEDDED)
                {
                    if (_local_3.fontName.toLowerCase().indexOf("comic") > -1)
                    {
                        (this.csFontName = _local_3.fontName);
                        return (this.csFontName);
                    };
                };
                _local_2++;
            };
            trace("[UI] Comic Sans: no embedded font found, falling back to device font");
            return (null);
        }

        public function applyComicSansPname(_arg_1:*, _arg_2:Boolean):void
        {
            var _local_3:String;
            var _local_4:Array;
            var _local_5:int;
            var _local_6:*;
            var _local_7:String;
            var _local_8:TextFormat;
            var _local_9:TextFormat;
            var _local_10:TextFormat;
            var _local_11:Object;
            var _local_12:TextFormat;
            var _local_13:TextFormat;
            if (!_arg_1)
            {
                return;
            };
            _local_3 = ((_arg_2) ? this.findComicSansEmbedded() : null);
            _local_4 = ["ti", "tg", "typ"];
            _local_5 = 0;
            while (_local_5 < _local_4.length)
            {
                _local_6 = _arg_1[_local_4[_local_5]];
                if (_local_6)
                {
                    _local_7 = ("_csOrig_" + _local_4[_local_5]);
                    if (_arg_2)
                    {
                        if (_arg_1[_local_7] == null)
                        {
                            _local_10 = _local_6.defaultTextFormat;
                            (_arg_1[_local_7] = {
                                "font":_local_10.font,
                                "bold":_local_10.bold,
                                "italic":_local_10.italic,
                                "embed":_local_6.embedFonts
                            });
                        };
                        (_local_6.embedFonts = (!(_local_3 == null)));
                        _local_8 = _local_6.defaultTextFormat;
                        (_local_8.font = ((_local_3 != null) ? _local_3 : "Comic Sans MS"));
                        (_local_8.bold = false);
                        (_local_8.italic = false);
                        (_local_6.defaultTextFormat = _local_8);
                        _local_9 = new TextFormat();
                        (_local_9.font = _local_8.font);
                        (_local_9.bold = false);
                        (_local_9.italic = false);
                        _local_6.setTextFormat(_local_9);
                        this.fixInputHeight(_local_6);
                    }
                    else
                    {
                        if (_arg_1[_local_7] != null)
                        {
                            _local_11 = _arg_1[_local_7];
                            (_local_6.embedFonts = (_local_11.embed == true));
                            _local_12 = _local_6.defaultTextFormat;
                            (_local_12.font = _local_11.font);
                            (_local_12.bold = _local_11.bold);
                            (_local_12.italic = _local_11.italic);
                            (_local_6.defaultTextFormat = _local_12);
                            _local_13 = new TextFormat();
                            (_local_13.font = _local_11.font);
                            (_local_13.bold = _local_11.bold);
                            (_local_13.italic = _local_11.italic);
                            _local_6.setTextFormat(_local_13);
                            this.fixInputHeight(_local_6);
                        };
                    };
                };
                _local_5++;
            };
        }

        public function movieClipRasterizeInner(_arg_1:MovieClip):void
        {
            var _local_2:uint;
            var _local_3:MovieClip;
            var _local_4:Sprite;
            var _local_5:*;
            _local_2 = 0;
            for (;_local_2 < _arg_1.numChildren;_local_2++)
            {
                if ((_arg_1.getChildAt(_local_2) is MovieClip))
                {
                    try
                    {
                        _local_3 = (_arg_1.getChildAt(_local_2) as MovieClip);
                        if (_local_3.visible == false) continue;
                        (_local_3.getChildAt(0).visible = false);
                        _local_4 = new Sprite();
                        (_local_4.name = "rasterWrap");
                        _local_4.addChild(this.rasterizePart(_local_3.getChildAt(0)));
                        _local_5 = _local_3.addChildAt(_local_4, 0);
                        this.movieClipRasterizeInner((_arg_1.getChildAt(_local_2) as MovieClip));
                    }
                    catch(exception)
                    {
                    };
                };
            };
        }

        public function derasterize(_arg_1:MovieClip):void
        {
            var _local_2:int;
            var _local_3:MovieClip;
            var _local_4:Boolean;
            var _local_5:Sprite;
            var _local_6:Bitmap;
            _local_2 = (_arg_1.numChildren - 1);
            while (_local_2 >= 0)
            {
                if ((_arg_1.getChildAt(_local_2) is MovieClip))
                {
                    try
                    {
                        _local_3 = (_arg_1.getChildAt(_local_2) as MovieClip);
                        this.derasterize(_local_3);
                        _local_4 = false;
                        while (((_local_3.numChildren > 0) && (_local_3.getChildAt(0).name == "rasterWrap")))
                        {
                            _local_5 = (_local_3.getChildAt(0) as Sprite);
                            _local_3.removeChildAt(0);
                            (_local_4 = true);
                            while (((!(_local_5 == null)) && (_local_5.numChildren > 0)))
                            {
                                _local_6 = (_local_5.getChildAt(0) as Bitmap);
                                _local_5.removeChildAt(0);
                                if (((!(_local_6 == null)) && (!(_local_6.bitmapData == null))))
                                {
                                    _local_6.bitmapData.dispose();
                                };
                            };
                        };
                        if (((_local_4) && (_local_3.numChildren > 0)))
                        {
                            (_local_3.getChildAt(0).visible = true);
                        };
                    }
                    catch(exception)
                    {
                    };
                };
                _local_2--;
            };
        }

        public function getQuestValidationString(_arg_1:Object):String
        {
            var _local_2:int;
            var _local_3:*;
            var _local_4:int;
            var _local_5:*;
            var _local_6:String;
            var _local_7:int;
            var _local_8:Object;
            var _local_9:int;
            var _local_10:int;
            var _local_11:*;
            if (((!(_arg_1.sField == null)) && (!(this.world.getAchievement(_arg_1.sField, _arg_1.iIndex) == 0))))
            {
                if (_arg_1.sField == "im0")
                {
                    return ("Monthly Quests are only available once per month.");
                };
                if (_arg_1.sField == "iw0")
                {
                    return ("Weekly Quests are only available once per week.");
                };
                return ("Daily Quests are only available once per day.");
            };
            if (((_arg_1.bUpg == 1) && (!(this.world.myAvatar.isUpgraded()))))
            {
                return ("Upgrade is required for this quest!");
            };
            if (((_arg_1.iSlot >= 0) && (this.world.getQuestValue(_arg_1.iSlot) < (_arg_1.iValue - 1))))
            {
                return ("Quest has not been unlocked!");
            };
            if (_arg_1.iLvl > this.world.myAvatar.objData.intLevel)
            {
                return (("Unlocks at Level " + _arg_1.iLvl) + ".");
            };
            if (((_arg_1.iClass > 0) && (this.world.myAvatar.getCPByID(_arg_1.iClass) < _arg_1.iReqCP)))
            {
                _local_2 = this.getRankFromPoints(_arg_1.iReqCP);
                _local_3 = (_arg_1.iReqCP - this.arrRanks[(_local_2 - 1)]);
                if (_local_3 > 0)
                {
                    return (((((("Requires " + _local_3) + " Class Points on ") + _arg_1.sClass) + ", Rank ") + _local_2) + ".");
                };
                return (((("Requires " + _arg_1.sClass) + ", Rank ") + _local_2) + ".");
            };
            if (((_arg_1.FactionID > 1) && (this.world.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep)))
            {
                _local_4 = this.getRankFromPoints(_arg_1.iReqRep);
                _local_5 = (_arg_1.iReqRep - this.arrRanks[(_local_4 - 1)]);
                if (_local_5 > 0)
                {
                    return (((((("Requires " + _local_5) + " Reputation for ") + _arg_1.sFaction) + ", Rank ") + _local_4) + ".");
                };
                return (((("Requires " + _arg_1.sFaction) + ", Rank ") + _local_4) + ".");
            };
            if (((!(_arg_1.reqd == null)) && (!(this.hasRequiredItemsForQuest(_arg_1)))))
            {
                _local_6 = "Required Item(s): ";
                _local_7 = 0;
                while (_local_7 < _arg_1.reqd.length)
                {
                    _local_8 = this.world.invTree[_arg_1.reqd[_local_7].ItemID];
                    _local_9 = _arg_1.reqd[_local_7].iQty;
                    if (_local_8.sES == "ar")
                    {
                        _local_10 = this.getRankFromPoints(_local_9);
                        _local_11 = (_local_9 - this.arrRanks[(_local_10 - 1)]);
                        if (_local_11 > 0)
                        {
                            (_local_6 = (_local_6 + (_local_11 + " Class Points on ")));
                        };
                        (_local_6 = (_local_6 + ((_local_8.sName + ", Rank ") + _local_10)));
                    }
                    else
                    {
                        (_local_6 = (_local_6 + _local_8.sName));
                        if (_local_9 > 1)
                        {
                            (_local_6 = (_local_6 + ("x" + _local_9)));
                        };
                    };
                    (_local_6 = (_local_6 + ", "));
                    _local_7++;
                };
                (_local_6 = (_local_6.substr(0, (_local_6.length - 2)) + "."));
                return (_local_6);
            };
            return ("");
        }

        private function hasRequiredItemsForQuest(_arg_1:Object):Boolean
        {
            var _local_2:int;
            var _local_3:*;
            var _local_4:int;
            if (((!(_arg_1.reqd == null)) && (_arg_1.reqd.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < _arg_1.reqd.length)
                {
                    _local_3 = _arg_1.reqd[_local_2].ItemID;
                    _local_4 = int(_arg_1.reqd[_local_2].iQty);
                    if (((this.world.invTree[_local_3] == null) || (int(this.world.invTree[_local_3].iQty) < _local_4)))
                    {
                        return (false);
                    };
                    _local_2++;
                };
            };
            return (true);
        }

        public function xTryMe(_arg_1:Object):*
        {
            var _local_2:String;
            switch (_arg_1.sES)
            {
                case "Weapon":
                case "he":
                case "ba":
                case "pe":
                case "ar":
                case "co":
                case "mi":
                    _local_2 = _arg_1.sES;
                    (_local_2 = ((_local_2 == "ar") ? "co" : _local_2));
                    if (_local_2 == "pe")
                    {
                        if (this.world.myAvatar.objData.eqp["pe"])
                        {
                            this.world.myAvatar.unloadPet();
                        };
                    };
                    if (!this.world.myAvatar.objData.eqp[_local_2])
                    {
                        (this.world.myAvatar.objData.eqp[_local_2] = {});
                        (this.world.myAvatar.objData.eqp[_local_2].wasCreated = true);
                    };
                    if (((this.world.myAvatar.objData.eqp[_local_2].isPreview) || (this.world.myAvatar.objData.eqp[_local_2].wasCreated)))
                    {
                        if (((this.world.myAvatar.objData.eqp[_local_2].sFile == _arg_1.sFile) && (this.world.myAvatar.objData.eqp[_local_2].sType == _arg_1.sType)))
                        {
                            if (this.world.myAvatar.objData.eqp[_local_2].wasCreated)
                            {
                                delete this.world.myAvatar.objData.eqp[_local_2];
                                this.world.myAvatar.unloadMovieAtES(_local_2);
                            }
                            else
                            {
                                if (this.world.myAvatar.objData.eqp[_local_2].isPreview)
                                {
                                    if (_local_2 == "pe")
                                    {
                                        if (this.world.myAvatar.objData.eqp["pe"])
                                        {
                                            this.world.myAvatar.unloadPet();
                                        };
                                    };
                                    (this.world.myAvatar.objData.eqp[_local_2].sType = this.world.myAvatar.objData.eqp[_local_2].oldType);
                                    (this.world.myAvatar.objData.eqp[_local_2].sFile = this.world.myAvatar.objData.eqp[_local_2].oldFile);
                                    (this.world.myAvatar.objData.eqp[_local_2].sLink = this.world.myAvatar.objData.eqp[_local_2].oldLink);
                                    this.world.myAvatar.loadMovieAtES(_local_2, this.world.myAvatar.objData.eqp[_local_2].oldFile, this.world.myAvatar.objData.eqp[_local_2].oldLink);
                                    (this.world.myAvatar.objData.eqp[_local_2].isPreview = null);
                                };
                            };
                            return;
                        };
                    };
                    if (!this.world.myAvatar.objData.eqp[_local_2].isPreview)
                    {
                        (this.world.myAvatar.objData.eqp[_local_2].isPreview = true);
                        if (!this.world.myAvatar.objData.eqp[_local_2].isShowable)
                        {
                            if (("sType" in _arg_1))
                            {
                                (this.world.myAvatar.objData.eqp[_local_2].oldType = this.world.myAvatar.objData.eqp[_local_2].sType);
                            };
                            (this.world.myAvatar.objData.eqp[_local_2].oldFile = this.world.myAvatar.objData.eqp[_local_2].sFile);
                            (this.world.myAvatar.objData.eqp[_local_2].oldLink = this.world.myAvatar.objData.eqp[_local_2].sLink);
                        };
                    };
                    if (("sType" in _arg_1))
                    {
                        (this.world.myAvatar.objData.eqp[_local_2].sType = _arg_1.sType);
                    };
                    (this.world.myAvatar.objData.eqp[_local_2].sFile = ((_arg_1.sFile == "undefined") ? "" : _arg_1.sFile));
                    (this.world.myAvatar.objData.eqp[_local_2].sLink = _arg_1.sLink);
                    this.world.myAvatar.loadMovieAtES(_local_2, _arg_1.sFile, _arg_1.sLink);
                    if (((_local_2 == "pe") && (!(_arg_1.sName.indexOf("Bank Pet") == -1))))
                    {
                        this.petDisable.addEventListener(TimerEvent.TIMER, this.onPetDisable, false, 0, true);
                        this.petDisable.start();
                    };
                    (this.hasPreviewed = true);
                    return;
            };
        }

        internal function onPetDisable(_arg_1:TimerEvent):void
        {
            if (!this.world.myAvatar.petMC.mcChar)
            {
                return;
            };
            (this.world.myAvatar.petMC.mcChar.mouseEnabled = false);
            (this.world.myAvatar.petMC.mcChar.mouseChildren = false);
            (this.world.myAvatar.petMC.mcChar.enabled = false);
            this.petDisable.reset();
            this.petDisable.removeEventListener(TimerEvent.TIMER, this.onPetDisable);
        }

        public function showPortrait(_arg_1:Avatar):*
        {
            if (this.litePreference.data.bHideUI)
            {
                return;
            };
            this.showPortraitBox(_arg_1, this.ui.mcPortrait);
            this.world.updatePortrait(_arg_1);
            (this.ui.iconQuest.visible = true);
            (this.ui.monsterIcon.visible = true);
            if (this.mailHub != null)
            {
                this.mailHub.placeHud();
            };
        }

        public function hidePortrait():void
        {
            (this.ui.monsterIcon.visible = false);
            (this.ui.mcPortrait.visible = false);
            (this.ui.iconQuest.visible = false);
            if (this.mailHub != null)
            {
                this.mailHub.placeHud();
            };
        }

        public function showPortraitTarget(_arg_1:Avatar):*
        {
            if (this.litePreference.data.bHideUI)
            {
                return;
            };
            this.showPortraitBox(((Number(this.world.objExtra["bChar"]) == 1) ? this.world.myAvatar : _arg_1), this.ui.mcPortraitTarget);
            (this.ui.mcPortraitTarget.pvpIcon.visible = this.world.bPvP);
            this.world.updatePortrait(_arg_1);
            (this.ui.btnTargetPortraitClose.visible = true);
        }

        public function hidePortraitTarget():void
        {
            var _local_1:MovieClip;
            var _local_2:DisplayObject;
            _local_1 = (this.ui.mcPortraitTarget.mcHead as MovieClip);
            (_local_2 = _local_1.head.getChildByName("face"));
            if (_local_2 != null)
            {
                _local_1.head.removeChild(_local_2);
            };
            while (_local_1.backhair.numChildren > 0)
            {
                _local_1.backhair.removeChildAt(0);
            };
            while (_local_1.head.hair.numChildren > 0)
            {
                _local_1.head.hair.removeChildAt(0);
            };
            while (_local_1.head.helm.numChildren > 0)
            {
                _local_1.head.helm.removeChildAt(0);
            };
            (this.ui.mcPortraitTarget.visible = false);
            (this.ui.btnTargetPortraitClose.visible = false);
        }

        public function showPortraitBox(avt:Avatar, mcPortraitBox:MovieClip):*
        {
            var AssetClass:Class;
            var mc:MovieClip;
            var child:DisplayObject;
            var bBackHair:Boolean;
            var sSkinLink:String;
            var AssetClass2:Class;
            mc = (mcPortraitBox.mcHead as MovieClip);
            bBackHair = false;
            (mcPortraitBox.pAV = avt);
            if (avt.npcType == "monster")
            {
                (AssetClass = this.world.getClass(("mcHead" + avt.objData.strLinkage)));
                (child = mc.head.getChildByName("face"));
                if (child != null)
                {
                    mc.head.removeChild(child);
                };
                (mc.head.addChildAt(new (AssetClass)(), 0).name = "face");
                (mc.head.hair.visible = false);
                (mc.head.helm.visible = false);
                (mc.backhair.visible = false);
            }
            else
            {
                try
                {
                    sSkinLink = avt.objData.eqp.ar.sLink;
                    if (avt.objData.eqp.co != null)
                    {
                        (sSkinLink = avt.objData.eqp.co.sLink);
                    };
                    (AssetClass = this.world.getClass(((sSkinLink + avt.objData.strGender) + "Head")));
                    (child = mc.head.getChildByName("face"));
                    if (child != null)
                    {
                        mc.head.removeChild(child);
                    };
                    (mc.head.addChildAt(new (AssetClass)(), 0).name = "face");
                }
                catch(err:Error)
                {
                    (AssetClass = world.getClass(("mcHead" + avt.objData.strGender)));
                    (child = mc.head.getChildByName("face"));
                    if (child != null)
                    {
                        mc.head.removeChild(child);
                    };
                    (mc.head.addChildAt(new (AssetClass)(), 0).name = "face");
                };
                (AssetClass = this.world.getClass(((avt.objData.strHairName + avt.objData.strGender) + "Hair")));
                while (mc.head.hair.numChildren > 0)
                {
                    mc.head.hair.removeChildAt(0);
                };
                try
                {
                    mc.head.hair.addChild(new (AssetClass)());
                }
                catch(e:Error)
                {
                };
                (mc.head.hair.visible = true);
                try
                {
                    (AssetClass = this.world.getClass(((avt.objData.strHairName + avt.objData.strGender) + "HairBack")));
                    while (mc.backhair.numChildren > 0)
                    {
                        mc.backhair.removeChildAt(0);
                    };
                    mc.backhair.addChild(new (AssetClass)());
                    (mc.backhair.visible = true);
                    (bBackHair = true);
                }
                catch(err:Error)
                {
                    (mc.backhair.visible = false);
                };
                if (((!(avt.objData.eqp.he == null)) && (!(avt.objData.eqp.he.sLink == null))))
                {
                    try
                    {
                        (AssetClass = this.world.getClass(avt.objData.eqp.he.sLink));
                        AssetClass2 = (this.world.getClass((avt.objData.eqp.he.sLink + "_backhair")) as Class);
                        while (mc.head.helm.numChildren > 0)
                        {
                            mc.head.helm.removeChildAt(0);
                        };
                        mc.head.helm.addChild(new (AssetClass)());
                        (mc.head.helm.visible = avt.dataLeaf.showHelm);
                        (mc.head.hair.visible = (!(mc.head.helm.visible)));
                        if (AssetClass2 != null)
                        {
                            if (avt.dataLeaf.showHelm)
                            {
                                if (mc.backhair.numChildren > 0)
                                {
                                    mc.backhair.removeChildAt(0);
                                };
                                (mc.backhair.visible = true);
                                mc.backhair.addChild(new (AssetClass2)());
                            };
                        }
                        else
                        {
                            (mc.backhair.visible = ((mc.head.hair.visible) && (bBackHair)));
                        };
                    }
                    catch(err:Error)
                    {
                        (mc.head.helm.visible = false);
                    };
                }
                else
                {
                    (mc.head.helm.visible = false);
                };
            };
            (mcPortraitBox.visible = true);
            this.ui.mcPortrait.iconDrops.initRoot(this);
            (this.ui.mcPortrait.iconDrops.visible = ((this.litePreference.data.bCustomDrops) && (!(Mobile.useDropTray))));
        }

        public function oniconQuestClick(_arg_1:MouseEvent):void
        {
            if (this.litePreference.data.bQuestPin)
            {
                if (_arg_1.shiftKey)
                {
                    this.ui.mcQTracker.toggle();
                    return;
                };
                this.world.showQuests(this.pinnedQuests, "q");
            }
            else
            {
                this.ui.mcQTracker.toggle();
            };
        }

        public function organizeBoostIcons():void
        {
            BoostTray.layout(this);
        }

        public function manageXPBoost(_arg_1:Object):void
        {
            var _local_2:*;
            var _local_3:*;
            (this.ui.mcPortrait.iconBoostXP.visible = (_arg_1.op == "+"));
            this.organizeBoostIcons();
            if (_arg_1.op == "+")
            {
                (this.world.myAvatar.objData.iBoostXP = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostXP.boostTS = new Date().getTime());
                (this.ui.mcPortrait.iconBoostXP.iBoostXP = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostXP.bShowShop = _arg_1.bShowShop);
                this.addUpdate("You have activated the Experience Boost!  All Experience rewards are doubled while the effect holds.");
                this.chatF.pushMsg("server", (("You have activated the Experience Boost!  All Experience rewards are doubled while the effect holds. " + Math.ceil((_arg_1.iSecsLeft / 60))) + " minute(s) remaining."), "SERVER", "", 0);
            }
            else
            {
                delete this.world.myAvatar.objData.iBoostXP;
                delete this.ui.mcPortrait.iconBoostXP.boostTS;
                delete this.ui.mcPortrait.iconBoostXP.iBoostXP;
                this.addUpdate("The Experience Boost has faded!  Experience rewards are no longer doubled.");
                this.chatF.pushMsg("server", "The Experience Boost has faded!  Experience rewards are no longer doubled.", "SERVER", "", 0);
                if (((!(this.ui.mcPortrait.iconBoostXP.bShowShop == null)) && (this.ui.mcPortrait.iconBoostXP.bShowShop)))
                {
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    (_local_3.strBody = "Your Experience Boost has faded!\tExperience rewards are no longer doubled.  Would you like to purchase a new Experience Boost?");
                    (_local_3.params = {});
                    (_local_3.callback = this.openExpBoostStore);
                    (_local_3.glow = "red,medium");
                    this.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                };
            };
        }

        public function manageGBoost(_arg_1:Object):void
        {
            var _local_2:*;
            var _local_3:*;
            (this.ui.mcPortrait.iconBoostG.visible = (_arg_1.op == "+"));
            this.organizeBoostIcons();
            if (_arg_1.op == "+")
            {
                (this.world.myAvatar.objData.iBoostG = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostG.boostTS = new Date().getTime());
                (this.ui.mcPortrait.iconBoostG.iBoostG = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostG.bShowShop = _arg_1.bShowShop);
                this.addUpdate("You have activated the Gold Boost!  All Gold rewards are doubled while the effect holds.");
                this.chatF.pushMsg("server", (("You have activated the Gold Boost!  All Gold rewards are doubled while the effect holds. " + Math.ceil((_arg_1.iSecsLeft / 60))) + " minute(s) remaining."), "SERVER", "", 0);
            }
            else
            {
                delete this.world.myAvatar.objData.iBoostG;
                delete this.ui.mcPortrait.iconBoostG.boostTS;
                delete this.ui.mcPortrait.iconBoostG.iBoostG;
                this.addUpdate("The Gold Boost has faded!  Gold rewards are no longer doubled.");
                this.chatF.pushMsg("server", "The Gold Boost has faded!  Gold rewards are no longer doubled.", "SERVER", "", 0);
                if (((!(this.ui.mcPortrait.iconBoostG.bShowShop == null)) && (this.ui.mcPortrait.iconBoostG.bShowShop)))
                {
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    (_local_3.strBody = "Your Gold Boost has faded!  Gold rewards are no longer doubled.  Would you like to purchase a new Gold Boost?");
                    (_local_3.params = {});
                    (_local_3.callback = this.openExpBoostStore);
                    (_local_3.glow = "red,medium");
                    this.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                };
            };
        }

        public function manageRepBoost(_arg_1:Object):void
        {
            var _local_2:*;
            var _local_3:*;
            (this.ui.mcPortrait.iconBoostRep.visible = (_arg_1.op == "+"));
            this.organizeBoostIcons();
            if (_arg_1.op == "+")
            {
                (this.world.myAvatar.objData.iBoostRep = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostRep.boostTS = new Date().getTime());
                (this.ui.mcPortrait.iconBoostRep.iBoostRep = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostRep.bShowShop = _arg_1.bShowShop);
                this.addUpdate("You have activated the Reputation Boost!  All Reputation rewards are doubled while the effect holds.");
                this.chatF.pushMsg("server", (("You have activated the Reputation Boost!  All Reputation rewards are doubled while the effect holds. " + Math.ceil((_arg_1.iSecsLeft / 60))) + " minute(s) remaining."), "SERVER", "", 0);
            }
            else
            {
                delete this.world.myAvatar.objData.iBoostRep;
                delete this.ui.mcPortrait.iconBoostRep.boostTS;
                delete this.ui.mcPortrait.iconBoostRep.iBoostRep;
                this.addUpdate("The Reputation Boost has faded!  Reputation rewards are no longer doubled.");
                this.chatF.pushMsg("server", "The Reputation Boost has faded!  Reputation rewards are no longer doubled.", "SERVER", "", 0);
                if (((!(this.ui.mcPortrait.iconBoostRep.bShowShop == null)) && (this.ui.mcPortrait.iconBoostRep.bShowShop)))
                {
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    (_local_3.strBody = "Your Reputation Boost has faded!\tReputation rewards are no longer doubled.  Would you like to purchase a new Reputation Boost?");
                    (_local_3.params = {});
                    (_local_3.callback = this.openExpBoostStore);
                    (_local_3.glow = "red,medium");
                    this.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                };
            };
        }

        public function manageCPBoost(_arg_1:Object):void
        {
            var _local_2:*;
            var _local_3:*;
            (this.ui.mcPortrait.iconBoostCP.visible = (_arg_1.op == "+"));
            this.organizeBoostIcons();
            if (_arg_1.op == "+")
            {
                (this.world.myAvatar.objData.iBoostCP = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostCP.boostTS = new Date().getTime());
                (this.ui.mcPortrait.iconBoostCP.iBoostCP = _arg_1.iSecsLeft);
                (this.ui.mcPortrait.iconBoostCP.bShowShop = _arg_1.bShowShop);
                this.addUpdate("You have activated the ClassPoint Boost!  All ClassPoint rewards are doubled while the effect holds.");
                this.chatF.pushMsg("server", (("You have activated the ClassPoint Boost!  All ClassPoint rewards are doubled while the effect holds. " + Math.ceil((_arg_1.iSecsLeft / 60))) + " minute(s) remaining."), "SERVER", "", 0);
            }
            else
            {
                delete this.world.myAvatar.objData.iBoostCP;
                delete this.ui.mcPortrait.iconBoostCP.boostTS;
                delete this.ui.mcPortrait.iconBoostCP.iBoostCP;
                this.addUpdate("The ClassPoint Boost has faded!  ClassPoint rewards are no longer doubled.");
                this.chatF.pushMsg("server", "The ClassPoint Boost has faded!  ClassPoint rewards are no longer doubled.", "SERVER", "", 0);
                if (((!(this.ui.mcPortrait.iconBoostCP.bShowShop == null)) && (this.ui.mcPortrait.iconBoostCP.bShowShop)))
                {
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    (_local_3.strBody = "Your ClassPoint Boost has faded!\tClassPoint rewards are no longer doubled.  Would you like to purchase a new ClassPoint Boost?");
                    (_local_3.params = {});
                    (_local_3.callback = this.openExpBoostStore);
                    (_local_3.glow = "red,medium");
                    this.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                };
            };
        }

        public function oniconBoostXPOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:int;
            var _local_6:String;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = new Date().getTime();
            _local_4 = Math.max(((_local_2.boostTS + (_local_2.iBoostXP * 1000)) - _local_3), 0);
            _local_5 = 0;
            _local_6 = "All Experience gains are doubled.\n";
            if (_local_4 < 120000)
            {
                (_local_5 = int(Math.floor((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minute(s), "))));
                (_local_5 = int(Math.round(((_local_4 % 60000) / 1000))));
                (_local_6 = (_local_6 + String((_local_5 + " second(s) remaining."))));
            }
            else
            {
                (_local_5 = int(Math.round((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minutes remaining."))));
            };
            this.ui.ToolTip.openWith({"str":_local_6});
        }

        public function oniconBoostGoldOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:int;
            var _local_6:String;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = new Date().getTime();
            _local_4 = Math.max(((_local_2.boostTS + (_local_2.iBoostG * 1000)) - _local_3), 0);
            _local_5 = 0;
            _local_6 = "All Gold gains are doubled.\n";
            if (_local_4 < 120000)
            {
                (_local_5 = int(Math.floor((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minute(s), "))));
                (_local_5 = int(Math.round(((_local_4 % 60000) / 1000))));
                (_local_6 = (_local_6 + String((_local_5 + " second(s) remaining."))));
            }
            else
            {
                (_local_5 = int(Math.round((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minutes remaining."))));
            };
            this.ui.ToolTip.openWith({"str":_local_6});
        }

        public function oniconBoostRepOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:int;
            var _local_6:String;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = new Date().getTime();
            _local_4 = Math.max(((_local_2.boostTS + (_local_2.iBoostRep * 1000)) - _local_3), 0);
            _local_5 = 0;
            _local_6 = "All Reputation gains are doubled.\n";
            if (_local_4 < 120000)
            {
                (_local_5 = int(Math.floor((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minute(s), "))));
                (_local_5 = int(Math.round(((_local_4 % 60000) / 1000))));
                (_local_6 = (_local_6 + String((_local_5 + " second(s) remaining."))));
            }
            else
            {
                (_local_5 = int(Math.round((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minutes remaining."))));
            };
            this.ui.ToolTip.openWith({"str":_local_6});
        }

        public function oniconBoostCPOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:int;
            var _local_6:String;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = new Date().getTime();
            _local_4 = Math.max(((_local_2.boostTS + (_local_2.iBoostCP * 1000)) - _local_3), 0);
            _local_5 = 0;
            _local_6 = "All ClassPoint gains are doubled.\n";
            if (_local_4 < 120000)
            {
                (_local_5 = int(Math.floor((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minute(s), "))));
                (_local_5 = int(Math.round(((_local_4 % 60000) / 1000))));
                (_local_6 = (_local_6 + String((_local_5 + " second(s) remaining."))));
            }
            else
            {
                (_local_5 = int(Math.round((_local_4 / 60000))));
                (_local_6 = (_local_6 + String((_local_5 + " minutes remaining."))));
            };
            this.ui.ToolTip.openWith({"str":_local_6});
        }

        public function openExpBoostStore(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.world.sendLoadShopRequest(184);
            };
        }

        public function oniconBoostOut(_arg_1:MouseEvent):void
        {
            this.ui.ToolTip.close();
        }

        public function updateXPBar():void
        {
            var _local_1:Number;
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            if ((((((this.ui == null) || (this.ui.mcInterface == null)) || (this.world == null)) || (this.world.myAvatar == null)) || (this.world.myAvatar.objData == null)))
            {
                return;
            };
            _local_1 = (this.world.myAvatar.objData.intExp / this.world.myAvatar.objData.intExpToLevel);
            (this.ui.mcInterface.mcXPBar.mcXP.scaleX = ((_local_1 > 1) ? 1 : _local_1));
            _local_2 = this.world.myAvatar.objData;
            _local_3 = _local_2.intExp;
            _local_4 = _local_2.intExpToLevel;
            _local_5 = int(((_local_3 / _local_4) * 100));
            if (_local_5 >= 100)
            {
                (_local_5 = 100);
            };
            (this.ui.mcInterface.mcXPBar.strXP.text = (((((((("Level " + this.world.myAvatar.objData.intLevel) + " : ") + _local_3) + " / ") + _local_4) + "  (") + _local_5) + "%)"));
            this.fixInputHeight(this.ui.mcInterface.mcXPBar.strXP);
        }

        public function xpBarMouseOver(_arg_1:MouseEvent):*
        {
            (MovieClip(_arg_1.currentTarget).strXP.visible = true);
        }

        public function xpBarMouseOut(_arg_1:MouseEvent):*
        {
            (MovieClip(_arg_1.currentTarget).strXP.visible = false);
        }

        public function updateRepBar():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:*;
            if ((((((this.ui == null) || (this.ui.mcInterface == null)) || (this.world == null)) || (this.world.myAvatar == null)) || (this.world.myAvatar.objData == null)))
            {
                return;
            };
            _local_1 = this.world.myAvatar.objData.iCurCP;
            _local_2 = this.world.myAvatar.objData.iCPToRank;
            if (_local_2 <= 0)
            {
                (this.ui.mcInterface.mcRepBar.mcRep.scaleX = 0.1);
                (this.ui.mcInterface.mcRepBar.mcRep.visible = false);
                (this.ui.mcInterface.mcRepBar.strRep.text = ((this.world.myAvatar.objData.strClassName + ", Rank ") + this.world.myAvatar.objData.iRank));
            }
            else
            {
                _local_3 = int(((_local_1 / _local_2) * 100));
                if (_local_3 >= 100)
                {
                    (_local_3 = 100);
                };
                (this.ui.mcInterface.mcRepBar.mcRep.scaleX = (_local_1 / _local_2));
                (this.ui.mcInterface.mcRepBar.mcRep.visible = true);
                (this.ui.mcInterface.mcRepBar.strRep.text = (((((((((this.world.myAvatar.objData.strClassName + ", Rank ") + this.world.myAvatar.objData.iRank) + " : ") + _local_1) + "/") + _local_2) + "  (") + _local_3) + "%)"));
            };
        }

        public function onRepBarMouseOver(_arg_1:MouseEvent):*
        {
            (MovieClip(_arg_1.currentTarget).strRep.visible = true);
        }

        public function onRepBarMouseOut(_arg_1:MouseEvent):*
        {
            (MovieClip(_arg_1.currentTarget).strRep.visible = false);
        }

        public function disabledDelay(_arg_1:TimerEvent):void
        {
        }

        public function actIconClick(_arg_1:MouseEvent):*
        {
            var _local_2:*;
            _local_2 = MovieClip(_arg_1.currentTarget).actObj;
            if (((!(_local_2.auto == null)) && (_local_2.auto == true)))
            {
                this.world.approachTarget();
            }
            else
            {
                this.world.testAction(_local_2);
            };
        }

        public function determineIndex(_arg_1:Number):Number
        {
            var _local_2:Number;
            _local_2 = 10;
            if (_arg_1 <= 3)
            {
                (_local_2 = _arg_1);
            }
            else
            {
                if (_arg_1 == 4)
                {
                    (_local_2 = 5);
                }
                else
                {
                    if (_arg_1 <= 6)
                    {
                        (_local_2 = 4);
                    };
                };
            };
            return (_local_2);
        }

        public function mergeProcs(_arg_1:Object):void
        {
            var _local_2:String;
            for (var _local_5:* in _arg_1)
            {
                _local_2 = _local_5;
                _local_5;
                (this.procInfo[_local_2] = _arg_1[_local_2]);
            };
        }

        public function procTipText(_arg_1:int):String
        {
            var _local_2:Object;
            var _local_3:String;
            var _local_4:Number;
            _local_2 = this.procInfo[String(_arg_1)];
            if (_local_2 == null)
            {
                return ("<b>No skill info for this trait.</b>");
            };
            _local_3 = (("<b>" + _local_2.nam) + "</b>\n");
            _local_4 = Number(_local_2.pct);
            if (_local_4 > 0)
            {
                (_local_3 = (_local_3 + (((("<font color='#007A00'>" + (Math.round((_local_4 * 10)) / 10)) + "% chance") + ((PROC_SLOTS[_local_2.ref] != null) ? (" on " + PROC_SLOTS[_local_2.ref]) : "")) + "</font>\n")));
            };
            return (_local_3 + this.skillTipBody(_local_2));
        }

        public function skillTipBody(_arg_1:Object):String
        {
            var _local_2:String;
            _local_2 = "";
            if (_arg_1.desc != null)
            {
                (_arg_1.desc = String(_arg_1.desc).replace(this.regExLineSpace, "\n"));
            };
            if (_arg_1.typ != "passive")
            {
                if (_arg_1.mp > 0)
                {
                    (_local_2 = (_local_2 + (("<font color='#0033AA'>" + _arg_1.mp) + "</font> mana, ")));
                };
                (_local_2 = (_local_2 + ((("<font color='#AA3300'>" + (_arg_1.cd / 1000)) + "</font> sec cooldown") + "\n")));
            };
            switch (_arg_1.typ)
            {
                case "p":
                case "ph":
                case "aa":
                    (_local_2 = (_local_2 + "Physical"));
                    break;
                case "m":
                    (_local_2 = (_local_2 + "Magical"));
                    break;
                case "ma":
                    (_local_2 = (_local_2 + "True Damage"));
                    break;
                case "pm":
                case "mp":
                    (_local_2 = (_local_2 + "Hybrid"));
                    break;
                case "passive":
                    (_local_2 = (_local_2 + "<font color='#0033AA'>Passive Ability</font>"));
                    break;
            };
            (_local_2 = (_local_2 + "\n"));
            if (_arg_1.typ != "passive")
            {
                if (_arg_1.range <= 301)
                {
                    (_local_2 = (_local_2 + "A <font color='#AA3300'>short range</font> "));
                }
                else
                {
                    if (_arg_1.range >= 3000)
                    {
                        (_local_2 = (_local_2 + "An <font color='#0033AA'>infinite range</font> "));
                    }
                    else
                    {
                        if (_arg_1.range >= 808)
                        {
                            (_local_2 = (_local_2 + "A <font color='#0033AA'>long range</font> "));
                        }
                        else
                        {
                            (_local_2 = (_local_2 + "A <font color='#AA3300'>medium range</font> "));
                        };
                    };
                };
                if (!_arg_1.damage)
                {
                    (_local_2 = (_local_2 + "status skill that applies to "));
                }
                else
                {
                    (_local_2 = (_local_2 + ((((_arg_1.damage < 0) ? "skill" : "attack") + " that ") + ((_arg_1.damage < 0) ? "heals " : "deals damage to "))));
                };
                if (_arg_1.tgt == "f")
                {
                    (_local_2 = (_local_2 + ("<font color='#0033AA'>" + ((_arg_1.tgtMax) || (1)))));
                    (_local_2 = (_local_2 + ((_arg_1.tgtMax > 1) ? " friendly targets.</font>" : " target.</font>")));
                }
                else
                {
                    if (_arg_1.tgt == "s")
                    {
                        (_local_2 = (_local_2 + "<font color='#0033AA'>yourself.</font>"));
                    }
                    else
                    {
                        (_local_2 = (_local_2 + ("<font color='#AA3300'>" + ((_arg_1.tgtMax) || (1)))));
                        (_local_2 = (_local_2 + ((_arg_1.tgtMax > 1) ? " hostile targets.</font>" : " target.</font>")));
                    };
                };
                (_local_2 = (_local_2 + "\n\n"));
            };
            if (((!(_arg_1.sArg2 == null)) && (!(_arg_1.sArg2 == ""))))
            {
                (_local_2 = (_local_2 + _arg_1.sArg2));
            }
            else
            {
                if (_arg_1.desc != null)
                {
                    (_local_2 = (_local_2 + _arg_1.desc));
                };
            };
            return (_local_2);
        }

        public function actIconOver(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip;
            var _local_3:*;
            var _local_4:String;
            _local_2 = MovieClip(_arg_1.currentTarget);
            if (((this.uoPref.bTT) || (!(this.world.myAvatar.dataLeaf.intState == 2))))
            {
                if (_local_2.item == null)
                {
                    _local_3 = _local_2.actObj;
                    if (_local_3 != null)
                    {
                        _local_4 = (("<b>" + _local_3.nam) + "</b>\n");
                        if (!_local_3.isOK)
                        {
                            (_local_4 = (_local_4 + (("<font color='#FF0000'>Unlocks at Rank " + String(this.determineIndex(_local_2.actionIndex))) + "!</font>\n")));
                        };
                        (_local_4 = (_local_4 + this.skillTipBody(_local_3)));
                        this.ui.ToolTip.openWith({
                            "str":_local_4,
                            "lowerright":true
                        });
                    };
                }
                else
                {
                    this.ui.ToolTip.openWith({
                        "str":(((((_local_2.item.sName + "\n") + "<font color='#AA3300'>") + (_local_2.actObj.cd / 1000)) + "</font> sec cooldown\n") + _local_2.item.sDesc),
                        "lowerright":true
                    });
                };
            };
        }

        public function actIconOut(_arg_1:MouseEvent):*
        {
            var _local_2:*;
            _local_2 = MovieClip(stage.getChildAt(0)).ui.ToolTip;
            _local_2.close();
        }

        public function portraitClick(_arg_1:MouseEvent):*
        {
            var _local_2:*;
            var _local_3:*;
            _local_2 = MovieClip(_arg_1.currentTarget);
            if (_local_2.pAV.npcType == "player")
            {
                _local_3 = {};
                (_local_3.ID = _local_2.pAV.objData.CharID);
                (_local_3.strUsername = _local_2.pAV.objData.strUsername);
                if (_local_2.pAV != this.world.myAvatar)
                {
                    this.ui.cMenu.fOpenWith("user", _local_3);
                }
                else
                {
                    this.ui.cMenu.fOpenWith("self", _local_3);
                };
            }
            else
            {
                if (_local_2.pAV.npcType == "monster")
                {
                    (_local_3 = {});
                    (_local_3.ID = _local_2.pAV.objData.MonMapID);
                    (_local_3.strUsername = _local_2.pAV.objData.strMonName);
                    (_local_3.target = this.world.getMonster(_local_3.ID).pMC);
                    this.ui.cMenu.fOpenWith("mons", _local_3);
                };
            };
        }

        private function onTargetPortraitCloseClick(_arg_1:MouseEvent):void
        {
            this.world.cancelTarget();
        }

        private function onBtnMonsterClick(_arg_1:MouseEvent):void
        {
            this.world.toggleMonsters();
        }

        public function showMap():void
        {
            (this.ui.mcInterface.mcMenu.mcMenuButtons.visible = true);
            this.ui.mcPopup.fOpen("Map");
        }

        public function logout():void
        {
            try
            {
                if (((this.intChatMode) && (this.chatF.bTall)))
                {
                    this.ui.mcInterface.ncModeChat.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
                };
            }
            catch(eLO:Error)
            {
                trace(("[Game] ERR logout pre-send: " + eLO.message));
            };
            try
            {
                if (this.litePreference.data.bCharSelect)
                {
                    this.saveChar();
                };
            }
            catch(eLO2:Error)
            {
                trace(("[Game] ERR logout saveChar: " + eLO2.message));
            };
            trace("[Game] logout called");
            this.sfc.sendXtMessage("zm", "cmd", ["logout"], "str", 1);
        }

        public function showServerList():void
        {
            try
            {
                if (((this.intChatMode) && (this.chatF.bTall)))
                {
                    this.ui.mcInterface.ncModeChat.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
                };
            }
            catch(eSL:Error)
            {
                trace(("[Game] ERR showServerList pre-send: " + eSL.message));
            };
            try
            {
                if (this.litePreference.data.bCharSelect)
                {
                    this.saveChar();
                };
            }
            catch(eSL2:Error)
            {
                trace(("[Game] ERR showServerList saveChar: " + eSL2.message));
            };
            (this.showServers = true);
            this.sfc.sendXtMessage("zm", "cmd", ["logout"], "str", 1);
        }

        public function showUpgradeWindow(_arg_1:Object=null):void
        {
            var _local_2:MovieClip;
            if (mcUpgradeWindow == null)
            {
                (mcUpgradeWindow = new MCUpgradeWindow());
            };
            _local_2 = (mcUpgradeWindow as MovieClip);
            var _local_3:* = ((_arg_1 != null) ? _arg_1 : this.world.myAvatar.objData);
            _local_2.btnClose.addEventListener(MouseEvent.CLICK, this.hideUpgradeWindow, false, 0, true);
            _local_2.btnClose2.addEventListener(MouseEvent.CLICK, this.hideUpgradeWindow, false, 0, true);
            _local_2.btnBuy.addEventListener(MouseEvent.CLICK, this.onUpgradeClick, false, 0, true);
            addChild(mcUpgradeWindow);
            try
            {
                (this.ui.mouseChildren = false);
                (this.world.mouseChildren = false);
            }
            catch(e:Error)
            {
            };
            try
            {
                (this.mcLogin.sl.mouseChildren = false);
            }
            catch(e:Error)
            {
            };
        }

        public function hideUpgradeWindow(_arg_1:MouseEvent):void
        {
            removeChild(mcUpgradeWindow);
            try
            {
                (this.ui.mouseChildren = true);
                (this.world.mouseChildren = true);
            }
            catch(e:Error)
            {
            };
            try
            {
                (this.mcLogin.sl.mouseChildren = true);
            }
            catch(e:Error)
            {
            };
        }

        public function onUpgradeClick(_arg_1:Event):void
        {
            var _local_2:String;
            this.mixer.playSound("Click");
            if (ISWEB)
            {
                this.extCall.setUpPayment(this.sToken);
            }
            else
            {
                _local_2 = ((("https://www.aq.com/order-now/direct/default.asp?cid=" + this.world.myAvatar.objData.CharID) + "&token=") + loginInfo.strToken);
                navigateToURL(new URLRequest(_local_2), "_blank");
            };
        }

        public function showACWindow():void
        {
            var _local_1:MovieClip;
            if (mcACWindow == null)
            {
                (mcACWindow = new MCACWindow());
            };
            _local_1 = (mcACWindow as MovieClip);
            _local_1.btnClose.addEventListener(MouseEvent.CLICK, this.hideACWindow, false, 0, true);
            _local_1.btnClose2.addEventListener(MouseEvent.CLICK, this.hideACWindow, false, 0, true);
            _local_1.btnBuy.addEventListener(MouseEvent.CLICK, this.onUpgradeClick, false, 0, true);
            _local_1.btnUpgrade.addEventListener(MouseEvent.CLICK, this.onUpgradeClick, false, 0, true);
            addChild(mcACWindow);
            try
            {
                (this.ui.mouseChildren = false);
                (this.world.mouseChildren = false);
            }
            catch(e:Error)
            {
            };
            try
            {
                (this.mcLogin.sl.mouseChildren = false);
            }
            catch(e:Error)
            {
            };
        }

        public function hideACWindow(_arg_1:MouseEvent):void
        {
            removeChild(mcACWindow);
            try
            {
                (this.ui.mouseChildren = true);
                (this.world.mouseChildren = true);
            }
            catch(e:Error)
            {
            };
            try
            {
                (this.mcLogin.sl.mouseChildren = true);
            }
            catch(e:Error)
            {
            };
        }

        public function initArrHP():void
        {
            var _local_1:int;
            var _local_2:int;
            var _local_3:int;
            var _local_4:Number;
            var _local_5:int;
            var _local_6:int;
            var _local_7:Number;
            var _local_8:int;
            var _local_9:int;
            var _local_10:Number;
            var _local_11:*;
            _local_1 = 100;
            _local_2 = 550;
            _local_3 = 275;
            _local_4 = 0.8;
            _local_5 = 720;
            _local_6 = 200;
            _local_7 = 0.92;
            _local_8 = 350;
            _local_9 = 3650;
            _local_10 = 1.1;
            _local_11 = 0;
            while (_local_11 < _local_1)
            {
                if (_local_11 > 19)
                {
                    this.arrHP.push(Math.round((_local_8 + (Math.pow((_local_11 / _local_1), _local_10) * _local_9))));
                }
                else
                {
                    if (_local_11 > 7)
                    {
                        this.arrHP.push(Math.round((_local_5 + (Math.pow((_local_11 / 20), _local_7) * _local_6))));
                    }
                    else
                    {
                        this.arrHP.push(Math.round((_local_2 + (Math.pow((_local_11 / 8), _local_4) * _local_3))));
                    };
                };
                _local_11++;
            };
        }

        public function initArrRep():void
        {
            var _local_1:int;
            var _local_2:*;
            _local_1 = 0;
            _local_2 = 1;
            while (_local_2 < 10)
            {
                (_local_1 = (Math.pow((_local_2 + 1), 3) * 100));
                if (_local_2 > 1)
                {
                    this.arrRanks.push((_local_1 + this.arrRanks[(_local_2 - 1)]));
                }
                else
                {
                    this.arrRanks.push((_local_1 + 100));
                };
                _local_2++;
            };
        }

        public function getRankFromPoints(_arg_1:int):int
        {
            var _local_2:int;
            var _local_3:*;
            _local_2 = 1;
            if (_arg_1 < 0)
            {
                (_arg_1 = 0);
            };
            _local_3 = 1;
            while (_local_3 < this.arrRanks.length)
            {
                if (_arg_1 < this.arrRanks[_local_3])
                {
                    return (_local_2);
                };
                _local_2++;
                _local_3++;
            };
            return (_local_2);
        }

        public function attachOnModalStack(_arg_1:String):MovieClip
        {
            var _local_2:MovieClip;
            var _local_3:Class;
            var _local_4:*;
            var _local_5:*;
            _local_3 = (this.world.getClass(_arg_1) as Class);
            _local_4 = true;
            if (this.ui.ModalStack.numChildren)
            {
                (_local_2 = MovieClip(this.ui.ModalStack.getChildAt(0)));
                _local_5 = (_local_2.constructor as Class);
                if (_local_5 == _local_3)
                {
                    (_local_4 = false);
                };
            };
            if (_local_4)
            {
                this.clearModalStack();
                (_local_2 = MovieClip(this.ui.ModalStack.addChild(new (_local_3)())));
                (this.ui.ModalStack.mouseChildren = true);
            };
            return (_local_2);
        }

        public function getInstanceFromModalStack(_arg_1:String):MovieClip
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.ui.ModalStack.numChildren)
            {
                if (getQualifiedClassName((this.ui.ModalStack.getChildAt(_local_2) == _arg_1)))
                {
                    return (this.ui.ModalStack.getChildAt(_local_2));
                };
                _local_2++;
            };
            return (null);
        }

        public function isDialoqueUp():Boolean
        {
            var _local_1:int;
            var _local_2:*;
            var _local_3:*;
            _local_1 = 0;
            while (_local_1 < this.world.FG.numChildren)
            {
                _local_2 = this.world.FG.getChildAt(_local_1);
                _local_3 = String((_local_2 as MovieClip));
                if (_local_3.indexOf("dlg_") > -1)
                {
                    return (true);
                };
                _local_1++;
            };
            return (false);
        }

        public function clearModalStack():Boolean
        {
            var _local_1:int;
            if (this.isGreedyModalInStack())
            {
                return (false);
            };
            _local_1 = 0;
            while (((this.ui.ModalStack.numChildren > 0) && (_local_1 < 100)))
            {
                _local_1++;
                this.ui.ModalStack.removeChildAt(0);
            };
            (stage.focus = null);
            return (true);
        }

        public function closeModalByStrBody(_arg_1:String):void
        {
            var _local_2:int;
            var _local_3:MovieClip;
            _local_2 = 0;
            _local_2 = 0;
            while (_local_2 < this.ui.ModalStack.numChildren)
            {
                (_local_3 = (this.ui.ModalStack.getChildAt(_local_2) as MovieClip));
                if (((_local_3.cnt.strBody.htmlText.indexOf(_arg_1) > -1) && (!(_local_3.currentLabel == "out"))))
                {
                    _local_3.fClose();
                };
                _local_2++;
            };
        }

        public function isGreedyModalInStack():Boolean
        {
            var _local_1:int;
            var _local_2:MovieClip;
            _local_1 = 0;
            _local_1 = 0;
            while (_local_1 < this.ui.ModalStack.numChildren)
            {
                (_local_2 = (this.ui.ModalStack.getChildAt(_local_1) as MovieClip));
                if (((("greedy" in _local_2) && (!(_local_2.greedy == null))) && (_local_2.greedy == true)))
                {
                    return (true);
                };
                _local_1++;
            };
            return (false);
        }

        public function clearPopups(_arg_1:Array=null):void
        {
            if (this.ui.mcPopup.currentLabel == "House")
            {
                this.ui.mcPopup.mcHouseMenu.hideItemHandle();
            };
            if (((_arg_1 == null) || (_arg_1.indexOf(this.ui.mcPopup.currentLabel) < 0)))
            {
                this.ui.mcPopup.onClose();
            };
            this.world.removeMovieFront();
            this.clearModalStack();
        }

        public function clearPopupsQ():void
        {
            if (((!(this.ui.mcPopup.currentLabel == "House")) && (!(((this.ui.mcPopup.currentLabel == "Shop") && (!(this.world.shopinfo == null))) && (this.world.shopinfo.bHouse == 1)))))
            {
                this.ui.mcPopup.onClose();
            };
        }

        public function addUpdate(_arg_1:String, _arg_2:Boolean=false):void
        {
            var _local_3:MovieClip;
            var _local_4:MovieClip;
            var _local_5:int;
            _local_3 = this.ui.mcUpdates;
            _local_4 = (_local_3.addChildAt(new uProto(), 1) as MovieClip);
            (_local_4.y = 0);
            (_local_4.x = _local_3.uproto.x);
            (_local_4.t1.ti.text = _arg_1);
            if (_arg_2)
            {
                (_local_4.t1.ti.textColor = 0xFF0000);
            };
            _local_4.gotoAndPlay("in");
            _local_5 = 2;
            if (_local_3.numChildren > 2)
            {
                _local_5 = 2;
                while (_local_5 < _local_3.numChildren)
                {
                    if (_local_5 < 4)
                    {
                        (_local_3.getChildAt(_local_5).y = (_local_3.getChildAt(_local_5).y - 18));
                    }
                    else
                    {
                        MovieClip(_local_3.getChildAt(_local_5)).stop();
                        _local_3.removeChildAt(_local_5);
                        _local_5--;
                    };
                    _local_5++;
                };
            };
        }

        public function clearUpdates():void
        {
            var _local_1:MovieClip;
            _local_1 = this.ui.mcUpdates;
            while (_local_1.numChildren > 1)
            {
                _local_1.removeChildAt(1);
            };
        }

        public function showItemDrop(_arg_1:*, _arg_2:*):void
        {
            var _local_3:*;
            var _local_4:DFrame2MC;
            if (((this.litePreference.data.bCustomDrops) && ((_arg_1.bTemp == 0) && (_arg_2))))
            {
                this.cDropsUI.showItem(_arg_1);
                return;
            };
            if ((((this.litePreference.data.dOptions["hideDrop"]) && (this.litePreference.data.bCustomDrops)) && (_arg_1.bTemp == 0)))
            {
                return;
            };
            if ((((this.litePreference.data.dOptions["hideTemp"]) && (this.litePreference.data.bCustomDrops)) && (!(_arg_1.bTemp == 0))))
            {
                return;
            };
            if (((this.litePreference.data.bCustomDrops) && ((_arg_1.bTemp == 0) && (!(_arg_2)))))
            {
                (_local_3 = new DFrameMC(_arg_1));
                this.ui.dropStack.addChild(_local_3);
                _local_3.init();
                (_local_3.fY = (_local_3.y = -(_local_3.fHeight + 8)));
                (_local_3.fX = (_local_3.x = -(_local_3.fWidth / 2)));
                this.cleanDropStack();
                return;
            };
            if (((!(_arg_1.bTemp == 0)) || (!(_arg_2))))
            {
                (_local_3 = new DFrameMC(_arg_1));
            }
            else
            {
                _local_4 = this.findExistingDropFrame(_arg_1.ItemID);
                if (_local_4 != null)
                {
                    _local_4.addQuantity(int(_arg_1.iQty));
                    this.ui.dropStack.setChildIndex(_local_4, (this.ui.dropStack.numChildren - 1));
                    (_local_4.fY = (_local_4.y = -(_local_4.fHeight + 8)));
                    (_local_4.fX = (_local_4.x = -(_local_4.fWidth / 2)));
                    this.cleanDropStack();
                    return;
                };
                (_local_3 = new DFrame2MC(_arg_1));
            };
            this.ui.dropStack.addChild(_local_3);
            _local_3.init();
            (_local_3.fY = (_local_3.y = -(_local_3.fHeight + 8)));
            (_local_3.fX = (_local_3.x = -(_local_3.fWidth / 2)));
            this.cleanDropStack();
        }

        private function findExistingDropFrame(_arg_1:*):DFrame2MC
        {
            var _local_2:*;
            var _local_3:int;
            var _local_4:*;
            _local_2 = this.ui.dropStack;
            _local_3 = (_local_2.numChildren - 1);
            while (_local_3 >= 0)
            {
                _local_4 = _local_2.getChildAt(_local_3);
                if (((((_local_4 is DFrame2MC) && (!(_local_4.isClosing))) && (!(_local_4.fData == null))) && (_local_4.fData.ItemID == _arg_1)))
                {
                    return (_local_4 as DFrame2MC);
                };
                _local_3--;
            };
            return (null);
        }

        public function cleanDropStack():void
        {
            var _local_1:MovieClip;
            var _local_2:MovieClip;
            var _local_3:*;
            _local_1 = null;
            _local_2 = null;
            _local_3 = (this.ui.dropStack.numChildren - 2);
            while (_local_3 > -1)
            {
                (_local_1 = (this.ui.dropStack.getChildAt(_local_3) as MovieClip));
                (_local_2 = (this.ui.dropStack.getChildAt((_local_3 + 1)) as MovieClip));
                (_local_1.fY = (_local_1.y = (_local_2.fY - (_local_2.fHeight + 8))));
                _local_3--;
            };
        }

        public function dropStackBoost():void
        {
            (this.ui.dropStack.y = 438);
        }

        public function dropStackReset():void
        {
            (this.ui.dropStack.y = 493);
        }

        public function showAchievement(_arg_1:String, _arg_2:int):void
        {
            var _local_3:mcAchievement;
            var _local_4:MovieClip;
            _local_3 = new mcAchievement();
            _local_4 = (this.ui.dropStack.addChild(_local_3) as MovieClip);
            (_local_4.cnt.tBody.text = _arg_1);
            (_local_4.cnt.tPts.text = _arg_2);
            (_local_4.fWidth = 348);
            (_local_4.fHeight = 90);
            (_local_4.fX = (_local_4.x = -(_local_4.fWidth / 2)));
            (_local_4.fY = (_local_4.y = -(_local_4.fHeight + 8)));
            this.cleanDropStack();
        }

        public function showQuestpopup(_arg_1:Object):void
        {
            var _local_2:mcQuestpopup;
            var _local_3:MovieClip;
            var _local_4:String;
            var _local_5:Object;
            var _local_6:int;
            if (this.litePreference.data.bDisQPopup)
            {
                return;
            };
            _local_2 = new mcQuestpopup();
            (_local_2.cnt.mcAC.visible = false);
            _local_3 = (this.ui.dropStack.addChild(_local_2) as MovieClip);
            (_local_3.cnt.tName.text = _arg_1.sName);
            (_local_3.cnt.rewards.tRewards.htmlText = "");
            _local_4 = "";
            _local_5 = _arg_1.rewardObj;
            if ((("intCoins" in _local_5) && (_local_5.intCoins > 0)))
            {
                (_local_4 = (("<font color='#FFFFFF'>" + _local_5.intCoins) + "</font>"));
                (_local_4 = (_local_4 + "<font color='#FFCC00'>ac</font>"));
            };
            if ((("intGold" in _local_5) && (_local_5.intGold > 0)))
            {
                if (_local_4.length > 0)
                {
                    (_local_4 = (_local_4 + "<font color='#FFFFFF'>, </font>"));
                };
                (_local_4 = (_local_4 + (("<font color='#FFFFFF'>" + _local_5.intGold) + "</font>")));
                (_local_4 = (_local_4 + "<font color='#FFCC00'>g</font>"));
            };
            if ((("intExp" in _local_5) && (_local_5.intExp > 0)))
            {
                if (_local_4.length > 0)
                {
                    (_local_4 = (_local_4 + "<font color='#FFFFFF'>, </font>"));
                };
                (_local_4 = (_local_4 + (("<font color='#FFFFFF'>" + _local_5.intExp) + "</font>")));
                (_local_4 = (_local_4 + "<font color='#FF00FF'>xp</font>"));
            };
            if ((("iRep" in _local_5) && (_local_5.iRep > 0)))
            {
                if (_local_4.length > 0)
                {
                    (_local_4 = (_local_4 + "<font color='#FFFFFF'>, </font>"));
                };
                (_local_4 = (_local_4 + (("<font color='#FFFFFF'>" + _local_5.iRep) + "</font>")));
                (_local_4 = (_local_4 + "<font color='#00CCFF'>rep</font>"));
            };
            if ((("guildRep" in _local_5) && (_local_5.guildRep > 0)))
            {
                if (_local_4.length > 0)
                {
                    (_local_4 = (_local_4 + "<font color='#FFFFFF'>, </font>"));
                };
                (_local_4 = (_local_4 + (("<font color='#FFFFFF'>" + _local_5.guildRep) + "</font>")));
                (_local_4 = (_local_4 + "<font color='#00CCFF'>guild rep</font>"));
            };
            (_local_3.cnt.rewards.tRewards.htmlText = _local_4);
            (_local_3.fWidth = 240);
            (_local_3.fHeight = 70);
            _local_6 = (_local_3.cnt.rewards.tRewards.x + _local_3.cnt.rewards.tRewards.textWidth);
            (_local_3.cnt.rewards.x = Math.round(((_local_3.fWidth / 2) - (_local_6 / 2))));
            (_local_3.fX = (_local_3.x = -(_local_3.fWidth / 2)));
            (_local_3.fY = (_local_3.y = -(_local_3.fHeight + 8)));
            this.mixer.playSound("Good");
            this.cleanDropStack();
        }

        public function toggleCharpanel(_arg_1:String=""):void
        {
            var _local_2:MovieClip;
            _local_2 = this.ui.mcPopup;
            if (!this.isGreedyModalInStack())
            {
                if (_local_2.currentLabel != "Charpanel")
                {
                    this.clearPopups();
                    this.clearPopupsQ();
                    (_local_2.fData = {"typ":_arg_1});
                    (_local_2.visible = true);
                    _local_2.gotoAndPlay("Charpanel");
                }
                else
                {
                    _local_2.mcCharpanel.fClose();
                };
            };
        }

        public function toggleStatspanel(_arg_1:String=""):void
        {
            if (this.ui.getChildByName("mcStatsPanel"))
            {
                this.mcStatsPanel.cleanup();
                (this.mcStatsPanel = null);
                return;
            };
            (this.mcStatsPanel = new statsPanel(this));
            this.ui.addChild(this.mcStatsPanel);
            (this.mcStatsPanel.name = "mcStatsPanel");
            (this.mcStatsPanel.x = 474);
            (this.mcStatsPanel.y = 240);
        }
	
		public function toggleTitles():void
        {
            var _local_2:MovieClip;
            _local_2 = ui.mcPopup;
            if (!isGreedyModalInStack())
            {
                if (_local_2.currentLabel != "Titles")
                {
                    clearPopups();
                    clearPopupsQ();
                    _local_2.visible = true;
                    _local_2.gotoAndPlay("Titles");
                }
                else
                {
                    _local_2.onClose();
                }
            }
        }

        public function toggleOutfits(_arg_1:String=""):void
        {
            if (this.world.myAvatar.dataLeaf.intState != 1)
            {
                return;
            };
            if (this.world.bPvP)
            {
                return;
            };
            this.requestInterface("OutfitSets/outfitsetsr2.swf", "outfitSets");
        }

        public function showFriendshipUI(_arg_1:String=""):void
        {
            if (!this.world.coolDown("friendshipStats"))
            {
                return;
            };
            this.requestInterface("friendship/friendship_ui.swf", "friendship_ui");
        }

        public function togglePVPPanel(typ:String=""):void
        {
            var mc:MovieClip;
            mc = this.ui.mcPopup;
            if (!this.isGreedyModalInStack())
            {
                if (mc.currentLabel != "PVPPanel")
                {
                    this.clearPopups();
                    this.clearPopupsQ();
                    (mc.fData = {"typ":typ});
                    (mc.visible = true);
                    mc.gotoAndPlay("PVPPanel");
                }
                else
                {
                    if (((typ == "results") && (!(mc.mcPVPPanel == null))))
                    {
                        try
                        {
                            (mc.fData = {"typ":typ});
                            (mc.visible = true);
                            mc.mcPVPPanel.openWith({"typ":typ});
                        }
                        catch(ePv:Error)
                        {
                            mc.onClose();
                        };
                    }
                    else
                    {
                        mc.onClose();
                    };
                };
            };
        }

        public function showPVPScore():void
        {
            var bar:MovieClip;
            var i:int;
            var o:Object;
            var a:Array;
            var bx:int;
            (this.ui.mcPVPScore.visible = true);
            (this.ui.mcPVPScore.y = 2);
            i = 0;
            a = [{"sName":"Team A"}, {"sName":"Team B"}];
            bx = 200;
            if (this.world.PVPFactions.length > 0)
            {
                (a = this.world.PVPFactions);
            };
            i = 0;
            while (i < a.length)
            {
                (o = a[i]);
                try
                {
                    (bar = this.ui.mcPVPScore.getChildByName(("bar" + i)));
                    (bar.tTeam.text = o.sName);
                    if ((((bar.tTeam.x + bar.tTeam.width) - bar.tTeam.textWidth) - 6) < bx)
                    {
                        (bx = Math.round((((bar.tTeam.x + bar.tTeam.width) - bar.tTeam.textWidth) - 6)));
                    };
                }
                catch(e:Error)
                {
                    trace(("[UI] ERR PvP faction data could not be found or set: " + e.message));
                };
                i = (i + 1);
            };
            i = 0;
            while (i < a.length)
            {
                (o = a[i]);
                try
                {
                    (bar = this.ui.mcPVPScore.getChildByName(("bar" + i)));
                    (bar.cap.x = bx);
                }
                catch(e:Error)
                {
                };
                i = (i + 1);
            };
        }

        public function hidePVPScore():void
        {
            (this.ui.mcPVPScore.visible = false);
            (this.ui.mcPVPScore.y = -300);
        }

        public function showMCPVPQueue():void
        {
            var _local_1:Object;
            _local_1 = this.world.getWarzoneByWarzoneName(this.world.PVPQueue.warzone);
            (this.ui.mcPVPQueue.t1.text = _local_1.nam);
            this.ui.mcPVPQueue.removeEventListener(Event.ENTER_FRAME, this.MCPVPQueueEF);
            (this.ui.mcPVPQueue.t2label.visible = false);
            (this.ui.mcPVPQueue.t2.visible = false);
            if (this.world.PVPQueue.avgWait > -1)
            {
                (this.ui.mcPVPQueue.t2label.visible = true);
                (this.ui.mcPVPQueue.t2.visible = true);
                this.ui.mcPVPQueue.addEventListener(Event.ENTER_FRAME, this.MCPVPQueueEF, false, 0, true);
            };
            (this.ui.mcPVPQueue.visible = true);
            (this.ui.mcPVPQueue.y = 84);
        }

        public function hideMCPVPQueue():void
        {
            this.ui.mcPVPQueue.removeEventListener(Event.ENTER_FRAME, this.MCPVPQueueEF);
            (this.ui.mcPVPQueue.visible = false);
            (this.ui.mcPVPQueue.y = -300);
        }

        public function onMCPVPQueueClick(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            _local_2 = {};
            try
            {
                (_local_2.strUsername = this.world.myAvatar.objData.strUsername);
                this.ui.cMenu.fOpenWith("pvpqueue", _local_2);
            }
            catch(e:Error)
            {
            };
        }

        public function MCPVPQueueEF(_arg_1:Event):void
        {
            var _local_2:Number;
            var _local_3:*;
            _local_2 = new Date().getTime();
            _local_3 = Math.ceil(((((this.world.PVPQueue.avgWait * 1000) - (_local_2 - this.world.PVPQueue.ts)) / 1000) / 60));
            if (_local_3 == this.pvpQueueMins)
            {
                return;
            };
            (this.pvpQueueMins = _local_3);
            (this.ui.mcPVPQueue.t2.htmlText = (((((_local_3 <= 1) ? "<" : "") + '<font color="#FFFFFF">') + _local_3) + '</font><font color="#999999">m</font>'));
        }

        public function updatePVPScore(_arg_1:Array):void
        {
            var _local_2:Object;
            var _local_3:MovieClip;
            var _local_4:int;
            var _local_5:int;
            _local_2 = {};
            _local_4 = 0;
            while (_local_4 < _arg_1.length)
            {
                (_local_2 = _arg_1[_local_4]);
                (_local_3 = (this.ui.mcPVPScore.getChildByName(("bar" + _local_4)) as MovieClip));
                if (_local_3 != null)
                {
                    (_local_3.ti.text = (_local_2.v + "/1000"));
                    _local_5 = int(int(((_local_2.v / 1000) * _local_3.bar.width)));
                    (_local_5 = Math.max(Math.min(_local_5, _local_3.bar.width), 0));
                    (_local_3.bar.x = (-(_local_3.bar.width) + _local_5));
                };
                _local_4++;
            };
        }

        public function relayPVPEvent(_arg_1:Object):void
        {
            if (_arg_1.typ == "kill")
            {
                if (_arg_1.team == this.world.myAvatar.dataLeaf.pvpTeam)
                {
                    if (_arg_1.val == "Restorer")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, true));
                    };
                    if (_arg_1.val == "Brawler")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, true));
                    };
                    if (_arg_1.val == "Captain")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, true));
                    };
                    if (_arg_1.val == "General")
                    {
                        this.addUpdate("Victory! The enemy general has been defeated!");
                    };
                    if (_arg_1.val == "Knight")
                    {
                        this.addUpdate("A knight of the enemy has fallen! Victory draws closer!");
                    };
                }
                else
                {
                    if (_arg_1.val == "Restorer")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, false), true);
                    };
                    if (_arg_1.val == "Brawler")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, false), true);
                    };
                    if (_arg_1.val == "Captain")
                    {
                        this.addUpdate(this.getPVPMessage(_arg_1.val, false), true);
                    };
                    if (_arg_1.val == "General")
                    {
                        this.addUpdate("Oh no!  Our general has been defeated!", true);
                    };
                    if (_arg_1.val == "Knight")
                    {
                        this.addUpdate("A knight has fallen to the enemy!");
                    };
                };
            };
        }

        private function getPVPMessage(_arg_1:String, _arg_2:Boolean):String
        {
            switch (_arg_1)
            {
                case "Restorer":
                    if (_arg_2)
                    {
                        return ((this.world.strMapName == "dagepvp") ? "An enemy Blade Master has been defeated! Dage's healing powers are waning!" : "An enemy Restorer has been defeated! The Captain's healing powers are waning!");
                    }
                    else
                    {
                        return ((this.world.strMapName == "dagepvp") ? "A Blade Master has been defeated!\t Dage's healing powers are waning!" : "A Restorer has been defeated!\t Our Captain's healing powers are waning!");
                    };
                case "Brawler":
                    if (_arg_2)
                    {
                        return ((this.world.strMapName == "dagepvp") ? "An enemy Legion Guard has been defeated!  Dage's attacks grow weaker!" : "An enemy Brawler has been defeated!  The Captain's attacks grow weaker!");
                    }
                    else
                    {
                        return ((this.world.strMapName == "dagepvp") ? "A Legion Guard has been defeated!\tRally to Dage's defense!" : "A Brawler has been defeated!\tRally to the Captain's defense!");
                    };
                case "Captain":
                    if (_arg_2)
                    {
                        return ((this.world.strMapName == "dagepvp") ? "Dage has been defeated!" : "The enemy captain has been defeated!");
                    }
                    else
                    {
                        return ((this.world.strMapName == "dagepvp") ? "Dage has been fallen to the enemy!" : "Our Captain has been fallen to the enemy!");
                    };
            };
            return ("");
        }

        public function mcSetColor(_arg_1:MovieClip, _arg_2:String, _arg_3:String):*
        {
            var _local_4:MovieClip;
            var _local_5:String;
            var _local_6:Object;
            var _local_7:MovieClip;
            var _local_8:*;
            var _local_9:Dictionary;
            if (currentLabel == "Select")
            {
                this.mcCharSelect.mcSetColor(_arg_1, _arg_2, _arg_3);
                return;
            };
            if (this._colorCache[_arg_1] != null)
            {
                _local_6 = this._colorCache[_arg_1];
                _local_7 = null;
                for (var _local_12:* in _local_6.avatar)
                {
                    _local_8 = _local_12;
                    _local_12;
                    (_local_7 = (_local_8 as MovieClip));
                };
                if ((((!(_local_7 == null)) && (!(_local_7.pAV == undefined))) && (!(_arg_1.parent == null))))
                {
                    _local_7.pAV.pMC.setColor(_arg_1, _local_6.typ, _arg_2, _arg_3);
                    return;
                };
                delete this._colorCache[_arg_1];
            };
            _local_4 = _arg_1;
            _local_5 = "none";
            while ((((!(_local_4 == null)) && (!(_local_4.parent == null))) && (!(_local_4.parent == _local_4.stage))))
            {
                if (("pAV" in _local_4))
                {
                    if (_local_4.name.indexOf("previewMC") > -1)
                    {
                        (_local_5 = "e");
                    }
                    else
                    {
                        if (_local_4.name.indexOf("Dummy") > -1)
                        {
                            (_local_5 = "d");
                        }
                        else
                        {
                            if (_local_4.name.indexOf("mcPortraitTarget") > -1)
                            {
                                (_local_5 = "c");
                            }
                            else
                            {
                                if (_local_4.name.indexOf("mcPortrait") > -1)
                                {
                                    (_local_5 = "b");
                                }
                                else
                                {
                                    (_local_5 = "a");
                                };
                            };
                        };
                    };
                    break;
                };
                (_local_4 = MovieClip(_local_4.parent));
            };
            if (_local_5 != "none")
            {
                _local_9 = new Dictionary(true);
                (_local_9[_local_4] = true);
                (this._colorCache[_arg_1] = {
                    "avatar":_local_9,
                    "typ":_local_5
                });
                if (_local_4.pAV == undefined)
                {
                    this.world.myAvatar.pMC.setColor(_arg_1, _local_5, _arg_2, _arg_3);
                }
                else
                {
                    _local_4.pAV.pMC.setColor(_arg_1, _local_5, _arg_2, _arg_3);
                };
            };
        }

        public function registerAttackFrame(_arg_1:MovieClip):*
        {
            var _local_2:MovieClip;
            _local_2 = _arg_1;
            while ((((!(_local_2 == null)) && (!(_local_2.parent == null))) && (!(_local_2.parent == _local_2.stage))))
            {
                if (("pAV" in _local_2)) break;
                (_local_2 = MovieClip(_local_2.parent));
            };
            if (("pAV" in _local_2))
            {
                if (!("attackFrames" in _local_2.pAV.pMC))
                {
                    return;
                };
                if (((_local_2.pAV.pMC.attackFrames) && (!(_local_2.pAV.pMC.attackFrames.indexOf(_arg_1) == -1))))
                {
                    _local_2.pAV.pMC.attackFrames.splice(_local_2.pAV.pMC.attackFrames.indexOf(_arg_1), 1);
                };
                _local_2.pAV.pMC.attackFrames.push(_arg_1);
            };
        }

        public function areaListClick(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            _local_2 = MovieClip(_arg_1.currentTarget.parent.parent);
            switch (_local_2.currentLabel)
            {
                case "init":
                    _local_2.gotoAndPlay("in");
                    return;
                case "hold":
                    _local_2.gotoAndPlay("out");
                    return;
            };
        }

        public function updateAreaName():void
        {
            var _local_1:String;
            if ((((((this.ui == null) || (this.ui.mcInterface == null)) || (this.ui.mcInterface.areaList == null)) || (this.ui.mcInterface.areaList.title == null)) || (this.world == null)))
            {
                return;
            };
            _local_1 = (String(this.world.areaUsers.length) + " player");
            if (this.world.areaUsers.length > 1)
            {
                (_local_1 = (_local_1 + "(s)"));
            };
            (_local_1 = (_local_1 + " in <font color ='#FFFF00'>"));
            if (this.world.strAreaName.indexOf(":") > -1)
            {
                (_local_1 = (_local_1 + (this.world.strAreaName.split(":")[0] + " (party)")));
            }
            else
            {
                (_local_1 = (_local_1 + this.world.strAreaName));
            };
            (_local_1 = (_local_1 + "</font>"));
            (this.ui.mcInterface.areaList.title.t1.htmlText = _local_1);
        }

        public function areaListGet():void
        {
            var _local_1:Object;
            var _local_2:Object;
            var _local_3:String;
            var _local_4:*;
            _local_1 = {};
            _local_2 = this.sfc.getRoom(this.world.curRoom).getUserList();
            for (var _local_7:* in _local_2)
            {
                _local_3 = _local_7;
                _local_7;
                _local_4 = this.world.uoTree[_local_2[_local_3].getName()];
                if (_local_4 != null)
                {
                    (_local_1[_local_3] = {
                        "strUsername":_local_4.strUsername,
                        "intLevel":_local_4.intLevel
                    });
                };
            };
            this.areaListShow(_local_1);
        }

        public function areaListNameClick(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            var _local_3:*;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = {};
            (_local_3.ID = _local_2.objData.ID);
            (_local_3.strUsername = _local_2.objData.strUsername);
            if (_local_2.objData.strUsername == this.world.myAvatar.objData.strUsername)
            {
                this.ui.cMenu.fOpenWith("self", _local_3);
            }
            else
            {
                this.ui.cMenu.fOpenWith("user", _local_3);
            };
        }

        public function areaListShow(_arg_1:Object):void
        {
            var _local_2:MovieClip;
            var _local_3:int;
            var _local_4:String;
            var _local_5:*;
            _local_2 = this.ui.mcInterface.areaList;
            if (_local_2.currentLabel == "hold")
            {
                while (_local_2.cnt.numChildren > 0)
                {
                    _local_2.cnt.removeChildAt(0);
                };
            };
            _local_3 = 0;
            for (var _local_8:* in _arg_1)
            {
                _local_4 = _local_8;
                _local_8;
                _local_5 = _local_2.cnt.addChild(new aProto());
                (_local_5.objData = _arg_1[_local_4]);
                (_local_5.txtName.text = _arg_1[_local_4].strUsername);
                (_local_5.txtLevel.text = _arg_1[_local_4].intLevel);
                _local_5.addEventListener(MouseEvent.CLICK, this.areaListNameClick, false, 0, true);
                (_local_5.buttonMode = true);
                (_local_5.y = -(int((_local_3 * 14))));
                _local_3++;
            };
            (_local_2.cnt.iproto.visible = (_local_2.currentLabel == "hold"));
            (_local_2.visible = true);
        }

        public function showFBShare(o:Object):void
        {
            var fbTab:FacebookTabMC;
            var mc:MovieClip = MovieClip(o.parent);
            if (!ApplicationDomain.currentDomain.hasDefinition("FacebookTabMC"))
            {
                trace("[Load] ERR missing linkage FacebookTabMC showFBShare");
                return;
            };
            var FBShareTabClass:Class = (getDefinitionByName("FacebookTabMC") as Class);
            if (((this.uoPref.bFBShare) && (o.isActive)))
            {
                try
                {
                    (fbTab = (o.parent.getChildByName("fbTab") as FacebookTabMC));
                }
                catch(error:Error)
                {
                    trace(("[UI] ERR showFBShare: " + error.message));
                };
                if (fbTab == null)
                {
                    (fbTab = new (FBShareTabClass)());
                    (fbTab.name = "fbTab");
                    (fbTab.filters = [new GlowFilter(12892822, 1, 10, 10, 2, 2, false, false)]);
                    o.parent.addChild(fbTab);
                };
                fbTab.init(o);
                (fbTab.visible = true);
                if (("position" in o))
                {
                    fbTab.positionBy(o);
                };
            }
            else
            {
                try
                {
                    (o.parent.getChildByName("fbTab").visible = false);
                }
                catch(error:Error)
                {
                };
            };
        }

        public function closeFBC():void
        {
            if (this.fbc != null)
            {
                this.fbc.fClose();
            };
        }

        public function getAppName():String
        {
            return (Game.FB_APP_NAME);
        }

        public function getAppID():String
        {
            return (Game.FB_APP_ID);
        }

        public function getAppSec():String
        {
            return (Game.FB_APP_SEC);
        }

        public function getAppURL():String
        {
            return (Game.FB_APP_URL);
        }

        public function getUserName():String
        {
            if (((((!(this.world == null)) && (!(this.world.myAvatar == null))) && (!(this.world.myAvatar.objData == null))) && ("strUserName" in this.world.myAvatar.objData)))
            {
                return (this.world.myAvatar.objData.strUserName);
            };
            return ("");
        }

        public function toggleFaction():void
        {
            if (this.ui.mcPopup.currentLabel != "Faction")
            {
                this.ui.mcPopup.fOpen("Faction");
            }
            else
            {
                if (("cnt" in MovieClip(this.ui.mcPopup)))
                {
                    MovieClip(MovieClip(this.ui.mcPopup).cnt).xClick();
                };
            };
        }

        public function hideInterface():void
        {
            (this.ui.visible = false);
        }

        public function showInterface():void
        {
            (this.ui.visible = true);
        }

        public function loadExternalSWF(_arg_1:String):void
        {
            if ((((_arg_1.indexOf("https://") == -1) && (_arg_1.indexOf("http://") == -1)) && (_arg_1.indexOf("file://") == -1)))
            {
                while (((_arg_1.length > 1) && (_arg_1.charAt(0) == "/")))
                {
                    (_arg_1 = _arg_1.substr(1, (_arg_1.length - 1)));
                };
                if (_arg_1.indexOf("maps/") != 0)
                {
                    (_arg_1 = ("maps/" + _arg_1));
                };
            };
            trace(((("[Load] loadExternalSWF: " + _arg_1) + " base: ") + serverFilePath));
            MinigameSkip.noteExt(_arg_1);
            this.ldrMC.loadFile(this.mcExtSWF, _arg_1, "Game Files", true);
            this.hideInterface();
            (this.world.visible = false);
        }

        public function clearExternamSWF():void
        {
            var child:DisplayObject;
            try
            {
                SoundMixer.stopAll();
            }
            catch(e:Error)
            {
            };
            while (((!(this.mcExtSWF == null)) && (this.mcExtSWF.numChildren > 0)))
            {
                child = null;
                try
                {
                    (child = this.mcExtSWF.removeChildAt(0));
                }
                catch(e2:Error)
                {
                    break;
                };
                if ((child is MovieClip))
                {
                    try
                    {
                        this.recursiveStopSafe(MovieClip(child));
                    }
                    catch(e3:Error)
                    {
                    };
                };
            };
            if (this.world != null)
            {
                (this.world.visible = true);
            };
            this.showInterface();
        }

        public function openCharacterCustomize():void
        {
            this.ui.mcPopup.fOpen("Customize");
        }

        public function openArmorCustomize():void
        {
            this.ui.mcPopup.fOpen("ArmorColor");
        }

        public function showFactionInterface():void
        {
            this.ui.mcPopup.fOpen("Faction");
        }

        public function showConfirmtaionBox(sMsg:String, fHandler:Function):void
        {
            var modal:* = undefined;
            var modalO:* = undefined;
            modal = new ModalMC();
            modalO = {};
            (modalO.strBody = sMsg);
            (modalO.btns = "dual");
            (modalO.params = {});
            (modalO.callback = function (_arg_1:Object):*
            {
                fHandler(_arg_1.accept);
            });
            this.ui.ModalStack.addChild(modal);
            modal.init(modalO);
        }

        public function showMessageBox(sMsg:String, fHandler:Function=null):void
        {
            var modal:* = undefined;
            var modalO:* = undefined;
            modal = new ModalMC();
            modalO = {};
            (modalO.strBody = sMsg);
            (modalO.btns = "mono");
            (modalO.params = {});
            (modalO.callback = function (_arg_1:Object):*
            {
                if (fHandler != null)
                {
                    fHandler();
                };
            });
            this.ui.ModalStack.addChild(modal);
            modal.init(modalO);
        }

        public function getServerTime():Date
        {
            var _local_1:Date;
            var _local_2:*;
            _local_1 = new Date();
            _local_2 = (this.ts_login_server + (_local_1.getTime() - this.ts_login_client));
            return (new Date(_local_2));
        }

        public function get date_server():Date
        {
            return (this.getServerTime());
        }

        public function showTracking(_arg_1:String):void
        {
            var _local_2:*;
            try
            {
                _local_2 = ((objLogin.userid != null) ? objLogin.userid : 0);
                this.extCall.logQuestProgress(_local_2, _arg_1);
            }
            catch(e)
            {
            };
        }

        public function removeApop():void
        {
            if (this.apop == null)
            {
                return;
            };
            (this.apop_ = null);
            this.world.removeMovieFront();
        }

        public function createApop():void
        {
            if (this.apop_ != null)
            {
                this.removeApop();
            };
            (this.apop_ = new apopCore((this as MovieClip), this.apopTree[this.curID]));
            (this.apop_.x = 270);
            (this.apop_.y = 20);
            this.world.FG.addChild(this.apop_);
            (this.world.FG.mouseChildren = true);
        }

        public function rand(_arg_1:Number=0, _arg_2:Number=1):Number
        {
            return (this.rn.rand(_arg_1, _arg_2));
        }

        public function get TravelMap():Object
        {
            return (this.travelMapData);
        }

        public function get apop():apopCore
        {
            return (this.apop_);
        }

        public function get objWorldMap():*
        {
            return (this.WorldMapData);
        }

        public function getLogin():Object
        {
            return (objLogin);
        }

        internal function frame1():*
        {
            stop();
        }

        internal function frame12():*
        {
            this.init();
            this.showTracking("2");
        }

        internal function frame13():*
        {
            this.loadTitle();
            if (this.showServers)
            {
                if ((((FacebookConnect.isLoggedIn) && (loginInfo.strPassword == null)) && (ISWEB)))
                {
                    this.extCall.fbLogin();
                }
                else
                {
                    this.login(loginInfo.strUsername, loginInfo.strPassword);
                };
                (this.showServers = false);
            }
            else
            {
                if (this.csShowServers)
                {
                    this.mcLogin.gotoAndPlay("Servers");
                    (this.csShowServers = false);
                };
            };
            stop();
        }

        internal function frame23():*
        {
            trace("at game");
            this.initInterface();
            this.initWorld();
            stop();
        }

        internal function frame33():*
        {
            if (this.params.vars != null)
            {
                this.loadAccountCreation(("newuser/" + this.params.vars.sCharCreate));
            }
            else
            {
                this.loadAccountCreation("newuser/AQW-Landing-MERGETEST.swf");
            };
            stop();
        }

        internal function frame43():*
        {
            if (this.mcCharSelect != null)
            {
                trace("Cleaning up existing mcCharSelect");
                trace(("children count: " + this.numChildren));
                (this.mcCharSelect = null);
            };
            (this.loader = new mcLoader());
            (this.loader.x = 400);
            (this.loader.y = 211);
            this.addChild(this.loader);
            (this.csLoader = new AirLoader());
            this.csLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onCSComplete, false, 0, true);
            this.csLoader.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS, this.onCSProgress, false, 0, true);
            this.csLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onCSError, false, 0, true);
            (this.fileUrl = (this.getFilePath() + "interface/CharSelect/charselect.swf"));
            if ((((!(this.params == null)) && (!(this.params.vars == null))) && (!(this.params.vars.sVersion == null))))
            {
                (this.fileUrl = (this.fileUrl + ("?v=" + this.params.vars.sVersion)));
            };
            this.csLoader.load(new URLRequest(this.fileUrl));
            (this.csbLoaded = 0);
            (this.csbTotal = 0);
            stop();
        }


    }
}//package 

