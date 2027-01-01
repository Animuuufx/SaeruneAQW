// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//World

package 
{
    import flash.display.MovieClip;
    import types.SessionData;
    import types.ResponseData;
    import types.MapInfo;
    import __AS3__.vec.Vector;
    import types.ZSortItem;
    import flash.display.Loader;
    import types.AirLoader;
    import flash.system.LoaderContext;
    import flash.utils.Dictionary;
    import flash.geom.Point;
    import flash.geom.Rectangle;
    import flash.display.BitmapData;
    import flash.system.ApplicationDomain;
    import types.LoaderData;
    import types.PlayerDomainCache;
    import types.LoaderSlot;
    import flash.utils.Timer;
    import types.MapBitmapItem;
    import flash.geom.Matrix;
    import flash.geom.ColorTransform;
    import flash.filters.GlowFilter;
    import flash.display.StageQuality;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.events.TimerEvent;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.HTTPStatusEvent;
    import flash.events.ProgressEvent;
    import types.LoaderError;
    import flash.system.System;
    import flash.net.URLRequest;
    import flash.utils.getDefinitionByName;
    import flash.events.UncaughtErrorEvent;
    import flash.display.DisplayObjectContainer;
    import flash.display.SimpleButton;
    import flash.events.MouseEvent;
    import flash.utils.getQualifiedClassName;
    import flash.display.Bitmap;
    import flash.media.Sound;
    import flash.display.Sprite;
    import flash.display.Graphics;
    import flash.utils.getTimer;
    import flash.text.TextFormat;
    import utils.ZSortItemPool;
    import __AS3__.vec.*;
    import flash.utils.*;
    import flash.external.*;

    public class World extends MovieClip 
    {

        private static const Z_SORT_INTERVAL:int = 2;
        public static const PRIORITY_CRITICAL:int = 100;
        public static const PRIORITY_HIGH:int = 75;
        public static const PRIORITY_NORMAL:int = 50;
        public static const PRIORITY_LOW:int = 25;
        public static const PRIORITY_BACKGROUND:int = 0;
        public static var currentInstance:World;
        public static const HOUSE_MIN_PX:int = 24;
        public static const HOUSE_MAG_MIN:int = 10;
        public static const HOUSE_MAG_MAX:int = 2500;

        private const TICK_MAX:* = 24;

        public var uiLock:Boolean = false;
        public var objSession:SessionData = new SessionData();
        public var objResponse:ResponseData = new ResponseData();
        public var objQuestString:*;
        public var objInfo:MapInfo = new MapInfo();
        internal var FEATURE_COLLISION:Boolean = true;
        internal var CELL_MODE:String = "normal";
        public var SCALE:Number = 1;
        public var WALKSPEED:Number = 8;
        public var bitWalk:Boolean = false;
        internal var lastWalk:Date = new Date();
        public var strAreaName:String;
        public var strMapName:String;
        public var strMapFileName:String;
        public var intType:int;
        public var intKillCount:int;
        public var objLock:*;
        public var objExtra:*;
        public var objHouseData:*;
        public var objGuildData:*;
        public var returnInfo:Object;
        public var strFrame:String = "";
        public var strPad:String = "";
        public var spawnPoint:Object = new Object();
        public var FG:MovieClip;
        public var CHARS:MovieClip;
        public var TRASH:MovieClip;
        public var map:MovieClip;
        public var mapBoundsMC:MovieClip = null;
        public var zSortArr:Vector.<ZSortItem> = new Vector.<ZSortItem>();
        public var ldr_map:Loader = new AirLoader();
        private var ldr_pNPC:Loader = null;
        public var ldrC_map:LoaderContext;
        internal var preLMC:*;
        internal var zManager:MovieClip;
        public var EFAO:Object = {
            "zc":0,
            "zn":1,
            "xpc":0,
            "xpn":50,
            "xpb":false
        };
        public var arrEvent:Array;
        public var arrEventR:Array;
        public var arrSolid:Array;
        public var arrSolidR:Array;
        public var avatars:Dictionary = new Dictionary(true);
        public var myAvatar:Avatar;
        public var mondef:Array;
        public var mondefMap:Object = {};
        public var monswf:Array;
        public var monmap:Array;
        public var monsters:Vector.<Avatar> = new Vector.<Avatar>();
        public var combatAnims:Vector.<String> = new <String>["Attack1", "Attack2", "Attack3", "Attack4", "Hit", "Knockout", "Getup", "Stab", "Thrash", "Castgood", "Cast1", "Cast2", "Cast3", "Sword/ShieldFight", "Sword/ShieldAttack1", "Sword/ShieldAttack2", "ShieldBlock", "DuelWield/DaggerFight", "DuelWield/DaggerAttack1", "DuelWield/DaggerAttack2", "FistweaponFight", "FistweaponAttack1", "FistweaponAttack2", "PolearmFight", "PolearmAttack1", "PolearmAttack2", "RangedFight", "RangedAttack1", "RangedAttack2", "RangedAttack3", "UnarmedFight", "UnarmedAttack1", "UnarmedAttack2", "UnarmedAttack3", "KickAttack", "FlipAttack", "Dodge", "WhipAttack", "GunAttack", "GunAttack2", "GunAttack3", "RifleAttack", "RifleAttack2", "RifleFight", "Card"];
        public var staticAnims:Vector.<String> = new <String>["Fall", "Knockout", "Die"];
        private var _originPoint:Point = new Point(0, 0);
        private var _collisionRect:Rectangle = new Rectangle();
        private var _zSortDirty:Boolean = true;
        private var _zSortFrameCount:int = 0;
        public var bankController:BankController;
        public var shopinfo:Object;
        public var shopBuyItem:Object;
        public var enhShopID:int = -1;
        public var enhShopItems:Vector.<Object> = new Vector.<Object>();
        public var enhItem:Object;
        public var hairshopinfo:Object;
        public var mapEvents:Object;
        public var adData:Object;
        public var cellMap:Object;
        private var tbmd:BitmapData;
        public var scrollData:Object;
        public var loaderD:ApplicationDomain = AirLoader.trust(new ApplicationDomain(ApplicationDomain.currentDomain));
        public var loaderC:LoaderContext = new LoaderContext(false, loaderD);
        public var loaderContents:Vector.<Object> = new Vector.<Object>();
        public var loaderContentsFileNames:Vector.<String> = new Vector.<String>();
        public var loaderQueue:Vector.<LoaderData> = new Vector.<LoaderData>();
        public var playerDomainsCache:PlayerDomainCache = new PlayerDomainCache(20);
        public var loaderTimeouts:Object = {
            "armor":10000,
            "weapon":10000,
            "map":20000,
            "default":7000
        };
        public var loaderSlots:Vector.<LoaderSlot> = new Vector.<LoaderSlot>();
        private var loaderSlotsMap:Object = {};
        private var loadThrottleTimer:Timer = new Timer(1, 0);
        private var pendingSlots:Vector.<LoaderSlot> = new Vector.<LoaderSlot>();
        private var playerDomains:Object = {};
        public var mapLoadInProgress:Boolean = false;
        public var mapEntered:Boolean = false;
        private var mapW:int = 960;
        private var mapH:int = 550;
        private var mapNW:int = mapW;
        private var mapNH:int = mapH;
        private var mapBmps:Vector.<MapBitmapItem> = new Vector.<MapBitmapItem>();
        private var mapTimer:Timer = new Timer(2000);
        private var _rasterPoint:Point = new Point(0, 0);
        private var _rasterMatrix:Matrix = new Matrix();
        private var _rasterRect:Rectangle = new Rectangle();
        public var actions:Object = new Object();
        internal var restTimer:Timer = new Timer(2000, 1);
        internal var AATestTimer:Timer = new Timer(700, 1);
        internal var connTestTimer:Timer = new Timer(5000, 1);
        internal var autoActionTimer:Timer = new Timer(2000, 1);
        internal var potionAckTimer:Timer = new Timer(3000, 1);
        internal var potionAckActID:int = -1;
        internal var potionAckN:int = 0;
        internal var potionAckAt:int = 0;
        internal var mvTimer:Timer = new Timer(500, 1);
        internal var mvTimerObj:Object;
        internal var actionTimer:Timer;
        internal var actionMap:Vector.<Object> = new Vector.<Object>();
        internal var autoAction:Object;
        internal var actionReady:Boolean = false;
        internal var actionResults:Vector.<Object> = new Vector.<Object>();
        internal var actionResultsAura:Vector.<Object> = new Vector.<Object>();
        internal var actionResultsMon:Vector.<Object> = new Vector.<Object>();
        internal var actionID:Number = 0;
        internal var actionIDLimit:Number = 250;
        internal var actionDamage:*;
        internal var actionRangeSpamTS:Number = 0;
        internal var minLatencyOneWay:* = 20;
        internal var TcpAckDel:* = 170;
        internal var connMsgOut:* = false;
        public var mData:mapData;
        public var cHandle:cutsceneHandler;
        public var sController:soundController;
        public var chaosNames:Vector.<String> = new Vector.<String>();
        public var hideAllCapes:Boolean = false;
        public var hideOtherPets:Boolean = false;
        public var showAnimations:Boolean = true;
        public var showMonsters:Boolean = true;
        public var charMonster:MovieClip;
        public var lock:Object = {
            "loadShop":{
                "cd":3000,
                "ts":0
            },
            "loadEnhShop":{
                "cd":3000,
                "ts":0
            },
            "loadHairShop":{
                "cd":3000,
                "ts":0
            },
            "equipItem":{
                "cd":1500,
                "ts":0
            },
            "unequipItem":{
                "cd":1500,
                "ts":0
            },
            "buyItem":{
                "cd":1000,
                "ts":0
            },
            "sellItem":{
                "cd":1000,
                "ts":0
            },
            "getMapItem":{
                "cd":1000,
                "ts":0
            },
            "tryQuestComplete":{
                "cd":1250,
                "ts":0
            },
            "acceptQuest":{
                "cd":1000,
                "ts":0
            },
            "doIA":{
                "cd":1000,
                "ts":0
            },
            "rest":{
                "cd":1900,
                "ts":0
            },
            "who":{
                "cd":3000,
                "ts":0
            },
            "tfer":{
                "cd":3000,
                "ts":0
            },
            "wearItem":{
                "cd":1500,
                "ts":0
            },
            "unwearItem":{
                "cd":1500,
                "ts":0
            },
            "addLoadout":{
                "cd":1500,
                "ts":0
            },
            "removeLoadout":{
                "cd":1500,
                "ts":0
            },
            "wearLoadout":{
                "cd":3000,
                "ts":0
            },
            "equipLoadout":{
                "cd":3000,
                "ts":0
            },
            "friendshipTalk":{
                "cd":1000,
                "ts":0
            },
            "friendshipChoice":{
                "cd":1000,
                "ts":0
            },
            "friendshipInfo":{
                "cd":1500,
                "ts":0
            },
            "friendshipGift":{
                "cd":1500,
                "ts":0
            },
            "friendshipStats":{
                "cd":3000,
                "ts":0
            },
            "updateTitle":{
                "cd":1000,
                "ts":0
            },
            "dungeonQueue":{
                "cd":5000,
                "ts":0
            },
            "dungeonRejoin":{
                "cd":5000,
                "ts":0
            },
            "dungeonMTC":{
                "cd":1000,
                "ts":0
            }
        };
        public var invTree:Dictionary = new Dictionary(true);
        public var uoTree:Dictionary = new Dictionary(true);
        public var monTree:Object = {};
        public var waveTree:Dictionary = new Dictionary(true);
        public var questTree:Object = {};
        public var enhPatternTree:Object;
        public var enhp:Array = [{
            "ID":1,
            "sName":"Adventurer",
            "sDesc":"none",
            "iSTR":16,
            "iDEX":16,
            "iEND":18,
            "iINT":16,
            "iWIS":16,
            "iLCK":0
        }, {
            "ID":2,
            "sName":"Fighter",
            "sDesc":"M1",
            "iSTR":44,
            "iDEX":13,
            "iEND":43,
            "iINT":0,
            "iWIS":0,
            "iLCK":0
        }, {
            "ID":3,
            "sName":"Thief",
            "sDesc":"M2",
            "iSTR":30,
            "iDEX":45,
            "iEND":25,
            "iINT":0,
            "iWIS":0,
            "iLCK":0
        }, {
            "ID":4,
            "sName":"Armsman",
            "sDesc":"M4",
            "iSTR":38,
            "iDEX":36,
            "iEND":26,
            "iINT":0,
            "iWIS":0,
            "iLCK":0
        }, {
            "ID":5,
            "sName":"Hybrid",
            "sDesc":"M3",
            "iSTR":28,
            "iDEX":20,
            "iEND":25,
            "iINT":27,
            "iWIS":0,
            "iLCK":0
        }, {
            "ID":6,
            "sName":"Wizard",
            "sDesc":"C1",
            "iSTR":0,
            "iDEX":0,
            "iEND":10,
            "iINT":50,
            "iWIS":20,
            "iLCK":20
        }, {
            "ID":7,
            "sName":"Healer",
            "sDesc":"C2",
            "iSTR":0,
            "iDEX":0,
            "iEND":40,
            "iINT":45,
            "iWIS":15,
            "iLCK":0
        }, {
            "ID":8,
            "sName":"Spellbreaker",
            "sDesc":"C3",
            "iSTR":0,
            "iDEX":0,
            "iEND":20,
            "iINT":40,
            "iWIS":30,
            "iLCK":10
        }, {
            "ID":9,
            "sName":"Lucky",
            "sDesc":"S1",
            "iSTR":10,
            "iDEX":10,
            "iEND":10,
            "iINT":10,
            "iWIS":10,
            "iLCK":50
        }, {
            "ID":23,
            "sName":"Depths",
            "sDesc":"S1",
            "iSTR":0,
            "iDEX":0,
            "iEND":0,
            "iINT":50,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 132, 133, 131, 0)
        }, {
            "ID":10,
            "sName":"Forge",
            "sDesc":"Blacksmith",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0)
        }, {
            "ID":11,
            "sName":"Absolution",
            "sDesc":"Smith",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0),
            "DIS":true
        }, {
            "ID":12,
            "sName":"Avarice",
            "sDesc":"Smith",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0),
            "DIS":true
        }, {
            "ID":24,
            "sName":"Vainglory",
            "sDesc":"Smith",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0),
            "DIS":true
        }, {
            "ID":25,
            "sName":"Vim",
            "sDesc":"SmithP2",
            "iSTR":10,
            "iDEX":130,
            "iEND":-90,
            "iINT":0,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 57, 0xFF, 20, 0),
            "DIS":true
        }, {
            "ID":26,
            "sName":"Examen",
            "sDesc":"SmithP2",
            "iSTR":0,
            "iDEX":0,
            "iEND":-90,
            "iINT":10,
            "iWIS":130,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 181, 145, 2, 0),
            "DIS":true
        }, {
            "ID":27,
            "sName":"Pneuma",
            "sDesc":"SmithP2",
            "iSTR":24,
            "iDEX":24,
            "iEND":-90,
            "iINT":118,
            "iWIS":24,
            "iLCK":0,
            "COLOR":new ColorTransform(1, 1, 1, 1, 3, 150, 161, 0),
            "DIS":true
        }, {
            "ID":28,
            "sName":"Anima",
            "sDesc":"SmithP2",
            "iSTR":134,
            "iDEX":24,
            "iEND":-90,
            "iINT":16,
            "iWIS":16,
            "iLCK":0,
            "COLOR":new ColorTransform(1, 1, 1, 1, 254, 34, 0, 0),
            "DIS":true
        }, {
            "ID":29,
            "sName":"Penitence",
            "sDesc":"SmithP2",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0),
            "DIS":true
        }, {
            "ID":30,
            "sName":"Lament",
            "sDesc":"SmithP2",
            "iSTR":25,
            "iDEX":0,
            "iEND":0,
            "iINT":25,
            "iWIS":0,
            "iLCK":50,
            "COLOR":new ColorTransform(1, 1, 1, 1, 0xFF, 103, 0, 0),
            "DIS":true
        }, {
            "ID":32,
            "sName":"Hearty",
            "sDesc":"Grimskull Troll Enhancement",
            "iSTR":-20,
            "iDEX":-20,
            "iEND":150,
            "iINT":-20,
            "iWIS":-20,
            "iLCK":-20,
            "COLOR":new ColorTransform(1, 1, 1, 1, 220, 0, 220, 0),
            "DIS":true
        }];
        public var defaultCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
        public var whiteCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0xFF, 0xFF, 0xFF, 0);
        public var iconCT:ColorTransform = new ColorTransform(0.5, 0.5, 0.5, 1, -50, -50, -50, 0);
        public var rarityCA:Vector.<uint> = new <uint>[0x666666, 0xFFFFFF, 0x66FF00, 2663679, 0xFF00FF, 0xFFCC00, 0xFF0000];
        public var deathCT:ColorTransform = new ColorTransform(0.7, 0.7, 1, 1, -20, -20, 20, 0);
        public var monCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 30, 0, 0, 0);
        public var avtCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 40, 40, 70, 0);
        public var avtWCT:ColorTransform = new ColorTransform(0, 0, 0, 0, 0xFF, 0xFF, 0xFF, 0);
        public var avtMCT:ColorTransform = new ColorTransform(0, 0, 0, 0, 30, 0, 0, 0);
        public var avtPCT:ColorTransform = new ColorTransform(0, 0, 0, 0, 40, 40, 70, 0);
        public var statusPoisonCT:ColorTransform = new ColorTransform(-0.3, -0.3, -0.3, 0, 0, 20, 0, 0);
        public var statusStoneCT:ColorTransform = new ColorTransform(-1.3, -1.3, -1.3, 0, 100, 100, 100, 0);
        public var dmgGlowHit:GlowFilter = new GlowFilter(0, 1, 5, 5, 5, 1, false, false);
        public var dmgGlowCrit:GlowFilter = new GlowFilter(0x330000, 1, 5, 5, 5, 1, false, false);
        public var dmgGlowClean:GlowFilter = new GlowFilter(0xFFFFFF, 1, 30, 30, 2, 2);
        public var GCD:int = 1500;
        public var GCDO:int = 1500;
        public var GCDTS:Number = 0;
        public var curRoom:int = 1;
        public var modID:int = -1;
        public var partyID:int = -1;
        public var guildID:int = -1;
        public var bPvP:Boolean = false;
        public var partyMembers:Vector.<String> = new Vector.<String>();
        public var partyOwner:String = "";
        public var areaUsers:Vector.<String> = new Vector.<String>();
        public var showHPBar:Boolean = false;
        public var rootClass:MovieClip;
        public var PVPMaps:Array = [{
            "nam":"It's Us Or Them",
            "desc":"This cozy PvP map is ideal for players new to PvP in AQW.",
            "warzone":"usorthem",
            "label":"usorthem",
            "icon":"tower",
            "hidden":true
        }, {
            "nam":"Bludrut Brawl!",
            "desc":"A larger map requiring communication, coordination, and a whole lot of DPS.",
            "warzone":"bludrutbrawl",
            "label":"bludrutbrawl",
            "icon":"swords",
            "hidden":false
        }, {
            "nam":"Chaos Brawl!",
            "desc":"A larger map requiring communication, coordination, and a whole lot of DPS.",
            "warzone":"chaosbrawl",
            "label":"chaosbrawl",
            "icon":"swords",
            "hidden":false
        }, {
            "nam":"Frost Brawl!",
            "desc":"A larger map requiring communication, coordination, and a whole lot of DPS.",
            "warzone":"frostbrawl",
            "label":"frostbrawl",
            "icon":"swords",
            "hidden":false
        }, {
            "nam":"Darkovia Brawl!",
            "desc":"Join in the ancient war between werewolves and vampires!",
            "warzone":"darkoviapvp",
            "label":"darkoviapvp",
            "icon":"swords",
            "hidden":true
        }, {
            "nam":"Dage PVP!",
            "desc":"Needs Description!",
            "warzone":"dagepvp",
            "label":"dagepvp",
            "icon":"swords",
            "hidden":true
        }, {
            "nam":"Dage 1V1!",
            "desc":"Needs Description!",
            "warzone":"dage1v1",
            "label":"dage1v1",
            "icon":"swords",
            "hidden":true
        }, {
            "nam":"Doomwood Arena",
            "desc":"This arena is for one on one duels.",
            "warzone":"doomarena",
            "label":"doomarena",
            "icon":"swords",
            "hidden":true
        }];
        public var PVPQueue:Object = {
            "warzone":"",
            "ts":-1,
            "avgWait":-1
        };
        public var PVPResults:Object = {
            "pvpScore":[],
            "team":0
        };
        public var PVPFactions:Array = [];
        public var bookData:Object;
        public var lockdownPots:Boolean = false;
        public var lockdownPotsTS:Number = 0;
        public var classMissCache:Object = {};
        private var pendingMapEvents:Array = [];
        private var mapEvtWait:int = 0;
        private var intBlankWait:int = -1;
        private var bMapWarm:Boolean = false;
        private var cellWatchFrame:String = null;
        private var cellWatchTicks:int = 0;
        private var cellWatchSettle:int = 0;
        private var cellSetupStamp:String = null;
        private var propWireTicks:int = -1;
        private var cellSettleTicks:int = -1;
        private var cellSettleFrame:String = null;
        private var speed:Number;
        private var clickPts:int = 0;
        private var mva:Array = [new Date().getTime()];
        private var justRan:Boolean;
        public var CarolingMonsterKillCount:Number = 0;
        public var CarolingPad:String;
        public var TrickOrTreatMonsterDead:Boolean = false;
        public var TrickOrTreatPad:String;
        private var player_npc_pos:Point;
        public var hasModified:Boolean = false;
        public var frameCopy:Array;
        private var houseFrame:String = "";
        private var imbalancedHouseCells:Array = [];
        private var houseJson:Object;
        private var finishedCells:Array;
        private var convertTimer:Timer;
        private var activeCell:String;
        public var arrHouseItemQueue:* = [];
        public var ldr_House:Loader = new AirLoader();
        public var bankOpenHouse:Boolean = false;
        private var monLoadsSettled:int = 0;
        private var monLoadsExpected:int = 0;
        private var monLoadGen:int = 0;
        public var auraDescs:Object = {};
        private var hudAuraSeq:int = 0;
        private var mfLoadTS:int = -1000;
        public var frontFile:String = null;
        private var ticksum:Number = 0;
        private var ticklist:* = [];
        private var bfps:Boolean = false;
        private var fpsTS:Number = 0;
        private var crowdTicks:int = 0;
        private var fpsQualityCounter:int = 0;
        private var fpsArrayQuality:Array = [];
        internal var arrQuality:Array = new Array(StageQuality.LOW, StageQuality.MEDIUM, StageQuality.HIGH);
        private var fpsMobileUp:int = 0;
        private var mobileCls:Object;
        private var mobileClsLooked:Boolean = false;
        private var combatDisplayTime:uint;
        public var pend:Object = {};

        public function World(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            currentInstance = this;
            this.bankController = new BankController();
            this.map = new MovieClip();
            this.addChild(this.map);
            this.CHARS = new MovieClip();
            var _local_2:DisplayObject = this.addChild(this.CHARS);
            this.CHARS.mouseEnabled = false;
            _local_2.x = 0;
            _local_2.y = 0;
            if ((((this.rootClass.ui) && (this.rootClass.ui.monsterIcon)) && (this.rootClass.ui.monsterIcon.redX)))
            {
                this.rootClass.ui.monsterIcon.redX.visible = false;
            };
            this.TRASH = new MovieClip();
            this.addChild(this.TRASH);
            this.TRASH.mouseEnabled = false;
            this.TRASH.visible = false;
            this.TRASH.y = -1000;
            this.zManager = new MovieClip();
            this.addChild(this.zManager);
            this.FG = new MovieClip();
            this.addChild(this.FG);
            this.zManager.removeEventListener(Event.ENTER_FRAME, this.onZmanagerEnterFrame);
            this.autoActionTimer.removeEventListener("timer", this.autoActionHandler);
            this.restTimer.removeEventListener("timer", this.restRequest);
            this.AATestTimer.removeEventListener("timer", this.AATest);
            this.connTestTimer.removeEventListener("timer", this.connTest);
            this.mvTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.mvTimerHandler);
            this.mapTimer.removeEventListener(TimerEvent.TIMER, this.mapResizeCheck);
            this.zManager.addEventListener(Event.ENTER_FRAME, this.onZmanagerEnterFrame, false, 0, true);
            this.autoActionTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.autoActionHandler);
            this.restTimer.addEventListener("timer", this.restRequest);
            this.AATestTimer.addEventListener("timer", this.AATest);
            this.connTestTimer.addEventListener("timer", this.connTest);
            this.mvTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.mvTimerHandler);
            this.potionAckTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onPotionAckTimeout);
            this.potionAckTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onPotionAckTimeout);
            this.mapTimer.addEventListener(TimerEvent.TIMER, this.mapResizeCheck, false, 0, true);
            this.mapTimer.start();
            this.initLoaders();
            this.initCutscenes();
        }

        private static function zSortCompare(_arg_1:ZSortItem, _arg_2:ZSortItem):Number
        {
            return (_arg_1.oy - _arg_2.oy);
        }

        public static function get GameRoot():MovieClip
        {
            return (currentInstance.rootClass);
        }

        public static function get Bank():BankController
        {
            return (currentInstance.bankController);
        }


        public function get loaderManager():Object
        {
            return (this.loaderSlotsMap);
        }

        public function auraCatOf(_arg_1:Object):String
        {
            try
            {
                if (((!(_arg_1 == null)) && (!(_arg_1.cat == null))))
                {
                    return (String(_arg_1.cat).replace(/\s+/g, "").toLowerCase());
                };
            }
            catch(eAC:Error)
            {
            };
            return ("");
        }

        public function initPatternTree():void
        {
            var _local_1:*;
            this.enhPatternTree = {};
            for each (_local_1 in this.enhp)
            {
                this.enhPatternTree[_local_1.ID] = _local_1;
            };
        }

        public function initGuildhallData(_arg_1:Array):void
        {
            var _local_3:*;
            var _local_2:uint;
            while (_local_2 < _arg_1.length)
            {
                for (_local_3 in _arg_1[_local_2])
                {
                };
                _local_2++;
            };
        }

        public function killTimers():void
        {
            this.autoActionTimer.reset();
            this.restTimer.reset();
            this.AATestTimer.reset();
            this.connTestTimer.reset();
            this.rootClass.chatF.mute.timer.reset();
            if (this.mapTimer != null)
            {
                this.mapTimer.stop();
                this.mapTimer.removeEventListener(TimerEvent.TIMER, this.mapResizeCheck);
            };
            this.autoActionTimer.removeEventListener("timer", this.autoActionHandler);
            this.restTimer.removeEventListener("timer", this.restRequest);
            this.AATestTimer.removeEventListener("timer", this.AATest);
            this.connTestTimer.removeEventListener("timer", this.connTest);
            this.mvTimer.removeEventListener("timer", this.mvTimerHandler);
            this.potionAckTimer.reset();
            this.potionAckTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onPotionAckTimeout);
            this.rootClass.chatF.mute.timer.removeEventListener("timer", this.rootClass.chatF.unmuteMe);
        }

        public function killListeners():void
        {
            this.zManager.removeEventListener(Event.ENTER_FRAME, this.onZmanagerEnterFrame);
            removeChild(this.zManager);
        }

        public function initLoaderSlots():void
        {
            var _local_2:LoaderSlot;
            (this.loaderSlots = new Vector.<LoaderSlot>(10, true));
            var _local_1:int;
            while (_local_1 < 10)
            {
                _local_2 = new LoaderSlot(("i" + _local_1));
                (this.loaderSlots[_local_1] = _local_2);
                (this.loaderSlotsMap[("i" + _local_1)] = _local_2);
                _local_2.timer.addEventListener(TimerEvent.TIMER_COMPLETE, this.loaderTimerComplete, false, 0, true);
                _local_2.ldr.contentLoaderInfo.addEventListener(Event.COMPLETE, this.loaderCallback, false, 0, true);
                _local_2.ldr.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.loaderErrorHandler, false, 0, true);
                _local_2.ldr.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.loaderSecurityErrorHandler, false, 0, true);
                _local_2.ldr.contentLoaderInfo.addEventListener(HTTPStatusEvent.HTTP_STATUS, this.loaderHTTP, false, 0, true);
                _local_2.ldr.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS, this.loaderProgressHandler, false, 0, true);
                _local_1++;
            };
        }

        private function onLoadThrottle(_arg_1:TimerEvent):void
        {
            var _local_2:LoaderSlot;
            if (((this.pendingSlots.length > 0) && (this.loaderQueue.length > 0)))
            {
                _local_2 = this.pendingSlots.shift();
                if (_local_2.free)
                {
                    this.loadNextWith(_local_2, this.loaderQueue.shift());
                };
            };
            if (this.pendingSlots.length == 0)
            {
                this.loadThrottleTimer.stop();
            };
        }

        public function queueLoad(_arg_1:*):void
        {
            var _local_2:LoaderData;
            var _local_5:LoaderData;
            var _local_6:LoaderSlot;
            var _local_7:LoaderData;
            var _local_8:LoaderData;
            if ((_arg_1 is LoaderData))
            {
                (_local_2 = (_arg_1 as LoaderData));
            }
            else
            {
                if ((_arg_1 is Object))
                {
                    (_local_2 = LoaderData.fromObject(_arg_1));
                    if (!_local_2)
                    {
                        return;
                    };
                }
                else
                {
                    return;
                };
            };
            if (_local_2.retries <= 0)
            {
                (_local_2.retries = 1);
            };
            if (_local_2.maxRetries <= 0)
            {
                (_local_2.maxRetries = 1);
            };
            if (_local_2.priority <= 0)
            {
                (_local_2.priority = this.getDefaultPriority(_local_2));
            };
            if (_local_2.strFile != null)
            {
                (_local_2.strFile = this.rootClass.vswf(_local_2.strFile));
            };
            var _local_3:int;
            while (_local_3 < this.loaderQueue.length)
            {
                if (this.loaderQueue[_local_3].strFile == _local_2.strFile)
                {
                    _local_5 = this.loaderQueue[_local_3];
                    if (_local_2.priority > _local_5.priority)
                    {
                        if (_local_5.waiters != null)
                        {
                            for each (var _local_11:* in _local_5.waiters)
                            {
                                _local_7 = _local_11;
                                _local_11;
                                _local_2.addWaiter(_local_7);
                            };
                            (_local_5.waiters = null);
                        };
                        _local_2.addWaiter(_local_5);
                        this.loaderQueue.splice(_local_3, 1);
                        this.insertByPriority(_local_2);
                        _local_6 = this.getFreeLoader();
                        if (_local_6 != null)
                        {
                            this.loadNext(_local_6);
                        };
                    }
                    else
                    {
                        if (_local_2.waiters != null)
                        {
                            for each (_local_11 in _local_2.waiters)
                            {
                                _local_8 = _local_11;
                                _local_11;
                                _local_5.addWaiter(_local_8);
                            };
                            (_local_2.waiters = null);
                        };
                        _local_5.addWaiter(_local_2);
                    };
                    return;
                };
                _local_3++;
            };
            this.insertByPriority(_local_2);
            var _local_4:LoaderSlot = this.getFreeLoader();
            if (_local_4 != null)
            {
                this.loadNext(_local_4);
            };
        }

        private function insertByPriority(_arg_1:LoaderData):void
        {
            var _local_2:int;
            while (_local_2 < this.loaderQueue.length)
            {
                if (_arg_1.priority > this.loaderQueue[_local_2].priority)
                {
                    this.loaderQueue.splice(_local_2, 0, _arg_1);
                    return;
                };
                _local_2++;
            };
            this.loaderQueue.push(_arg_1);
        }

        private function getDefaultPriority(_arg_1:LoaderData):int
        {
            if (((!(_arg_1.avt == null)) && (_arg_1.avt == this.myAvatar)))
            {
                return ((_arg_1.sES == "Weapon") ? World.PRIORITY_CRITICAL : World.PRIORITY_HIGH);
            };
            if (_arg_1.loadType == "map")
            {
                return (World.PRIORITY_HIGH);
            };
            if (((_arg_1.loadType == "armor") || (_arg_1.loadType == "weapon")))
            {
                return (World.PRIORITY_NORMAL);
            };
            return (World.PRIORITY_NORMAL);
        }

        private function bustRetryURL(_arg_1:LoaderData):void
        {
            if (((((_arg_1 == null) || (_arg_1.avt == null)) || (!(_arg_1.avt == this.myAvatar))) || (_arg_1.strFile == null)))
            {
                return;
            };
            var _local_2:String = _arg_1.strFile;
            var _local_3:int = _local_2.indexOf("?r=");
            if (_local_3 < 0)
            {
                (_local_3 = _local_2.indexOf("&r="));
            };
            if (_local_3 >= 0)
            {
                (_local_2 = _local_2.substring(0, _local_3));
            };
            (_arg_1.strFile = ((_local_2 + ((_local_2.indexOf("?") < 0) ? "?r=" : "&r=")) + uint((Math.random() * 0xFFFFFF))));
        }

        private function invokeCB(fn:Function, arg:*):void
        {
            if (fn != null)
            {
                try
                {
                    (fn(arg));
                }
                catch(err:Error)
                {
                    rootClass.debugMessage(("Loader cb error: " + err.message));
                };
            };
        }

        private function fireComplete(_arg_1:LoaderData, _arg_2:Event):void
        {
            var _local_3:LoaderData;
            if (_arg_1 == null)
            {
                return;
            };
            this.invokeCB(_arg_1.callBackA, _arg_2);
            if (_arg_1.waiters != null)
            {
                for each (var _local_6:* in _arg_1.waiters)
                {
                    _local_3 = _local_6;
                    _local_6;
                    if (((!(_local_3 == null)) && (!(_local_3.cancelled))))
                    {
                        this.invokeCB(_local_3.callBackA, _arg_2);
                    };
                };
            };
        }

        private function fireError(_arg_1:LoaderData, _arg_2:*):void
        {
            var _local_3:LoaderData;
            if (_arg_1 == null)
            {
                return;
            };
            this.invokeCB(_arg_1.callBackB, _arg_2);
            if (_arg_1.waiters != null)
            {
                for each (var _local_6:* in _arg_1.waiters)
                {
                    _local_3 = _local_6;
                    _local_6;
                    if (((!(_local_3 == null)) && (!(_local_3.cancelled))))
                    {
                        this.invokeCB(_local_3.callBackB, _arg_2);
                    };
                };
            };
        }

        private function promoteWaiter(_arg_1:LoaderData, _arg_2:*=null):LoaderData
        {
            var _local_5:LoaderData;
            if (((_arg_1 == null) || (_arg_1.waiters == null)))
            {
                return (null);
            };
            var _local_3:LoaderData;
            var _local_4:Vector.<LoaderData> = new Vector.<LoaderData>();
            for each (var _local_8:* in _arg_1.waiters)
            {
                _local_5 = _local_8;
                _local_8;
                if (!(((_local_5 == null) || (_local_5.cancelled)) || ((!(_arg_2 == null)) && (_local_5.avt == _arg_2))))
                {
                    if (_local_3 == null)
                    {
                        (_local_3 = _local_5);
                    }
                    else
                    {
                        _local_4.push(_local_5);
                    };
                };
            };
            if (_local_3 != null)
            {
                (_local_3.waiters = ((_local_4.length > 0) ? _local_4 : null));
            };
            (_arg_1.waiters = null);
            return (_local_3);
        }

        public function loaderCallback(_arg_1:Event):void
        {
            var _local_2:Loader = _arg_1.target.loader;
            var _local_3:LoaderSlot = this.getLoaderHost(_local_2);
            (this.classMissCache = {});
            var _local_4:LoaderData = ((_local_3 != null) ? _local_3.loaderData : null);
            if (_local_3 != null)
            {
                (_local_3.loaderData = null);
            };
            if (_local_4 != null)
            {
                this.fireComplete(_local_4, _arg_1);
                _local_4.dispose();
            };
            this.closeLoader(_local_3, true);
        }

        public function loaderHTTP(_arg_1:HTTPStatusEvent):void
        {
            var _local_2:LoaderSlot;
            var _local_3:String;
            if (((!(_arg_1.status == 200)) && (this.rootClass.litePreference.data.bDebugger)))
            {
                _local_2 = this.getLoaderHostByLoaderInfo(_arg_1.currentTarget);
                if (_local_2)
                {
                    trace(((("[Load] ERR loaderHTTP: " + _local_2.url) + " status ") + _arg_1.status));
                    _local_3 = ((("Queue: " + _local_2.url) + ";") + _arg_1.status);
                    this.rootClass.debugMessage(_local_3);
                };
            };
        }

        public function loaderErrorHandler(_arg_1:IOErrorEvent):void
        {
            var _local_5:LoaderError;
            var _local_2:String = _arg_1.toString();
            var _local_3:* = "";
            if (_local_2.indexOf("URL: ") >= 0)
            {
                (_local_3 = _local_2.substr((_local_2.indexOf("URL: ") + 5)));
                (_local_3 = _local_3.substr(0, (_local_3.length - 1)));
            };
            var _local_4:LoaderSlot;
            try
            {
                (_local_4 = this.getLoaderHost((_arg_1.target.loader as Loader)));
            }
            catch(errHost:Error)
            {
            };
            if (_local_4 == null)
            {
                (_local_4 = this.getLoaderHostByURL(_local_3));
            };
            if (((!(_local_4 == null)) && (_local_4.loaderData)))
            {
                _local_5 = LoaderError.fromIOError(_arg_1, _local_4.url, _local_4.loaderData);
                if (((_local_5.shouldRetry()) && (_local_4.loaderData.retries > 0)))
                {
                    _local_4.loaderData.retries--;
                    this.bustRetryURL(_local_4.loaderData);
                    this.loaderQueue.push(_local_4.loaderData);
                    (_local_4.loaderData = null);
                    this.closeLoader(_local_4, false, false, true);
                }
                else
                {
                    this.rootClass.debugMessage(((("Failed to load, Linkage: " + _local_4.loaderData.sES) + ", File: ") + _local_4.loaderData.strFile));
                    this.fireError(_local_4.loaderData, _local_5);
                    this.closeLoader(_local_4, false, false, true);
                };
            }
            else
            {
                this.closeLoader(_local_4, false, false, true);
            };
        }

        private function loaderProgressHandler(_arg_1:ProgressEvent):void
        {
            var _local_4:Object;
            var _local_2:* = _arg_1.currentTarget;
            var _local_3:LoaderSlot = this.getLoaderHostByLoaderInfo(_local_2);
            if (_local_3 != null)
            {
                (_local_3.isOpen = true);
                if (((_local_3.loaderData) && (!(_local_3.loaderData.callBackProgress == null))))
                {
                    try
                    {
                        _local_4 = {
                            "loaderData":_local_3.loaderData,
                            "bytesLoaded":_arg_1.bytesLoaded,
                            "bytesTotal":_arg_1.bytesTotal,
                            "progress":((_arg_1.bytesTotal > 0) ? (_arg_1.bytesLoaded / _arg_1.bytesTotal) : 0),
                            "slot":_local_3.id
                        };
                        _local_3.loaderData.callBackProgress(_local_4);
                    }
                    catch(err:Error)
                    {
                    };
                };
            };
        }

        private function loaderTimerComplete(_arg_1:TimerEvent):void
        {
            var _local_3:Number;
            var _local_2:LoaderSlot = this.getLoaderHostByTimer(Timer(_arg_1.currentTarget));
            if (_local_2 != null)
            {
                _local_2.timer.reset();
                if (((!(_local_2.isOpen)) && (!((_local_2.ldr is AirLoader) && (AirLoader(_local_2.ldr).opened)))))
                {
                    if (((_local_2.loaderData) && (_local_2.loaderData.retries > 0)))
                    {
                        _local_2.loaderData.retries--;
                        this.bustRetryURL(_local_2.loaderData);
                        this.loaderQueue.push(_local_2.loaderData);
                        (_local_2.loaderData = null);
                    }
                    else
                    {
                        this.fireError(_local_2.loaderData, null);
                    };
                    this.closeLoader(_local_2, false, true);
                }
                else
                {
                    if (!_local_2.free)
                    {
                        _local_3 = -1;
                        try
                        {
                            (_local_3 = _local_2.ldr.contentLoaderInfo.bytesLoaded);
                            if ((_local_2.ldr is AirLoader))
                            {
                                (_local_3 = Math.max(_local_3, AirLoader(_local_2.ldr).bytesFetched));
                            };
                        }
                        catch(errB:Error)
                        {
                        };
                        if (_local_3 > _local_2.lastBytes)
                        {
                            (_local_2.lastBytes = _local_3);
                            _local_2.timer.start();
                        }
                        else
                        {
                            if (((_local_2.loaderData) && (_local_2.loaderData.retries > 0)))
                            {
                                _local_2.loaderData.retries--;
                                this.bustRetryURL(_local_2.loaderData);
                                this.loaderQueue.push(_local_2.loaderData);
                                (_local_2.loaderData = null);
                                this.closeLoader(_local_2, false, false);
                            }
                            else
                            {
                                this.fireError(_local_2.loaderData, null);
                                this.closeLoader(_local_2, false, false);
                            };
                        };
                    };
                };
            };
        }

        public function getLoaderHost(_arg_1:Loader):LoaderSlot
        {
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                if (this.loaderSlots[_local_2].ldr == _arg_1)
                {
                    return (this.loaderSlots[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getLoaderHostByLoaderInfo(_arg_1:*):LoaderSlot
        {
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                if (this.loaderSlots[_local_2].ldr.contentLoaderInfo == _arg_1)
                {
                    return (this.loaderSlots[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getLoaderHostByTimer(_arg_1:Timer):LoaderSlot
        {
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                if (this.loaderSlots[_local_2].timer == _arg_1)
                {
                    return (this.loaderSlots[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getLoaderHostByURL(_arg_1:String):LoaderSlot
        {
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                if (((((_arg_1) && (this.loaderSlots[_local_2].url)) && (this.loaderSlots[_local_2].url.length > 0)) && (_arg_1.indexOf(this.loaderSlots[_local_2].url) > -1)))
                {
                    return (this.loaderSlots[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getFreeLoader():LoaderSlot
        {
            var _local_1:int;
            if (this.loaderQueue.length > 0)
            {
                _local_1 = 0;
                while (_local_1 < this.loaderSlots.length)
                {
                    if (this.loaderSlots[_local_1].free)
                    {
                        return (this.loaderSlots[_local_1]);
                    };
                    _local_1++;
                };
                return (null);
            };
            return (null);
        }

        public function closeLoader(_arg_1:LoaderSlot, _arg_2:Boolean=true, _arg_3:Boolean=true, _arg_4:Boolean=true):void
        {
            var _local_5:MovieClip;
            var _local_6:LoaderSlot;
            if (!_arg_1)
            {
                return;
            };
            _arg_1.timer.stop();
            _arg_1.timer.reset();
            try
            {
                if ((((_arg_1.ldr) && (!(_arg_1.ldr.content == null))) && (_arg_1.ldr.content is MovieClip)))
                {
                    _local_5 = MovieClip(_arg_1.ldr.content);
                    if (_local_5.parent == _arg_1.ldr)
                    {
                        _local_5.stop();
                        this.rootClass.recursiveStop(_local_5);
                    };
                };
            }
            catch(e:Error)
            {
            };
            if (((!(_arg_2)) || (!(_arg_3))))
            {
                try
                {
                    _arg_1.ldr.close();
                }
                catch(e:Error)
                {
                };
                try
                {
                    _arg_1.ldr.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
            };
            if (_arg_1.loaderData)
            {
                _arg_1.loaderData.dispose();
            };
            _arg_1.reset();
            if (((_arg_4) && (this.loaderQueue.length > 0)))
            {
                _local_6 = this.getFreeLoader();
                if (_local_6 != null)
                {
                    this.loadNext(_local_6);
                };
            };
        }

        public function loaderSecurityErrorHandler(_arg_1:SecurityErrorEvent):void
        {
            var _local_5:LoaderError;
            var _local_2:String = _arg_1.toString();
            trace(("[Load] ERR loaderSecurityErrorHandler: " + _local_2));
            this.rootClass.debugMessage(("Security Error: " + _local_2));
            var _local_3:* = "";
            if (_local_2.indexOf("URL: ") > -1)
            {
                (_local_3 = _local_2.substr((_local_2.indexOf("URL: ") + 5)));
                (_local_3 = _local_3.substr(0, (_local_3.length - 1)));
            };
            var _local_4:LoaderSlot;
            try
            {
                (_local_4 = this.getLoaderHost((_arg_1.target.loader as Loader)));
            }
            catch(errHost:Error)
            {
            };
            if (_local_4 == null)
            {
                (_local_4 = this.getLoaderHostByURL(_local_3));
            };
            if (_local_4 != null)
            {
                _local_5 = LoaderError.fromSecurityError(_local_3, _local_4.loaderData);
                this.fireError(_local_4.loaderData, _local_5);
            };
            this.closeLoader(_local_4, false, false);
        }

        public function initLoaders():void
        {
            if (this.loaderSlots.length == 0)
            {
                this.initLoaderSlots();
            };
        }

        public function clearLoaders(_arg_1:Boolean=false):void
        {
            var _local_3:LoaderSlot;
            var _local_4:MovieClip;
            var _local_5:LoaderData;
            var _local_6:String;
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                _local_3 = this.loaderSlots[_local_2];
                if (((((!(_local_3.loaderData == null)) && (!(this.myAvatar == null))) && (_local_3.loaderData.avt == this.myAvatar)) && (!(_local_3.loaderData.cancelled))))
                {
                    this.fireError(_local_3.loaderData, null);
                };
                _local_3.timer.stop();
                _local_3.timer.reset();
                try
                {
                    _local_3.ldr.close();
                }
                catch(e:Error)
                {
                };
                try
                {
                    if (((!(_local_3.ldr.content == null)) && (_local_3.ldr.content is MovieClip)))
                    {
                        _local_4 = MovieClip(_local_3.ldr.content);
                        _local_4.stop();
                        this.rootClass.recursiveStop(_local_4);
                    };
                }
                catch(e:Error)
                {
                };
                try
                {
                    _local_3.ldr.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
                if (_local_3.loaderData)
                {
                    _local_3.loaderData.dispose();
                };
                _local_3.reset();
                _local_2++;
            };
            _local_2 = 0;
            while (_local_2 < this.loaderQueue.length)
            {
                _local_5 = this.loaderQueue[_local_2];
                if (((((!(_local_5 == null)) && (!(this.myAvatar == null))) && (_local_5.avt == this.myAvatar)) && (!(_local_5.cancelled))))
                {
                    this.fireError(_local_5, null);
                };
                if (_local_5)
                {
                    _local_5.dispose();
                };
                _local_2++;
            };
            (this.loaderQueue = new Vector.<LoaderData>());
            if (_arg_1)
            {
                this.playerDomainsCache.clear();
                for (var _local_9:* in this.playerDomains)
                {
                    _local_6 = _local_9;
                    _local_9;
                    delete this.playerDomains[_local_6];
                };
                (this.playerDomains = {});
            };
            (this.loaderD = AirLoader.trust(new ApplicationDomain(ApplicationDomain.currentDomain)));
            (this.loaderC = new LoaderContext(false, this.loaderD));
            (this.classMissCache = {});
            if (System.totalMemory > ((200 * 0x0400) * 0x0400))
            {
                try
                {
                    System.gc();
                    System.gc();
                }
                catch(e:Error)
                {
                };
            }
            else
            {
                try
                {
                    System.gc();
                }
                catch(e:Error)
                {
                };
            };
        }

        public function killLoaders():void
        {
            var _local_2:LoaderSlot;
            var _local_1:int;
            while (_local_1 < this.loaderSlots.length)
            {
                _local_2 = this.loaderSlots[_local_1];
                _local_2.timer.stop();
                _local_2.timer.reset();
                _local_2.reset();
                _local_1++;
            };
            (this.loaderQueue = new Vector.<LoaderData>());
        }

        public function loadNext(_arg_1:LoaderSlot):void
        {
            var _local_2:LoaderData;
            if (this.loaderQueue.length > 0)
            {
                _local_2 = this.loaderQueue.shift();
                this.loadNextWith(_arg_1, _local_2);
            };
        }

        private function loadNextWith(slot:LoaderSlot, ld:LoaderData):void
        {
            var u:URLRequest;
            if (((!(slot)) || (!(ld))))
            {
                return;
            };
            u = new URLRequest(ld.strFile);
            var c:LoaderContext = this.loaderC;
            slot.assign(ld);
            (slot.url = u.url);
            if ((((!(ld.avt == null)) && (ld.avt == this.myAvatar)) && (!(ld.sES == null))))
            {
                (c = this.mapPlayerAssetClass(ld.sES));
            };
            try
            {
                slot.ldr.load(u, c);
            }
            catch(e:Error)
            {
                trace(((("[Load] ERR loadNextWith: " + u.url) + " ") + e.message));
                fireError(ld, null);
                closeLoader(slot, false, false, true);
                return;
            };
            (slot.isOpen = false);
            slot.timer.reset();
            slot.timer.start();
        }

        private function mapPlayerAssetClass(_arg_1:String):LoaderContext
        {
            var _local_2:LoaderContext = this.playerDomainsCache.getContext(_arg_1);
            if (this.playerDomains[_arg_1] == null)
            {
                (this.playerDomains[_arg_1] = {
                    "loaderD":null,
                    "loaderC":_local_2
                });
            };
            return (_local_2);
        }

        public function cancelLoad(_arg_1:*):Boolean
        {
            var _local_3:LoaderData;
            var _local_4:int;
            var _local_5:LoaderData;
            var _local_6:LoaderData;
            var _local_7:String;
            var _local_2:Boolean;
            if ((_arg_1 is LoaderData))
            {
                _local_3 = (_arg_1 as LoaderData);
                _local_4 = 0;
                while (_local_4 < this.loaderSlots.length)
                {
                    if (this.loaderSlots[_local_4].loaderData == _local_3)
                    {
                        (_local_3.cancelled = true);
                        _local_5 = this.promoteWaiter(_local_3);
                        this.closeLoader(this.loaderSlots[_local_4], false, false, true);
                        if (_local_5 != null)
                        {
                            this.queueLoad(_local_5);
                        };
                        (_local_2 = true);
                        break;
                    };
                    _local_4++;
                };
                _local_4 = 0;
                while (_local_4 < this.loaderQueue.length)
                {
                    if (this.loaderQueue[_local_4] == _local_3)
                    {
                        (_local_3.cancelled = true);
                        _local_6 = this.promoteWaiter(_local_3);
                        _local_3.dispose();
                        this.loaderQueue.splice(_local_4, 1);
                        if (_local_6 != null)
                        {
                            this.queueLoad(_local_6);
                        };
                        (_local_2 = true);
                        break;
                    };
                    _local_4++;
                };
            }
            else
            {
                if ((_arg_1 is String))
                {
                    _local_7 = (_arg_1 as String);
                    _local_4 = 0;
                    while (_local_4 < this.loaderSlots.length)
                    {
                        if (((this.loaderSlots[_local_4].url) && (this.loaderSlots[_local_4].url.indexOf(_local_7) >= 0)))
                        {
                            if (this.loaderSlots[_local_4].loaderData)
                            {
                                (this.loaderSlots[_local_4].loaderData.cancelled = true);
                            };
                            this.closeLoader(this.loaderSlots[_local_4], false, false, true);
                            (_local_2 = true);
                        };
                        _local_4++;
                    };
                    _local_4 = 0;
                    while (_local_4 < this.loaderQueue.length)
                    {
                        if (((this.loaderQueue[_local_4].strFile) && (this.loaderQueue[_local_4].strFile.indexOf(_local_7) >= 0)))
                        {
                            (this.loaderQueue[_local_4].cancelled = true);
                            this.loaderQueue[_local_4].dispose();
                            this.loaderQueue.splice(_local_4, 1);
                            (_local_2 = true);
                            _local_4--;
                        };
                        _local_4++;
                    };
                };
            };
            return (_local_2);
        }

        public function cancelAvatarLoads(_arg_1:*):int
        {
            var _local_5:LoaderData;
            var _local_6:LoaderData;
            var _local_7:LoaderData;
            var _local_2:int;
            var _local_3:Vector.<LoaderData> = new Vector.<LoaderData>();
            var _local_4:int;
            while (_local_4 < this.loaderSlots.length)
            {
                if (((this.loaderSlots[_local_4].loaderData) && (this.loaderSlots[_local_4].loaderData.avt == _arg_1)))
                {
                    (this.loaderSlots[_local_4].loaderData.cancelled = true);
                    _local_6 = this.promoteWaiter(this.loaderSlots[_local_4].loaderData, _arg_1);
                    if (_local_6 != null)
                    {
                        _local_3.push(_local_6);
                    };
                    this.closeLoader(this.loaderSlots[_local_4], false, false, true);
                    _local_2++;
                };
                _local_4++;
            };
            (_local_4 = 0);
            while (_local_4 < this.loaderQueue.length)
            {
                if (this.loaderQueue[_local_4].avt == _arg_1)
                {
                    (this.loaderQueue[_local_4].cancelled = true);
                    _local_7 = this.promoteWaiter(this.loaderQueue[_local_4], _arg_1);
                    if (_local_7 != null)
                    {
                        _local_3.push(_local_7);
                    };
                    this.loaderQueue[_local_4].dispose();
                    this.loaderQueue.splice(_local_4, 1);
                    _local_2++;
                }
                else
                {
                    _local_4++;
                };
            };
            for each (var _local_10:* in _local_3)
            {
                _local_5 = _local_10;
                _local_10;
                this.queueLoad(_local_5);
            };
            return (_local_2);
        }

        public function cancelAllLoads():int
        {
            var _local_1:int;
            var _local_2:int;
            while (_local_2 < this.loaderSlots.length)
            {
                if (!this.loaderSlots[_local_2].free)
                {
                    if (this.loaderSlots[_local_2].loaderData)
                    {
                        (this.loaderSlots[_local_2].loaderData.cancelled = true);
                        _local_1++;
                    };
                    this.closeLoader(this.loaderSlots[_local_2], false, false, false);
                };
                _local_2++;
            };
            _local_2 = 0;
            while (_local_2 < this.loaderQueue.length)
            {
                (this.loaderQueue[_local_2].cancelled = true);
                this.loaderQueue[_local_2].dispose();
                _local_1++;
                _local_2++;
            };
            (this.loaderQueue = new Vector.<LoaderData>());
            return (_local_1);
        }

        public function getClass(_arg_1:String):Class
        {
            var _local_2:Class;
            var _local_4:String;
            var _local_5:*;
            var _local_6:LoaderContext;
            if (((_arg_1 == null) || (_arg_1.replace(/\s/g, "").length == 0)))
            {
                return (null);
            };
            if (this.classMissCache[_arg_1])
            {
                return (null);
            };
            try
            {
                (_local_2 = (getDefinitionByName(_arg_1) as Class));
                if (_local_2 != null)
                {
                    return (_local_2);
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                (_local_2 = (this.rootClass.assetsDomain.getDefinition(_arg_1) as Class));
                if (_local_2 != null)
                {
                    return (_local_2);
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                (_local_2 = (this.loaderD.getDefinition(_arg_1) as Class));
                if (_local_2 != null)
                {
                    return (_local_2);
                };
            }
            catch(e:Error)
            {
            };
            var _local_3:Object = this.playerDomainsCache.getStats();
            if (((_local_3) && (_local_3.entries)))
            {
                for each (var _local_9:* in _local_3.entries)
                {
                    _local_5 = _local_9;
                    _local_9;
                    try
                    {
                        _local_6 = this.playerDomainsCache.getContext(_local_5);
                        if (((_local_6) && (_local_6.applicationDomain.hasDefinition(_arg_1))))
                        {
                            return (_local_6.applicationDomain.getDefinition(_arg_1) as Class);
                        };
                    }
                    catch(e:Error)
                    {
                    };
                };
            };
            for (_local_9 in this.playerDomains)
            {
                _local_4 = _local_9;
                _local_9;
                try
                {
                    if (((this.playerDomains[_local_4].loaderD) && (this.playerDomains[_local_4].loaderD.hasDefinition(_arg_1))))
                    {
                        return (this.playerDomains[_local_4].loaderD.getDefinition(_arg_1) as Class);
                    };
                }
                catch(e:Error)
                {
                };
            };
            (this.classMissCache[_arg_1] = true);
            trace(("[Load] ERR getClass: could not find " + _arg_1));
            if (!this.rootClass.litePreference.data.dOptions["debugLinkage"])
            {
                this.rootClass.debugMessage(("Failed to find Linkage: " + _arg_1));
            };
            return (null);
        }

        public function loadMap(_arg_1:String):*
        {
            if (_arg_1.indexOf("cdn.aq.com") == -1)
            {
                (_arg_1 = ((this.rootClass.getFilePath() + "maps/") + _arg_1));
            };
            trace(("[Map] loadMap: " + _arg_1));
            this.rootClass.mcConnDetail.showConn("Loading Map Files...");
            (this.mapEntered = false);
            (this.bMapWarm = false);
            this.monLoadGen++;
            if (this.cHandle != null)
            {
                this.cHandle.cancel();
            };
            (this.pendingMapEvents.length = 0);
            removeEventListener(Event.ENTER_FRAME, this.flushMapEvents);
            if (this.map != null)
            {
                try
                {
                    this.map.gotoAndStop("Wait");
                }
                catch(e:Error)
                {
                };
                this.removeChild(this.map);
                (this.map = null);
            };
            this.ldr_map.contentLoaderInfo.removeEventListener(Event.INIT, this.onMapLoadInit);
            this.ldr_map.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onMapLoadComplete);
            this.ldr_map.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onMapLoadError);
            this.ldr_map.contentLoaderInfo.removeEventListener(HTTPStatusEvent.HTTP_STATUS, this.onMapHTTPError);
            this.ldr_map.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onMapLoadProgress);
            this.ldr_map.uncaughtErrorEvents.removeEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onMapUncaughtError);
            (this.ldr_map = new AirLoader());
            (this.ldrC_map = new LoaderContext(false, new ApplicationDomain(ApplicationDomain.currentDomain)));
            this.ldr_map.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, this.onMapUncaughtError, false, 0, true);
            this.ldr_map.contentLoaderInfo.addEventListener(Event.INIT, this.onMapLoadInit, false, 0, true);
            this.ldr_map.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onMapLoadComplete, false, 0, true);
            this.ldr_map.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onMapLoadError, false, 0, true);
            this.ldr_map.contentLoaderInfo.addEventListener(HTTPStatusEvent.HTTP_STATUS, this.onMapHTTPError, false, 0, true);
            this.ldr_map.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS, this.onMapLoadProgress, false, 0, true);
            this.ldr_map.load(new URLRequest(this.rootClass.vswf(_arg_1)), this.ldrC_map);
            this.rootClass.clearPopups();
        }

        public function removeMapListeners():void
        {
            this.ldr_map.contentLoaderInfo.removeEventListener(Event.INIT, this.onMapLoadInit);
            this.ldr_map.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onMapLoadComplete);
            this.ldr_map.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onMapLoadError);
            this.ldr_map.contentLoaderInfo.removeEventListener(HTTPStatusEvent.HTTP_STATUS, this.onMapHTTPError);
            this.ldr_map.contentLoaderInfo.removeEventListener(ProgressEvent.PROGRESS, this.onMapLoadProgress);
        }

        private function onMapHTTPError(_arg_1:HTTPStatusEvent):void
        {
            var _local_2:String;
            if (((!(_arg_1.status == 200)) && (this.rootClass.litePreference.data.bDebugger)))
            {
                (this.mapLoadInProgress = false);
                trace(("[Map] ERR onMapHTTPError: status " + _arg_1.status));
                _local_2 = ((("Map File: " + this.ldr_map.contentLoaderInfo.url) + ";") + _arg_1.status);
                this.rootClass.debugMessage(_local_2);
                this.removeMapListeners();
                this.rootClass.mcConnDetail.showError(_local_2);
            };
        }

        private function onMapLoadProgress(_arg_1:ProgressEvent):void
        {
            var _local_2:int = int(Math.floor(((_arg_1.bytesLoaded / _arg_1.bytesTotal) * 100)));
            this.rootClass.mcConnDetail.showConn((("Loading Map... " + _local_2) + "%"));
        }

        private function onMapLoadError(_arg_1:IOErrorEvent):*
        {
            trace(("[Map] ERR onMapLoadError: " + _arg_1.text));
            (this.mapLoadInProgress = false);
            this.removeMapListeners();
            if (this.rootClass.litePreference.data.bDebugger)
            {
                this.rootClass.debugMessage(("Failed to load Map: " + _arg_1));
            }
            else
            {
                this.rootClass.mcConnDetail.showError("Loading Map Files... Failed!");
            };
        }

        private function onMapUncaughtError(_arg_1:UncaughtErrorEvent):void
        {
            var _local_2:Error;
            _arg_1.preventDefault();
            _arg_1.stopImmediatePropagation();
            try
            {
                _local_2 = (_arg_1.error as Error);
                this.rootClass.debugMessage(("suppressed map error: " + ((_local_2 != null) ? _local_2.message : String(_arg_1.error))));
            }
            catch(e2:Error)
            {
            };
        }

        private function onMapLoadInit(_arg_1:Event):void
        {
            (this.map = MovieClip(this.ldr_map.content));
            if (((!(this.map == null)) && (!(this.map.parent == this))))
            {
                (addChildAt(this.map, 0).x = 0);
            };
        }

        private function onMapLoadComplete(_arg_1:Event):*
        {
            trace(("[Map] onMapLoadComplete: " + _arg_1.target.url));
            (this.rootClass.ui.visible = true);
            (this.mapLoadInProgress = false);
            (this.map = MovieClip(this.ldr_map.content));
            if (((!(this.map == null)) && (!(this.map.parent == this))))
            {
                (addChildAt(this.map, 0).x = 0);
            };
            (this.CHARS.x = 0);
            this.resetSpawnPoint();
            if (((!(this.mondef == null)) && (this.mondef.length)))
            {
                this.initMonsters(this.mondef, this.monmap);
            }
            else
            {
                this.enterMap();
            };
            if (((this.isMyHouse()) && (!(this.rootClass.ui.mcPopup.currentLabel == "House"))))
            {
                this.rootClass.ui.mcPopup.fOpen("House");
            };
            if (((this.rootClass.cMenuUI) && (this.rootClass.cMenuUI.isMenuOpen())))
            {
                this.rootClass.cMenuUI.reDraw();
            };
        }

        public function reloadCurrentMap():void
        {
            this.cleanupMap();
            this.clearMonstersAndProps();
            this.loadMap(((this.strMapFileName + "?") + Math.random()));
        }

        public function enterMap():void
        {
            var _local_1:* = this.uoTreeLeaf(this.rootClass.sfc.myUserName);
            if (((!(this.cHandle == null)) && (this.cHandle.isPending())))
            {
                trace("[Map] enterMap: cutscene pending, deferring spawn move");
            }
            else
            {
                if (((this.intType == 0) || (this.returnInfo == null)))
                {
                    trace(((("[Map] enterMap: cell " + _local_1.strFrame) + " pad ") + _local_1.strPad));
                    this.moveToCell(_local_1.strFrame, _local_1.strPad);
                }
                else
                {
                    this.moveToCell(this.returnInfo.strCell, this.returnInfo.strPad);
                    (this.returnInfo = null);
                };
            };
            this.initMapEvents();
            this.rootClass.mcConnDetail.hideConn();
            if (!this.rootClass.litePreference.data.bHideUI)
            {
                (this.rootClass.ui.mcInterface.areaList.visible = true);
            };
            if (this.myAvatar != null)
            {
                this.rootClass.showPortrait(this.myAvatar);
            };
            if (this.isMyHouse())
            {
                this.initMassConvert();
            };
            (this.mapEntered = true);
        }

        public function setReturnInfo(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            (this.returnInfo = new Object());
            (this.returnInfo.strMap = _arg_1);
            (this.returnInfo.strCell = _arg_2);
            (this.returnInfo.strPad = _arg_3);
        }

        private function breakCircularRefs():void
        {
            var _local_1:Avatar;
            var _local_2:Avatar;
            var _local_3:Object;
            var _local_4:Object;
            for each (var _local_7:* in this.avatars)
            {
                _local_1 = _local_7;
                _local_7;
                if ((((!(_local_1 == null)) && (!(_local_1.dataLeaf == null))) && (!(_local_1.dataLeaf.auras == null))))
                {
                    for each (var _local_9:* in _local_1.dataLeaf.auras)
                    {
                        _local_3 = _local_9;
                        _local_9;
                        (_local_3.casterType = null);
                        (_local_3.casterId = null);
                    };
                };
            };
            for each (_local_7 in this.monsters)
            {
                _local_2 = _local_7;
                _local_7;
                if ((((!(_local_2 == null)) && (!(_local_2.dataLeaf == null))) && (!(_local_2.dataLeaf.auras == null))))
                {
                    for each (_local_9 in _local_2.dataLeaf.auras)
                    {
                        _local_4 = _local_9;
                        _local_9;
                        (_local_4.casterType = null);
                        (_local_4.casterId = null);
                    };
                };
            };
        }

        public function hideCharsForBlank():void
        {
            var _local_1:int;
            while (_local_1 < this.CHARS.numChildren)
            {
                (this.CHARS.getChildAt(_local_1).visible = false);
                _local_1++;
            };
            this.hideAvatarsForCellChange();
        }

        public function exitCell(_arg_1:Boolean=false):void
        {
            if (!_arg_1)
            {
                this.hideCharsForBlank();
            };
            this.mvTimerKill();
            this.exitCombat();
            this.breakCircularRefs();
            (this.arrSolid = []);
            (this.arrEvent = []);
            (this.arrSolidR = []);
            (this.arrEventR = []);
            (this.cellSetupStamp = null);
            this.rootClass.clearPopups(["House"]);
            if (this.myAvatar != null)
            {
                (this.myAvatar.targets = {});
                if (this.myAvatar.pMC != null)
                {
                    this.myAvatar.pMC.stopWalking();
                };
                if (this.myAvatar.petMC != null)
                {
                    this.myAvatar.petMC.stopWalking();
                };
                if (this.myAvatar.target != null)
                {
                    this.setTarget(null);
                };
            };
            (this.rootClass.sfcSocial = false);
            this.rootClass.ui.mcInterface.areaList.gotoAndStop("init");
        }

        public function cleanupMap():void
        {
            if (this.ldr_map != null)
            {
                try
                {
                    this.ldr_map.close();
                }
                catch(e:Error)
                {
                };
                try
                {
                    this.ldr_map.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
            };
            if (((!(this.sController == null)) && (!(this.sController.mChannel == null))))
            {
                try
                {
                    this.sController.mChannel.stop();
                }
                catch(e:Error)
                {
                };
            };
            try
            {
                this.killWalkObjects();
            }
            catch(eKW:Error)
            {
                trace(("[Map] ERR cleanupMap killWalkObjects: " + eKW.message));
            };
            try
            {
                this.clearMapBmps();
            }
            catch(eBmp:Error)
            {
                trace(("[Map] ERR cleanupMap clearMapBmps: " + eBmp.message));
            };
            if (((!(this.mapTimer == null)) && (this.mapTimer.running)))
            {
                this.mapTimer.stop();
            };
            (this.arrSolid = []);
            (this.arrEvent = []);
            (this.arrSolidR = []);
            (this.arrEventR = []);
            (this.mapBoundsMC = null);
            (this.cellSetupStamp = null);
            try
            {
                System.gc();
            }
            catch(e:Error)
            {
            };
        }

        public function mapEventTrigger(_arg_1:Object):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            this.pendingMapEvents.push(_arg_1);
            if (this.pendingMapEvents.length > 20)
            {
                this.pendingMapEvents.shift();
            };
            (this.mapEvtWait = 450);
            if (this.pendingMapEvents.length == 1)
            {
                addEventListener(Event.ENTER_FRAME, this.flushMapEvents, false, 0, true);
            };
        }

        private function flushMapEvents(e:Event):void
        {
            var i:int;
            var c:* = undefined;
            var o:Object;
            var j:int;
            var targets:Array = [];
            if (((!(this.map == null)) && ("eventTrigger" in this.map)))
            {
                targets.push(this.map);
            };
            var ext:MovieClip = (this.rootClass.mcExtSWF as MovieClip);
            if (ext != null)
            {
                i = 0;
                while (i < ext.numChildren)
                {
                    c = ext.getChildAt(i);
                    if (((!(c == null)) && ("eventTrigger" in c)))
                    {
                        targets.push(c);
                    };
                    i = (i + 1);
                };
            };
            if (targets.length > 0)
            {
                while (this.pendingMapEvents.length > 0)
                {
                    o = this.pendingMapEvents.shift();
                    j = 0;
                    while (j < targets.length)
                    {
                        trace(((("[Map] flushMapEvents: " + o.cmd) + " -> ") + targets[j].name));
                        try
                        {
                            targets[j].eventTrigger(o);
                        }
                        catch(err:Error)
                        {
                            rootClass.debugMessage(("eventTrigger error: " + err.message));
                        };
                        j = (j + 1);
                    };
                };
            };
            if (((this.pendingMapEvents.length == 0) || (--this.mapEvtWait <= 0)))
            {
                if (this.pendingMapEvents.length > 0)
                {
                    trace((("[Map] ERR flushMapEvents: dropped " + this.pendingMapEvents.length) + " events"));
                };
                (this.pendingMapEvents.length = 0);
                removeEventListener(Event.ENTER_FRAME, this.flushMapEvents);
            };
        }

        private function blankGotoNow():void
        {
            (this.bMapWarm = true);
            this.hideCharsForBlank();
            try
            {
                this.map.gotoAndPlay("Blank");
            }
            catch(err:Error)
            {
                rootClass.debugMessage(("map frame script error: " + err.message));
                if (map.currentLabel != strFrame)
                {
                    try
                    {
                        map.gotoAndStop(strFrame);
                    }
                    catch(err2:Error)
                    {
                        rootClass.debugMessage(("blank fallback goto failed: " + err2.message));
                    };
                };
            };
        }

        private function mapGotoBlank():void
        {
            if (((!(this.cHandle == null)) && (this.cHandle.isPending())))
            {
                trace("[Map] mapGotoBlank: skipped, cutscene pending");
                this.hideCharsForBlank();
                return;
            };
            if (this.intBlankWait < 0)
            {
                addEventListener(Event.ENTER_FRAME, this.doBlankGoto, false, 0, true);
            };
            (this.intBlankWait = ((((this.bMapWarm) && (!(this.map == null))) && (!(this.map.stage == null))) ? 1 : 2));
        }

        private function doBlankGoto(_arg_1:Event):void
        {
            if (this.map == null)
            {
                (this.intBlankWait = -1);
                removeEventListener(Event.ENTER_FRAME, this.doBlankGoto);
                return;
            };
            if (((!(this.cHandle == null)) && (this.cHandle.isPending())))
            {
                (this.intBlankWait = -1);
                removeEventListener(Event.ENTER_FRAME, this.doBlankGoto);
                trace("[Map] doBlankGoto: skipped, cutscene pending");
                this.hideCharsForBlank();
                return;
            };
            if (this.map.stage == null)
            {
                return;
            };
            this.intBlankWait--;
            if (this.intBlankWait > 0)
            {
                return;
            };
            (this.intBlankWait = -1);
            removeEventListener(Event.ENTER_FRAME, this.doBlankGoto);
            this.blankGotoNow();
        }

        public function clearCellSetupStamp():void
        {
            (this.cellSetupStamp = null);
        }

        private function startCellArrivalWatch(_arg_1:String):void
        {
            (this.cellWatchFrame = _arg_1);
            (this.cellWatchTicks = 45);
            (this.cellWatchSettle = 0);
            removeEventListener(Event.ENTER_FRAME, this.cellArrivalWatch);
            addEventListener(Event.ENTER_FRAME, this.cellArrivalWatch, false, 0, true);
        }

        private function cellArrivalWatch(e:Event):void
        {
            var strA:String;
            if ((((((stage == null) || (this.map == null)) || (this.cellWatchFrame == null)) || (!(this.strFrame == this.cellWatchFrame))) || ((!(this.cHandle == null)) && (this.cHandle.isPending()))))
            {
                removeEventListener(Event.ENTER_FRAME, this.cellArrivalWatch);
                (this.cellWatchFrame = null);
                return;
            };
            if (((this.map.currentLabel == this.cellWatchFrame) && (!(this.map.isPlaying))))
            {
                if ((((!(this.cellSetupStamp == this.cellWatchFrame)) && (++this.cellWatchSettle < 4)) && (this.cellWatchTicks-- > 0)))
                {
                    return;
                };
                removeEventListener(Event.ENTER_FRAME, this.cellArrivalWatch);
                strA = this.cellWatchFrame;
                (this.cellWatchFrame = null);
                this.verifyCellSetup(strA);
                return;
            };
            if (--this.cellWatchTicks > 0)
            {
                return;
            };
            removeEventListener(Event.ENTER_FRAME, this.cellArrivalWatch);
            if (((!(this.map.currentLabel == this.cellWatchFrame)) || (this.map.isPlaying)))
            {
                trace((((("[Map] ERR cellArrivalWatch: map at " + this.map.currentLabel) + ((this.map.isPlaying) ? " playing" : "")) + ", forcing ") + this.cellWatchFrame));
                try
                {
                    this.map.gotoAndStop(this.cellWatchFrame);
                }
                catch(err:Error)
                {
                    rootClass.debugMessage(("cell arrival force failed: " + err.message));
                    try
                    {
                        map.gotoAndStop("Enter");
                    }
                    catch(err2:Error)
                    {
                    };
                };
            };
            var strB:String = this.cellWatchFrame;
            (this.cellWatchFrame = null);
            this.verifyCellSetup(strB);
        }

        private function verifyCellSetup(strF:String):void
        {
            if ((((this.map == null) || (strF == null)) || (!(this.strFrame == strF))))
            {
                return;
            };
            if (this.cellSetupStamp != strF)
            {
                trace((("[Map] ERR verifyCellSetup: cellSetup never ran for " + strF) + ", forcing"));
                try
                {
                    this.cellSetup(this.SCALE, this.WALKSPEED, this.CELL_MODE);
                }
                catch(eFS:Error)
                {
                    rootClass.debugMessage(("forced cellSetup failed: " + eFS.message));
                };
            };
            if ((((((((!(this.bitWalk)) && (this.houseFrame == "")) && (!(this.myAvatar == null))) && (!(this.rootClass.sfc == null))) && (!(this.rootClass.sfc.myUserName == null))) && ((this.cHandle == null) || (!(this.cHandle.isPending())))) && (this.uoTreeLeaf(this.rootClass.sfc.myUserName).freeze == null)))
            {
                trace("[Map] ERR verifyCellSetup: bitWalk stuck, re-running playerInit");
                try
                {
                    this.playerInit();
                }
                catch(ePW:Error)
                {
                    rootClass.debugMessage(("forced playerInit failed: " + ePW.message));
                };
            };
        }

        private function schedulePropWireSweep():void
        {
            if (this.propWireTicks < 0)
            {
                addEventListener(Event.ENTER_FRAME, this.propWireTick, false, 0, true);
            };
            (this.propWireTicks = 2);
        }

        private function propWireTick(_arg_1:Event):void
        {
            if (((this.map == null) || (this.map.stage == null)))
            {
                (this.propWireTicks = -1);
                removeEventListener(Event.ENTER_FRAME, this.propWireTick);
                return;
            };
            if (--this.propWireTicks > 0)
            {
                return;
            };
            (this.propWireTicks = -1);
            removeEventListener(Event.ENTER_FRAME, this.propWireTick);
            this.propWireSweep(this.map, 0);
            this.propWireSweep(this.CHARS, 0);
        }

        private function propWireSweep(cont:DisplayObjectContainer, depth:int):void
        {
            var c:DisplayObject;
            var m:MovieClip;
            var i:int;
            while (i < cont.numChildren)
            {
                c = cont.getChildAt(i);
                m = (c as MovieClip);
                if (((((!(m == null)) && ((("iaType" in m) && ("strLinkage" in m)) || (("isHouseItem" in m) && (m.isHouseItem == true)))) && (!(m.stage == null))) && (m.hasEventListener(Event.ADDED_TO_STAGE))))
                {
                    try
                    {
                        m.dispatchEvent(new Event(Event.ADDED_TO_STAGE));
                    }
                    catch(err:Error)
                    {
                        rootClass.debugMessage(("propWireSweep: " + err.message));
                    };
                };
                if (((depth < 1) && (c is DisplayObjectContainer)))
                {
                    this.propWireSweep(DisplayObjectContainer(c), (depth + 1));
                };
                i = (i + 1);
            };
        }

        private function scheduleCellSettle():void
        {
            (this.cellSettleFrame = this.strFrame);
            if (this.cellSettleTicks < 0)
            {
                addEventListener(Event.ENTER_FRAME, this.cellSettleTick, false, 0, true);
            };
            (this.cellSettleTicks = 2);
        }

        private function cellSettleTick(_arg_1:Event):void
        {
            if (((((((this.map == null) || (this.map.stage == null)) || (this.cellSettleFrame == null)) || (!(this.cellSettleFrame == this.strFrame))) || (!(this.cellSetupStamp == this.cellSettleFrame))) || ((!(this.cHandle == null)) && (this.cHandle.isPending()))))
            {
                (this.cellSettleTicks = -1);
                (this.cellSettleFrame = null);
                removeEventListener(Event.ENTER_FRAME, this.cellSettleTick);
                return;
            };
            if (--this.cellSettleTicks > 0)
            {
                return;
            };
            (this.cellSettleTicks = -1);
            (this.cellSettleFrame = null);
            removeEventListener(Event.ENTER_FRAME, this.cellSettleTick);
            this.cellSettleSweep();
        }

        private function hasButtonChild(_arg_1:MovieClip):Boolean
        {
            var _local_2:int;
            while (_local_2 < _arg_1.numChildren)
            {
                if ((_arg_1.getChildAt(_local_2) is SimpleButton))
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        private function cellSettleSweep():void
        {
            var child:DisplayObject;
            var m:MovieClip;
            var j:uint;
            var cm:MovieClip;
            var oref:* = undefined;
            var late:int;
            var i:int;
            while (i < this.map.numChildren)
            {
                child = this.map.getChildAt(i);
                m = (child as MovieClip);
                if (m != null)
                {
                    try
                    {
                        if (m.hasPads)
                        {
                            j = 0;
                            while (j < m.numChildren)
                            {
                                cm = (m.getChildAt(j) as MovieClip);
                                if (cm != null)
                                {
                                    if ((((cm.isEvent) && (!(cm.isProp))) && (this.arrEvent.indexOf(cm) == -1)))
                                    {
                                        this.arrEvent.push(cm);
                                        late++;
                                    };
                                    if (((cm.isSolid) && (this.arrSolid.indexOf(m) == -1)))
                                    {
                                        this.arrSolid.push(m);
                                        late++;
                                    };
                                };
                                j++;
                            };
                        };
                        if (((m.isSolid) && (this.arrSolid.indexOf(m) == -1)))
                        {
                            this.arrSolid.push(m);
                            late++;
                        };
                        if ((((m.isEvent) && (!(m.isProp))) && (this.arrEvent.indexOf(m) == -1)))
                        {
                            this.arrEvent.push(m);
                            late++;
                        };
                        if ((("walk" in m) && (!(m.btnWalkingArea == null))))
                        {
                            (m.btnWalkingArea.useHandCursor = false);
                        };
                        if (((m.isProp) && (!(m.isMonster))))
                        {
                            oref = this.CHARS.addChild(m);
                            (MovieClip(oref).propCell = ((this.strMapName + ":") + this.map.currentLabel));
                            if (MovieClip(oref).isEvent)
                            {
                                if (this.arrEvent.indexOf(MovieClip(oref)) == -1)
                                {
                                    this.arrEvent.push(MovieClip(oref));
                                };
                                (MovieClip(oref).isEvent = false);
                                (MovieClip(oref).wasPropEvent = true);
                            };
                            i--;
                            late++;
                        };
                        if (((((((m.width > 700) && (!("isSolid" in m))) && (!("walk" in m))) && (!("btnSkip" in m))) && (!(m.hasEventListener(MouseEvent.CLICK)))) && (!(this.hasButtonChild(m)))))
                        {
                            (m.mouseEnabled = false);
                            (m.mouseChildren = false);
                        };
                    }
                    catch(eLS:Error)
                    {
                        trace(((("[Map] ERR cellSettleSweep child " + ((child != null) ? child.name : "null")) + ": ") + eLS.message));
                    };
                };
                i = (i + 1);
            };
            if (late > 0)
            {
                trace(((("[Map] cellSettleSweep: wired " + late) + " late children for ") + this.strFrame));
                try
                {
                    this.buildBoundingRects();
                }
                catch(eBR:Error)
                {
                    trace(("[Map] ERR cellSettleSweep buildBoundingRects: " + eBR.message));
                };
                this.schedulePropWireSweep();
            };
            try
            {
                this.placeMissingCellMonsters((this.monLoadsSettled >= this.monLoadsExpected));
            }
            catch(ePM:Error)
            {
            };
        }

        public function moveToCell(_arg_1:String, _arg_2:String, _arg_3:Boolean=false, _arg_4:Boolean=false):void
        {
            var _local_5:*;
            var _local_6:*;
            if (((this.strMapName == "trickortreat") && (!(_arg_1 == "Enter"))))
            {
                if (!this.TrickOrTreatMonsterDead)
                {
                    return;
                };
            };
            if (((this.strMapName == "caroling") && (!(_arg_1 == "Enter"))))
            {
                if (this.CarolingMonsterKillCount < 5)
                {
                    return;
                };
            };
            this.afkPostpone();
            if ((((this.objLock == null) || (this.objLock[_arg_1] == null)) || (this.objLock[_arg_1] <= this.intKillCount)))
            {
                if (this.uoTree[this.rootClass.sfc.myUserName].freeze == null)
                {
                    _local_5 = [];
                    (this.actionReady = false);
                    (this.bitWalk = false);
                    _local_6 = {};
                    (_local_6.strFrame = _arg_1);
                    (_local_6.strPad = _arg_2);
                    if (_arg_2.toLowerCase() != "none")
                    {
                        (_local_6.tx = 0);
                        (_local_6.ty = 0);
                    };
                    this.uoTreeLeafSet(this.rootClass.sfc.myUserName, _local_6);
                    (this.strFrame = _arg_1);
                    (this.strPad = _arg_2);
                    if (((this.strAreaName.indexOf("battleon") < 0) || (this.strAreaName.indexOf("battleontown") > -1)))
                    {
                        this.rootClass.menuClose();
                    };
                    if (!_arg_3)
                    {
                        this.rootClass.sfc.sendXtMessage("zm", "moveToCell", [_arg_1, _arg_2], "str", this.curRoom);
                    };
                    this.exitCell(true);
                    if (((((((_arg_4) && (this.bMapWarm)) && (!(this.map == null))) && (!(this.map.stage == null))) && (this.intBlankWait < 0)) && ((this.cHandle == null) || (!(this.cHandle.isPending())))))
                    {
                        this.blankGotoNow();
                    }
                    else
                    {
                        this.mapGotoBlank();
                    };
                    this.startCellArrivalWatch(_arg_1);
                    if (((this.rootClass.cMenuUI) && (this.rootClass.cMenuUI.isMenuOpen())))
                    {
                        this.rootClass.cMenuUI.reDraw();
                    };
                    if ((((this.strMapName == "house") && (this.isMyHouse())) && (!(this.rootClass.ui.mcPopup.currentLabel == "House"))))
                    {
                        this.rootClass.ui.mcPopup.fOpen("House");
                    };
                };
            };
        }

        public function moveToCellByIDa(_arg_1:int):void
        {
            if (((this.bPvP) && (!(this.isMoveOK(this.myAvatar.dataLeaf)))))
            {
                return;
            };
            this.rootClass.sfc.sendXtMessage("zm", "mtcid", [_arg_1], "str", this.curRoom);
        }

        public function moveToCellByIDb(_arg_1:int):void
        {
            var _local_2:MovieClip;
            var _local_3:int;
            while (_local_3 < this.arrEvent.length)
            {
                (_local_2 = (this.arrEvent[_local_3] as MovieClip));
                if (((("tID" in _local_2) && (_local_2.tID == _arg_1)) || ((_local_2.name.indexOf("ia") == 0) && (int(_local_2.name.substr(2)) == _arg_1))))
                {
                    this.moveToCell(_local_2.tCell, _local_2.tPad, true, true);
                    return;
                };
                _local_3++;
            };
        }

        public function hideAllAvatars():void
        {
            var _local_1:*;
            for (var _local_4:* in this.avatars)
            {
                _local_1 = _local_4;
                _local_4;
                if (((!(this.avatars[_local_1] == null)) && (!(this.avatars[_local_1].pMC == null))))
                {
                    if (!this.avatars[_local_1].isMyAvatar)
                    {
                        if (this.avatars[_local_1] != this.myAvatar)
                        {
                            this.avatars[_local_1].hideMC();
                        };
                    };
                };
            };
        }

        public function hideAvatarsForCellChange():void
        {
            var _local_1:*;
            for (var _local_4:* in this.avatars)
            {
                _local_1 = _local_4;
                _local_4;
                if (((!(this.avatars[_local_1] == null)) && (!(this.avatars[_local_1].pMC == null))))
                {
                    if (!this.avatars[_local_1].isMyAvatar)
                    {
                        if (this.avatars[_local_1] != this.myAvatar)
                        {
                            (this.avatars[_local_1].pMC.visible = false);
                            if (this.avatars[_local_1].petMC != null)
                            {
                                (this.avatars[_local_1].petMC.visible = false);
                            };
                        };
                    };
                };
            };
        }

        public function clearAllAvatars():void
        {
            var _local_1:String;
            for (var _local_4:* in this.avatars)
            {
                _local_1 = _local_4;
                _local_4;
                this.destroyAvatar(Number(_local_1));
            };
            (this.avatars = new Dictionary(true));
        }

        public function destroyAllAvatars():void
        {
            this.clearAllAvatars();
            if (this.myAvatar != null)
            {
                try
                {
                    this.myAvatar.unloadPet();
                }
                catch(eMP:Error)
                {
                };
                if (this.myAvatar.pMC != null)
                {
                    try
                    {
                        this.myAvatar.pMC.fClose();
                    }
                    catch(eMC:Error)
                    {
                    };
                };
                try
                {
                    this.myAvatar.cleanup();
                }
                catch(eML:Error)
                {
                };
                (this.myAvatar = null);
            };
        }

        public function clearOtherAvatars():void
        {
            var _local_2:String;
            var _local_3:int;
            var _local_4:Number;
            var _local_5:*;
            if (this.myAvatar == null)
            {
                return;
            };
            var _local_1:Array = [];
            for (var _local_8:* in this.avatars)
            {
                _local_2 = _local_8;
                _local_8;
                _local_4 = Number(_local_2);
                _local_5 = this.avatars[_local_4];
                if (_local_5 != null)
                {
                    if (_local_5 != this.myAvatar)
                    {
                        if (!_local_5.isMyAvatar)
                        {
                            if (_local_5.uid != this.myAvatar.uid)
                            {
                                _local_1.push(_local_4);
                            };
                        };
                    };
                };
            };
            _local_3 = 0;
            while (_local_3 < _local_1.length)
            {
                this.destroyAvatar(_local_1[_local_3]);
                _local_3++;
            };
        }

        public function clearAvatarsExcept(_arg_1:Object):void
        {
            var _local_3:String;
            var _local_4:int;
            var _local_5:Number;
            var _local_6:*;
            if (this.myAvatar == null)
            {
                return;
            };
            var _local_2:Array = [];
            for (var _local_9:* in this.avatars)
            {
                _local_3 = _local_9;
                _local_9;
                _local_5 = Number(_local_3);
                _local_6 = this.avatars[_local_5];
                if (_local_6 != null)
                {
                    if (_local_6 != this.myAvatar)
                    {
                        if (!_local_6.isMyAvatar)
                        {
                            if (_local_6.uid != this.myAvatar.uid)
                            {
                                if (_arg_1[_local_5] != true)
                                {
                                    _local_2.push(_local_5);
                                };
                            };
                        };
                    };
                };
            };
            trace((("[Map] clearAvatarsExcept: clearing " + _local_2.length) + " avatars"));
            _local_4 = 0;
            while (_local_4 < _local_2.length)
            {
                this.destroyAvatar(_local_2[_local_4]);
                _local_4++;
            };
        }

        public function clearMonstersAndProps(bKeepCellProps:Boolean=false):void
        {
            var child:DisplayObject;
            var pad:* = undefined;
            if (((this.CHARS == null) || (this.TRASH == null)))
            {
                return;
            };
            var i:int;
            i = (this.CHARS.numChildren - 1);
            while (i >= 0)
            {
                if (i < this.CHARS.numChildren)
                {
                    (child = this.CHARS.getChildAt(i));
                    try
                    {
                        if (((child.hasOwnProperty("isProp")) && (MovieClip(child).isProp)))
                        {
                            if ((((((bKeepCellProps) && (!(this.map == null))) && ("propCell" in child)) && (MovieClip(child).propCell == ((this.strMapName + ":") + this.map.currentLabel))) && (!(this.mapHasPropTwin(child)))))
                            {
                                (child.visible = true);
                                if ((("wasPropEvent" in child) && (this.arrEvent.indexOf(MovieClip(child)) == -1)))
                                {
                                    this.arrEvent.push(MovieClip(child));
                                };
                                if (((("isSolid" in child) && (MovieClip(child).isSolid)) && (this.arrSolid.indexOf(MovieClip(child)) == -1)))
                                {
                                    this.arrSolid.push(MovieClip(child));
                                };
                            }
                            else
                            {
                                this.CHARS.removeChild(child);
                            };
                        }
                        else
                        {
                            if (((child.hasOwnProperty("isHouseItem")) && (MovieClip(child).isHouseItem)))
                            {
                                child.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHouseItemClick);
                                child.removeEventListener(Event.ENTER_FRAME, this.onHouseItemEnterFrame);
                                this.CHARS.removeChild(child);
                            }
                            else
                            {
                                if (((child.hasOwnProperty("isMonster")) && (MovieClip(child).isMonster)))
                                {
                                    MovieClip(child).fClose();
                                    if (child.parent == this.CHARS)
                                    {
                                        this.CHARS.removeChild(child);
                                    };
                                }
                                else
                                {
                                    if (((child.hasOwnProperty("isSpell")) && (MovieClip(child).isSpell)))
                                    {
                                        MovieClip(child).killSpell();
                                        if (child.parent == this.CHARS)
                                        {
                                            this.CHARS.removeChild(child);
                                        };
                                    };
                                };
                            };
                        };
                    }
                    catch(eCh:Error)
                    {
                        trace(("[Map] ERR clearMonstersAndProps: " + eCh.message));
                        try
                        {
                            if (child.parent == CHARS)
                            {
                                CHARS.removeChild(child);
                            };
                        }
                        catch(eRm:Error)
                        {
                        };
                    };
                };
                i = (i - 1);
            };
            i = (this.TRASH.numChildren - 1);
            while (i >= 0)
            {
                if (i < this.TRASH.numChildren)
                {
                    (child = this.TRASH.getChildAt(i));
                    if (((child.hasOwnProperty("isMonster")) && (MovieClip(child).isMonster)))
                    {
                        try
                        {
                            MovieClip(child).fClose();
                        }
                        catch(eTr:Error)
                        {
                        };
                        try
                        {
                            if (child.parent == this.TRASH)
                            {
                                this.TRASH.removeChild(child);
                            };
                        }
                        catch(eTr2:Error)
                        {
                        };
                    };
                };
                i = (i - 1);
            };
            i = 0;
            while (i < this.monsters.length)
            {
                if (this.monsters[i] != null)
                {
                    (this.monsters[i].pMC = null);
                };
                i = (i + 1);
            };
            try
            {
                while (this.rootClass.ui.mcPadNames.numChildren)
                {
                    pad = this.rootClass.ui.mcPadNames.getChildAt(0);
                    MovieClip(pad).stop();
                    this.rootClass.ui.mcPadNames.removeChild(pad);
                };
            }
            catch(ePd:Error)
            {
            };
        }

        private function mapHasPropTwin(_arg_1:DisplayObject):Boolean
        {
            var _local_3:DisplayObject;
            var _local_2:int;
            while (_local_2 < this.map.numChildren)
            {
                _local_3 = this.map.getChildAt(_local_2);
                if (_local_3.name == _arg_1.name)
                {
                    return (true);
                };
                if (((Math.abs((_local_3.x - _arg_1.x)) < 2) && (Math.abs((_local_3.y - _arg_1.y)) < 2)))
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        public function setMapEvents(_arg_1:Object):void
        {
            (this.mapEvents = _arg_1);
        }

        public function initMapEvents():void
        {
            if ((("eventUpdate" in this.map) && (!(this.mapEvents == null))))
            {
                try
                {
                    this.map.eventUpdate({
                        "cmd":"event",
                        "args":this.mapEvents
                    });
                }
                catch(e:Error)
                {
                    rootClass.debugMessage(("initMapEvents: " + e.message));
                };
            };
            (this.mapEvents = null);
        }

        public function setCellMap(_arg_1:Object):void
        {
            (this.cellMap = _arg_1);
        }

        public function updateCellMap(o:Object):void
        {
            var s:String;
            var mc:MovieClip;
            var p:String;
            var cell:Object = {};
            for (var _local_5:* in this.cellMap)
            {
                s = _local_5;
                _local_5;
                (cell = this.cellMap[s]);
                if (((!(cell.ias == null)) && (!(cell.ias[o.ID] == null))))
                {
                    for (var _local_7:* in o)
                    {
                        p = _local_7;
                        _local_7;
                        (cell.ias[o.ID][p] = o[p]);
                    };
                };
            };
            try
            {
                (mc = MovieClip(this.CHARS.getChildByName(("ia" + o.ID))));
                mc.update();
                return;
            }
            catch(e:Error)
            {
            };
            try
            {
                (mc = MovieClip(this.map.getChildByName(("ia" + o.ID))));
                mc.update();
            }
            catch(e:Error)
            {
                trace(((("[Map] ERR updateCellMap: ia" + o.ID) + " not found: ") + e.message));
            };
        }

        public function onWalkClick():void
        {
            this.walkToPoint(mouseX, mouseY);
        }

        public function auraMoveBlocked():Boolean
        {
            var sCat:String;
            var aura:Object;
            var cLeaf:Object = this.myAvatar.dataLeaf;
            for each (var _local_4:* in cLeaf.auras)
            {
                aura = _local_4;
                _local_4;
                try
                {
                    (sCat = this.auraCatOf(aura));
                    if ((((((sCat == "stun") || (sCat == "stone")) || (sCat == "paralyze")) || (sCat == "disable")) || (sCat == "disabled")))
                    {
                        return (true);
                    };
                }
                catch(e:Error)
                {
                    trace(("[Map] ERR onWalkClick: " + e.message));
                };
            };
            return (false);
        }

        public function walkToPoint(_arg_1:Number, _arg_2:Number, _arg_3:Boolean=false):Boolean
        {
            var _local_4:Point;
            var _local_5:*;
            var _local_6:Boolean;
            var _local_7:*;
            var _local_8:Array;
            if (this.auraMoveBlocked())
            {
                return (false);
            };
            _local_4 = new Point(_arg_1, _arg_2);
            if (this.bitWalk)
            {
                this.afkPostpone();
                if (((((_arg_1 >= 0) && (_arg_1 <= 960)) && (_arg_2 >= 0)) && (_arg_2 <= 500)))
                {
                    (_local_4 = this.CHARS.globalToLocal(_local_4));
                    (_local_4.x = Math.round(_local_4.x));
                    (_local_4.y = Math.round(_local_4.y));
                    (this.speed = this.WALKSPEED);
                    _local_5 = new Date().getTime();
                    _local_6 = ((this.rootClass.pDash) && (!(this.justRan)));
                    if (_local_6)
                    {
                        (this.speed = (this.speed * 3));
                    };
                    _local_7 = this.myAvatar.pMC.simulateTo(_local_4.x, _local_4.y, this.speed);
                    if (_local_7 != null)
                    {
                        if (!this.bPvP)
                        {
                            if (((!(_arg_3)) && (this.clickPts >= 5)))
                            {
                                _local_8 = ["Feign", "Dazed"];
                                this.myAvatar.pMC.gotoAndPlay(_local_8[Math.floor((Math.random() * 2))]);
                                return (false);
                            };
                            this.myAvatar.pMC.walkTo(_local_7.x, _local_7.y, this.speed);
                        };
                        if (this.bPvP)
                        {
                            if ((_local_5 - this.mva[0]) <= (300 * this.mva.length))
                            {
                                if (((!(_arg_3)) && (!(this.myAvatar.pMC.tp == null))))
                                {
                                    this.myAvatar.pMC.walkTo(this.myAvatar.pMC.tp.x, this.myAvatar.pMC.tp.y, this.WALKSPEED);
                                };
                                return (false);
                            };
                            this.mva.push(_local_5);
                            if (this.mva.length > 5)
                            {
                                this.mva.shift();
                            };
                            if (_local_6)
                            {
                                (this.justRan = true);
                                (this.rootClass.pDash = false);
                            };
                            this.myAvatar.pMC.walkTo(_local_7.x, _local_7.y, this.speed);
                            this.pushMove(this.myAvatar.pMC, _local_7.x, _local_7.y, this.speed);
                        }
                        else
                        {
                            if (this.clickOnEventTest(_local_7.x, _local_7.y))
                            {
                                if (_local_6)
                                {
                                    (this.justRan = true);
                                    (this.rootClass.pDash = false);
                                };
                                this.pushMove(this.myAvatar.pMC, _local_7.x, _local_7.y, this.speed);
                            }
                            else
                            {
                                if (!_arg_3)
                                {
                                    this.clickPts++;
                                };
                                if (_local_6)
                                {
                                    (this.justRan = true);
                                    (this.rootClass.pDash = false);
                                };
                                this.moveRequest({
                                    "mc":this.myAvatar.pMC,
                                    "tx":_local_7.x,
                                    "ty":_local_7.y,
                                    "sp":this.speed
                                });
                            };
                        };
                        return (true);
                    };
                };
            };
            return (false);
        }

        public function clickOnEventTest(_arg_1:int, _arg_2:int):Boolean
        {
            var _local_3:Rectangle;
            var _local_4:Rectangle;
            var _local_5:int;
            _local_3 = this.myAvatar.pMC.shadow.getBounds(this);
            _local_4 = new Rectangle();
            (_local_3.x = (_arg_1 - (_local_3.width / 2)));
            (_local_3.y = (_arg_2 - (_local_3.height / 2)));
            _local_5 = 0;
            while (_local_5 < this.arrEvent.length)
            {
                if (!(((this.arrEvent[_local_5] == null) || (this.arrEvent[_local_5].shadow == null)) || (this.arrEvent[_local_5].stage == null)))
                {
                    (_local_4 = this.arrEvent[_local_5].shadow.getBounds(this));
                    if (_local_3.intersects(_local_4))
                    {
                        return (true);
                    };
                };
                _local_5++;
            };
            return (false);
        }

        public function moveRequest(_arg_1:Object):void
        {
            if (!this.mvTimer.running)
            {
                this.pushMove(_arg_1.mc, _arg_1.tx, _arg_1.ty, _arg_1.sp);
                this.mvTimer.reset();
                this.mvTimer.start();
            }
            else
            {
                (this.mvTimerObj = _arg_1);
            };
        }

        public function mvTimerHandler(_arg_1:TimerEvent):void
        {
            var _local_2:Object = {};
            if (this.mvTimerObj != null)
            {
                this.pushMove(this.mvTimerObj.mc, this.mvTimerObj.tx, this.mvTimerObj.ty, this.mvTimerObj.sp);
                (this.mvTimerObj = null);
            };
        }

        public function mvTimerKill():void
        {
            this.mvTimer.reset();
            (this.mvTimerObj = null);
        }

        public function steerSend(_arg_1:int, _arg_2:int):Boolean
        {
            var _local_3:Number;
            if ((((!(this.bitWalk)) || (this.myAvatar == null)) || (this.myAvatar.pMC == null)))
            {
                return (false);
            };
            this.afkPostpone();
            if (this.bPvP)
            {
                _local_3 = new Date().getTime();
                if ((_local_3 - this.mva[0]) <= (300 * this.mva.length))
                {
                    return (false);
                };
                this.mva.push(_local_3);
                if (this.mva.length > 5)
                {
                    this.mva.shift();
                };
                this.pushMove(this.myAvatar.pMC, _arg_1, _arg_2, this.WALKSPEED);
            }
            else
            {
                this.moveRequest({
                    "mc":this.myAvatar.pMC,
                    "tx":_arg_1,
                    "ty":_arg_2,
                    "sp":this.WALKSPEED
                });
            };
            return (true);
        }

        public function pushMove(_arg_1:MovieClip, _arg_2:int, _arg_3:int, _arg_4:int):*
        {
            var _local_5:*;
            var _local_6:*;
            (this.clickPts = 0);
            _local_5 = {};
            (_local_5.tx = int(_arg_2));
            (_local_5.ty = int(_arg_3));
            (_local_5.sp = int(_arg_4));
            this.uoTreeLeafSet(this.rootClass.sfc.myUserName, _local_5);
            if (this.justRan)
            {
                if (this.myAvatar.dataLeaf.intSP < this.uoTree[this.myAvatar.pnm].sta.$dsh)
                {
                    (this.speed = this.WALKSPEED);
                    (this.justRan = false);
                };
            }
            else
            {
                (this.speed = this.WALKSPEED);
            };
            if (this.bitWalk)
            {
                this.rootClass.sfc.sendXtMessage("zm", "mv", [_arg_2, _arg_3, this.speed], "str", this.curRoom);
            };
            if (this.justRan)
            {
                _local_6 = Math.max(0, (this.myAvatar.dataLeaf.intSP - this.uoTree[this.myAvatar.pnm].sta.$dsh));
                (this.myAvatar.dataLeaf.intSP = _local_6);
                (this.myAvatar.objData["intSP"] = _local_6);
                this.updatePortrait(this.myAvatar);
                this.updateActBar();
                (this.justRan = false);
            };
        }

        public function monstersToPads():*
        {
            var _local_1:*;
            var _local_2:*;
            for (var _local_5:* in this.monsters)
            {
                _local_1 = _local_5;
                _local_5;
                _local_2 = this.monsters[_local_1];
                if ((((!(_local_2.objData == null)) && (_local_2.objData.strFrame == this.strFrame)) && (!(_local_2.pMC == null))))
                {
                    _local_2.pMC.walkTo(_local_2.pMC.ox, _local_2.pMC.oy, (this.WALKSPEED * 1.4));
                };
            };
        }

        public function updatePadNames():*
        {
            var _local_1:int;
            var _local_2:*;
            _local_1 = 0;
            while (_local_1 < this.rootClass.ui.mcPadNames.numChildren)
            {
                _local_2 = MovieClip(this.rootClass.ui.mcPadNames.getChildAt(_local_1));
                if ((((this.objLock == null) || (this.objLock[_local_2.tCell] == null)) || (this.objLock[_local_2.tCell] <= this.intKillCount)))
                {
                    (_local_2.cnt.lock.visible = false);
                }
                else
                {
                    (_local_2.cnt.lock.visible = true);
                };
                _local_1++;
            };
        }

        public function cellSetup(intScale:Number, intSpeed:Number, strMode:String):void
        {
            var monName:Boolean;
            var i:int;
            var bReapply:Boolean;
            var child:DisplayObject;
            var j:uint;
            var c:DisplayObject;
            var monArr:* = undefined;
            var Mons:Array;
            var Mon:Avatar;
            var oref:* = undefined;
            var k:int;
            var mc:MovieClip;
            if (this.intBlankWait >= 0)
            {
                trace((((("[Map] cellSetup: ignored, blank goto pending for " + this.strFrame) + " (map at ") + ((this.map != null) ? this.map.currentLabel : "null")) + ")"));
                return;
            };
            if (this.cellSetupStamp == this.strFrame)
            {
                bReapply = ((!(this.SCALE == intScale)) || (!(this.CELL_MODE == strMode)));
                (this.CELL_MODE = strMode);
                (this.SCALE = intScale);
                (this.WALKSPEED = intSpeed);
                trace(((("[Map] cellSetup: already ran for " + this.strFrame) + ", skipping") + ((bReapply) ? " (reapplying scale/mode)" : "")));
                if (bReapply)
                {
                    this.rescaleCellEntities();
                };
                return;
            };
            trace(("[Map] cellSetup: " + this.strFrame));
            (this.cellSetupStamp = this.strFrame);
            (this.CELL_MODE = strMode);
            (this.SCALE = intScale);
            (this.WALKSPEED = intSpeed);
            (this.arrSolid = []);
            (this.arrEvent = []);
            try
            {
                this.clearMonstersAndProps(true);
            }
            catch(eCS:Error)
            {
                trace(("[Map] ERR cellSetup clearMonstersAndProps: " + eCS.message));
            };
            monName = (Number(this.objExtra["bMonName"]) == 1);
            i = 0;
            while (i < this.map.numChildren)
            {
                child = this.map.getChildAt(i);
                try
                {
                    if ((child is MovieClip))
                    {
                        if (MovieClip(child).hasPads)
                        {
                            j = 0;
                            while (j < MovieClip(child).numChildren)
                            {
                                c = MovieClip(child).getChildAt(j);
                                if ((((c is MovieClip) && (MovieClip(c).isEvent)) && (!(MovieClip(c).isProp))))
                                {
                                    this.arrEvent.push(MovieClip(c));
                                };
                                if (((c is MovieClip) && (MovieClip(c).isSolid)))
                                {
                                    this.arrSolid.push(MovieClip(child));
                                };
                                j++;
                            };
                        };
                    };
                    if (((child is MovieClip) && (MovieClip(child).isSolid)))
                    {
                        this.arrSolid.push(MovieClip(child));
                    };
                    if ((((child is MovieClip) && ("walk" in child)) && (!(MovieClip(child).btnWalkingArea == null))))
                    {
                        (MovieClip(child).btnWalkingArea.useHandCursor = false);
                    };
                    if ((((child is MovieClip) && (MovieClip(child).isEvent)) && (!(MovieClip(child).isProp))))
                    {
                        this.arrEvent.push(MovieClip(child));
                    };
                    if (((!(this.strMapName == "trickortreat")) && (!(this.strMapName == "caroling"))))
                    {
                        if (((child is MovieClip) && (MovieClip(child).isMonster)))
                        {
                            monArr = [];
                            Mons = this.getMonsters(MovieClip(child).MonMapID);
                            for each (var _local_7:* in Mons)
                            {
                                Mon = _local_7;
                                _local_7;
                                if (Mon == null)
                                {
                                    trace(("[Map] ERR cellSetup: no monster definition for pad " + MovieClip(child).MonMapID));
                                }
                                else
                                {
                                    try
                                    {
                                        (Mon.pMC = this.createMonsterMC(MovieClip(child), Mon.objData.MonID, monName, (this.monLoadsSettled >= this.monLoadsExpected)));
                                        if (Mon.pMC == null) continue;
                                        Mon.pMC.scale(this.SCALE);
                                        (Mon.pMC.pAV = Mon);
                                        Mon.pMC.setData();
                                        if (Mon.dataLeaf == null)
                                        {
                                            this.TRASH.addChild(Mon.pMC);
                                        }
                                        else
                                        {
                                            if (this.rootClass.litePreference.data.bMonsType)
                                            {
                                                (Mon.pMC.pname.typ.text = (("< " + Mon.pMC.pAV.objData.sRace) + " >"));
                                                (Mon.pMC.pname.typ.visible = (!(Mon.pMC.pAV.objData.sRace == "None")));
                                            }
                                            else
                                            {
                                                (Mon.pMC.pname.typ.visible = false);
                                            };
                                        };
                                    }
                                    catch(eMn:Error)
                                    {
                                        trace(("[Map] ERR cellSetup monster: " + eMn.message));
                                    };
                                };
                            };
                        };
                    };
                    if (((child is MovieClip) && (MovieClip(child).isProp)))
                    {
                        oref = this.CHARS.addChild(child);
                        (MovieClip(oref).propCell = ((this.strMapName + ":") + this.map.currentLabel));
                        if (MovieClip(oref).isEvent)
                        {
                            this.arrEvent.push(MovieClip(oref));
                            (MovieClip(oref).isEvent = false);
                            (MovieClip(oref).wasPropEvent = true);
                        };
                        i--;
                    };
                    if ((((((((child is MovieClip) && (child.width > 700)) && (!("isSolid" in child))) && (!("walk" in child))) && (!("btnSkip" in child))) && (!(child.hasEventListener(MouseEvent.CLICK)))) && (!(this.hasButtonChild(MovieClip(child))))))
                    {
                        (MovieClip(child).mouseEnabled = false);
                        (MovieClip(child).mouseChildren = false);
                    };
                    if ((((((child is MovieClip) && (child.width >= 960)) && (!("isSolid" in child))) && (!("walk" in child))) && (!("btnSkip" in child))))
                    {
                    };
                }
                catch(eCh:Error)
                {
                    trace(((("[Map] ERR cellSetup child " + ((child != null) ? child.name : "null")) + ": ") + eCh.message));
                };
                i = (i + 1);
            };
            if (((this.strFrame == "Enter") && (this.strMapName == "trickortreat")))
            {
                try
                {
                    if (((this.TrickOrTreatMonsterDead) && (!(this.CHARS.getChildByName("mcPlayerNPCTrickOrTreat")))))
                    {
                        this.loadPlayerNPC();
                    }
                    else
                    {
                        (this.TrickOrTreatPad = "Spawn");
                        k = 0;
                        while (k < this.map.numChildren)
                        {
                            mc = (this.map.getChildAt(k) as MovieClip);
                            if (((!(mc == null)) && (!(mc.toString().indexOf("Pad") == -1))))
                            {
                                if (mc.name != "Spawn")
                                {
                                    (this.TrickOrTreatPad = mc.name);
                                    break;
                                };
                            };
                            k = (k + 1);
                        };
                        (monArr = []);
                        (Mons = this.getMonsters(1));
                        for each (_local_7 in Mons)
                        {
                            Mon = _local_7;
                            _local_7;
                            (Mon.pMC = this.createMonsterMC(this.map[this.TrickOrTreatPad], Mon.objData.MonID, monName, true));
                            if (Mon.pMC != null)
                            {
                                Mon.pMC.scale(this.SCALE);
                                (Mon.pMC.pAV = Mon);
                                Mon.pMC.setData();
                                if (Mon.dataLeaf == null)
                                {
                                    this.TRASH.addChild(Mon.pMC);
                                }
                                else
                                {
                                    if (this.rootClass.litePreference.data.bMonsType)
                                    {
                                        (Mon.pMC.pname.typ.text = (("< " + Mon.pMC.pAV.objData.sRace) + " >"));
                                        (Mon.pMC.pname.typ.visible = (!(Mon.pMC.pAV.objData.sRace == "None")));
                                    }
                                    else
                                    {
                                        (Mon.pMC.pname.typ.visible = false);
                                    };
                                };
                            };
                        };
                        (this.player_npc_pos = new Point(this.map[this.TrickOrTreatPad].x, this.map[this.TrickOrTreatPad].y));
                    };
                }
                catch(eTot:Error)
                {
                    trace(("[Map] ERR cellSetup trickortreat: " + eTot.message));
                };
            };
            if (((this.strFrame == "Enter") && (this.strMapName == "caroling")))
            {
                try
                {
                    if (((this.CarolingMonsterKillCount >= 5) && (!(this.CHARS.getChildByName("mcPlayerNPCCaroling")))))
                    {
                        this.loadPlayerNPC();
                    }
                    else
                    {
                        (this.CarolingPad = "Spawn");
                        k = 0;
                        while (k < this.map.numChildren)
                        {
                            (mc = (this.map.getChildAt(k) as MovieClip));
                            if (((!(mc == null)) && (!(mc.toString().indexOf("Pad") == -1))))
                            {
                                if (mc.name != "Spawn")
                                {
                                    (this.CarolingPad = mc.name);
                                    break;
                                };
                            };
                            k = (k + 1);
                        };
                        (monArr = []);
                        (Mons = this.getMonsters(1));
                        for each (_local_7 in Mons)
                        {
                            Mon = _local_7;
                            _local_7;
                            (Mon.pMC = this.createMonsterMC(this.map[this.CarolingPad], Mon.objData.MonID, monName, true));
                            if (Mon.pMC != null)
                            {
                                Mon.pMC.scale(this.SCALE);
                                (Mon.pMC.pAV = Mon);
                                Mon.pMC.setData();
                                if (Mon.dataLeaf == null)
                                {
                                    this.TRASH.addChild(Mon.pMC);
                                }
                                else
                                {
                                    if (this.rootClass.litePreference.data.bMonsType)
                                    {
                                        (Mon.pMC.pname.typ.text = (("< " + Mon.pMC.pAV.objData.sRace) + " >"));
                                        (Mon.pMC.pname.typ.visible = (!(Mon.pMC.pAV.objData.sRace == "None")));
                                    }
                                    else
                                    {
                                        (Mon.pMC.pname.typ.visible = false);
                                    };
                                };
                                break;
                            };
                        };
                        (this.player_npc_pos = new Point(this.map[this.CarolingPad].x, this.map[this.CarolingPad].y));
                    };
                }
                catch(eCar:Error)
                {
                    trace(("[Map] ERR cellSetup caroling: " + eCar.message));
                };
            };
            try
            {
                this.buildBoundingRects();
            }
            catch(eBR:Error)
            {
                trace(("[Map] ERR cellSetup buildBoundingRects: " + eBR.message));
            };
            try
            {
                if (this.map.bounds != null)
                {
                    (this.mapBoundsMC = (this.map.getChildByName("bounds") as MovieClip));
                };
            }
            catch(eBd:Error)
            {
            };
            try
            {
                if (!this.rootClass.litePreference.data.bSmoothBG)
                {
                    this.rebuildMapBMP(this.map);
                }
                else
                {
                    this.clearMapBmps();
                };
            }
            catch(eBMP:Error)
            {
                trace(("[Map] ERR cellSetup rebuildMapBMP: " + eBMP.message));
            };
            try
            {
                this.playerInit();
            }
            catch(ePI:Error)
            {
                trace(("[Map] ERR cellSetup playerInit: " + ePI.message));
            };
            try
            {
                this.updateMonsters();
            }
            catch(eUMs:Error)
            {
                trace(("[Map] ERR cellSetup updateMonsters: " + eUMs.message));
            };
            try
            {
                this.updatePadNames();
            }
            catch(ePN:Error)
            {
                trace(("[Map] ERR cellSetup updatePadNames: " + ePN.message));
            };
            try
            {
                if (this.objHouseData != null)
                {
                    this.updateHouseItems();
                };
            }
            catch(eHI:Error)
            {
                trace(("[Map] ERR cellSetup updateHouseItems: " + eHI.message));
            };
            this.schedulePropWireSweep();
            this.scheduleCellSettle();
        }

        public function rescaleCellEntities():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:Avatar;
            var _local_4:Avatar;
            for (var _local_7:* in this.avatars)
            {
                _local_1 = _local_7;
                _local_7;
                _local_3 = this.avatars[_local_1];
                if (!((_local_3 == null) || (_local_3.pMC == null)))
                {
                    if (!((!(_local_3.isMyAvatar)) && ((_local_3.dataLeaf == null) || (!(String(_local_3.dataLeaf.strFrame) == this.strFrame)))))
                    {
                        try
                        {
                            _local_3.pMC.scale(this.SCALE);
                            if (((!(_local_3.petMC == null)) && (!(_local_3.petMC.stage == null))))
                            {
                                _local_3.petMC.scale(this.SCALE);
                            };
                            if (((_local_3.isMyAvatar) || (this.CELL_MODE == "normal")))
                            {
                                _local_3.showMC();
                            }
                            else
                            {
                                _local_3.hideMC();
                            };
                        }
                        catch(eRA:Error)
                        {
                        };
                    };
                };
            };
            for (_local_7 in this.monsters)
            {
                _local_2 = _local_7;
                _local_7;
                _local_4 = this.monsters[_local_2];
                if (!(((_local_4 == null) || (_local_4.pMC == null)) || (_local_4.objData == null)))
                {
                    if (_local_4.objData.strFrame == this.strFrame)
                    {
                        try
                        {
                            _local_4.pMC.scale(this.SCALE);
                        }
                        catch(eRM:Error)
                        {
                        };
                    };
                };
            };
        }

        public function loadPlayerNPC():void
        {
            if (this.strMapName == "caroling")
            {
                if (this.loaderD.hasDefinition("PlayerNPCCaroling"))
                {
                    this.onPlayerNPCComplete();
                    return;
                };
            }
            else
            {
                if (this.loaderD.hasDefinition("PlayerNPCTrickOrTreat"))
                {
                    this.onPlayerNPCComplete();
                    return;
                };
            };
            if (this.ldr_pNPC != null)
            {
                try
                {
                    this.ldr_pNPC.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onPlayerNPCComplete);
                    this.ldr_pNPC.close();
                    this.ldr_pNPC.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
            };
            (this.ldr_pNPC = new AirLoader());
            this.ldr_pNPC.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onPlayerNPCComplete, false, 0, true);
            if (this.strMapName == "caroling")
            {
                this.ldr_pNPC.load(new URLRequest(this.rootClass.vswf((this.rootClass.getFilePath() + "items/house/PlayerNPC_Caroling.swf"))), this.loaderC);
            }
            else
            {
                this.ldr_pNPC.load(new URLRequest(this.rootClass.vswf((this.rootClass.getFilePath() + "items/house/PlayerNPC_TrickOrTreat.swf"))), this.loaderC);
            };
        }

        private function onPlayerNPCComplete(_arg_1:Event=null):void
        {
            var _local_2:Class;
            var _local_3:String;
            var _local_4:*;
            var _local_5:MovieClip;
            _local_3 = ((this.strMapName == "caroling") ? "PlayerNPCCaroling" : "PlayerNPCTrickOrTreat");
            if (!this.loaderD.hasDefinition(_local_3))
            {
                trace((("[Load] ERR missing linkage " + _local_3) + " onPlayerNPCComplete"));
                return;
            };
            (_local_2 = (this.loaderD.getDefinition(_local_3) as Class));
            _local_4 = new (_local_2)();
            (_local_4.x = this.player_npc_pos.x);
            (_local_4.y = this.player_npc_pos.y);
            if (_local_4.x > this.myAvatar.pMC.x)
            {
                (_local_4.scaleX = (_local_4.scaleX * -1));
            };
            _local_5 = (this.CHARS.addChild(_local_4) as MovieClip);
            (_local_5.name = ("mc" + getQualifiedClassName(_local_5)));
            (_local_5.isProp = true);
            if (((!(_arg_1 == null)) && (!(this.ldr_pNPC == null))))
            {
                try
                {
                    this.ldr_pNPC.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onPlayerNPCComplete);
                    this.ldr_pNPC.close();
                    this.ldr_pNPC.unloadAndStop(true);
                }
                catch(err:Error)
                {
                };
                (this.ldr_pNPC = null);
            };
        }

        private function buildBoundingRects():void
        {
            var _local_1:int;
            var _local_2:Rectangle;
            var _local_3:MovieClip;
            _local_1 = 0;
            (this.arrEventR = []);
            (this.arrSolidR = []);
            _local_1 = 0;
            while (_local_1 < this.arrEvent.length)
            {
                (_local_3 = this.arrEvent[_local_1]);
                (_local_2 = _local_3.getBounds(this.rootClass.stage));
                this.arrEventR.push(_local_2);
                _local_1++;
            };
            _local_1 = 0;
            while (_local_1 < this.arrSolid.length)
            {
                (_local_3 = this.arrSolid[_local_1]);
                (_local_2 = _local_3.getBounds(this.rootClass.stage));
                this.arrSolidR.push(_local_2);
                _local_1++;
            };
        }

        public function killWalkObjects():void
        {
            var _local_1:int;
            var _local_2:DisplayObject;
            if (this.map == null)
            {
                return;
            };
            _local_1 = 0;
            while (_local_1 < this.map.numChildren)
            {
                _local_2 = this.map.getChildAt(_local_1);
                if ((((_local_2 is MovieClip) && (MovieClip(_local_2).isEvent)) && (MovieClip(_local_2).onEnter is Function)))
                {
                    MovieClip(_local_2).removeEventListener("enter", MovieClip(_local_2).onEnter);
                };
                _local_1++;
            };
        }

        public function exitQuest():void
        {
            if (this.returnInfo != null)
            {
                this.rootClass.sfc.sendXtMessage("zm", "cmd", ["tfer", this.rootClass.sfc.myUserName, this.returnInfo.strMap, this.returnInfo.strCell, this.returnInfo.strPad], "str", this.curRoom);
            };
        }

        public function gotoTown(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            var _local_4:*;
            _local_4 = this.uoTree[this.rootClass.sfc.myUserName];
            if (_local_4.intState == 0)
            {
                this.rootClass.chatF.pushMsg("warning", "You are dead!", "SERVER", "", 0);
            }
            else
            {
                if (((!(this.rootClass.world.myAvatar.invLoaded)) || (!(this.rootClass.world.myAvatar.pMC.artLoaded()))))
                {
                    this.rootClass.MsgBox.notify("Character still being loaded.");
                }
                else
                {
                    if (this.coolDown("tfer"))
                    {
                        this.rootClass.MsgBox.notify(("Joining " + _arg_1));
                        this.setReturnInfo(_arg_1, _arg_2, _arg_3);
                        this.rootClass.sfc.sendXtMessage("zm", "cmd", ["tfer", this.rootClass.sfc.myUserName, _arg_1, _arg_2, _arg_3], "str", this.curRoom);
                        if (((this.strAreaName.indexOf("battleon") < 0) || (this.strAreaName.indexOf("battleontown") > -1)))
                        {
                            this.rootClass.menuClose();
                        };
                    }
                    else
                    {
                        this.rootClass.MsgBox.notify("You must wait 5 seconds before joining another map.");
                    };
                };
            };
        }

        public function gotoQuest(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            this.gotoTown(_arg_1, _arg_2, _arg_3);
        }

        public function openApop(_arg_1:*):*
        {
            var _local_2:MovieClip;
            if (((!(_arg_1 == null)) && ((_arg_1.npcLinkage == null) || (_arg_1.cnt == null))))
            {
                this.refillApop(_arg_1);
            };
            if (((this.isMovieFront("Apop")) || ((!("frame" in _arg_1)) || (("frame" in _arg_1) && ("cnt" in _arg_1)))))
            {
                this.rootClass.menuClose();
                _local_2 = this.attachMovieFront("Apop");
                _local_2.update(_arg_1);
            };
        }

        private function refillApop(_arg_1:Object):void
        {
            var _local_2:DisplayObject;
            var _local_3:Object;
            _local_2 = this.apopOwner(this.map, _arg_1, 3);
            if (_local_2 == null)
            {
                return;
            };
            _local_3 = _local_2;
            try
            {
                if (_arg_1.npcLinkage == null)
                {
                    (_arg_1.npcLinkage = _local_3.npcLinkage);
                };
                if (_arg_1.cnt == null)
                {
                    (_arg_1.cnt = ((("cntLinkage" in _local_3) && (!(_local_3.cntLinkage == null))) ? _local_3.cntLinkage : _local_3.apopLinkage));
                };
                if (((("npcEntry" in _arg_1) && (_arg_1.npcEntry == null)) && ("npcEntry" in _local_3)))
                {
                    (_arg_1.npcEntry = _local_3.npcEntry);
                };
                if ((("scene" in _arg_1) && (_arg_1.scene == null)))
                {
                    (_arg_1.scene = ((("scene" in _local_3) && (!(_local_3.scene == null))) ? _local_3.scene : _local_3.strFrame));
                };
            }
            catch(e:Error)
            {
            };
            trace(("openApop: names were null, re-read from " + _local_2.name));
        }

        private function apopOwner(_arg_1:DisplayObjectContainer, _arg_2:Object, _arg_3:int):DisplayObject
        {
            var _local_4:DisplayObject;
            var _local_5:int;
            if (_arg_1 == null)
            {
                return (null);
            };
            _local_5 = 0;
            while (_local_5 < _arg_1.numChildren)
            {
                (_local_4 = _arg_1.getChildAt(_local_5));
                if ((((!(_local_4 == null)) && ("apopObj" in _local_4)) && (Object(_local_4).apopObj === _arg_2)))
                {
                    return (_local_4);
                };
                _local_5++;
            };
            if (--_arg_3 <= 0)
            {
                return (null);
            };
            _local_5 = 0;
            while (_local_5 < _arg_1.numChildren)
            {
                (_local_4 = this.apopOwner((_arg_1.getChildAt(_local_5) as DisplayObjectContainer), _arg_2, _arg_3));
                if (_local_4 != null)
                {
                    return (_local_4);
                };
                _local_5++;
            };
            return (null);
        }

        public function setSpawnPoint(_arg_1:*, _arg_2:*):void
        {
            (this.spawnPoint.strFrame = _arg_1);
            (this.spawnPoint.strPad = _arg_2);
        }

        public function resetSpawnPoint():void
        {
            (this.spawnPoint.strFrame = "Enter");
            (this.spawnPoint.strPad = "Spawn");
        }

        public function initObjExtra(_arg_1:String):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:Array;
            (this.objExtra = new Object());
            if (((!(_arg_1 == null)) && (!(_arg_1 == ""))))
            {
                _local_2 = _arg_1.split(",");
                _local_3 = 0;
                while (_local_3 < _local_2.length)
                {
                    _local_4 = _local_2[_local_3].split("=");
                    (this.objExtra[_local_4[0]] = _local_4[1]);
                    _local_3++;
                };
            };
        }

        public function initObjInfo(_arg_1:String):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:Array;
            (this.objInfo = new MapInfo());
            if (((!(_arg_1 == null)) && (!(_arg_1 == ""))))
            {
                _local_2 = _arg_1.split(",");
                _local_3 = 0;
                while (_local_3 < _local_2.length)
                {
                    _local_4 = _local_2[_local_3].split("=");
                    (this.objInfo[_local_4[0]] = _local_4[1]);
                    _local_3++;
                };
            };
        }

        private function rasterize(_arg_1:Vector.<MapBitmapItem>, _arg_2:Boolean=false):void
        {
            var _local_3:Number;
            var _local_4:int;
            var _local_5:MapBitmapItem;
            var _local_6:String;
            var _local_7:DisplayObject;
            (this.mapNW = this.rootClass.stage.stageWidth);
            _local_3 = (this.mapNW / this.mapW);
            _local_4 = 0;
            (this.mapNH = Math.round((this.mapH * _local_3)));
            (this._rasterRect.x = 0);
            (this._rasterRect.y = 0);
            (this._rasterRect.width = this.mapNW);
            (this._rasterRect.height = this.mapNH);
            for each (var _local_10:* in _arg_1)
            {
                _local_5 = _local_10;
                _local_10;
                (_local_5.child.x = _local_5.x);
                if (_local_5.bmd != null)
                {
                    _local_5.bmd.dispose();
                };
                (_local_5.bmd = new BitmapData(this.mapNW, this.mapNH, true, 0x999999));
                (this._rasterPoint.x = 0);
                (this._rasterPoint.y = 0);
                (this._rasterPoint = _local_5.child.globalToLocal(this._rasterPoint));
                (this._rasterMatrix.a = (_local_3 * _local_5.child.transform.matrix.a));
                (this._rasterMatrix.b = 0);
                (this._rasterMatrix.c = 0);
                (this._rasterMatrix.d = (_local_3 * _local_5.child.transform.matrix.d));
                (this._rasterMatrix.tx = -((this._rasterPoint.x * _local_3) * _local_5.child.transform.matrix.a));
                (this._rasterMatrix.ty = -((this._rasterPoint.y * _local_3) * _local_5.child.transform.matrix.d));
                _local_5.bmd.draw(_local_5.child, this._rasterMatrix, _local_5.child.transform.colorTransform, null, this._rasterRect, false);
                (_local_5.bm = new Bitmap(_local_5.bmd));
                _local_6 = String(("bmp" + _local_4));
                _local_7 = _local_5.child.parent.getChildByName(_local_6);
                if (_local_7 != null)
                {
                    _local_5.child.parent.removeChild(_local_7);
                };
                _local_5.child.parent.addChildAt(_local_5.bm, (_local_5.child.parent.getChildIndex(_local_5.child) + 1));
                (_local_5.bmDO = _local_5.bm);
                (_local_5.bmDO.name = _local_6);
                (_local_5.bmDO.width = this.mapW);
                (_local_5.bmDO.height = this.mapH);
                (_local_5.child.visible = false);
                if (_arg_2)
                {
                    (_local_5.child.x = (_local_5.child.x + 1200));
                };
                _local_4++;
            };
        }

        private function rebuildMapBMP(_arg_1:MovieClip):void
        {
            var _local_2:MovieClip;
            var _local_3:int;
            var _local_4:MapBitmapItem;
            _local_3 = 0;
            this.clearMapBmps();
            _local_3 = 0;
            while (_local_3 < _arg_1.numChildren)
            {
                (_local_2 = (_arg_1.getChildAt(_local_3) as MovieClip));
                if (((((((((((((((_local_2 is MovieClip) && (_local_2.visible)) && (_local_2.width >= 960)) && (_local_2.name.toLowerCase().indexOf("bmp") == -1)) && (_local_2.name.toLowerCase().indexOf("cs") == -1)) && (_local_2.name.toLowerCase().indexOf("bounds") == -1)) && (MovieClip(_local_2).totalFrames < 15)) && (!("isSolid" in _local_2))) && (!("isFloor" in _local_2))) && (!("isWall" in _local_2))) && (!("walk" in _local_2))) && (!("btnSkip" in _local_2))) && (!("noBmp" in _local_2))) && (!(this.hasButtonChild(_local_2)))))
                {
                    _local_4 = new MapBitmapItem();
                    (_local_4.child = _local_2);
                    (_local_4.x = _local_2.x);
                    this.mapBmps.push(_local_4);
                };
                _local_3++;
            };
            this.rasterize(this.mapBmps);
            if (((!(this.mapTimer == null)) && (!(this.mapTimer.running))))
            {
                this.mapTimer.start();
            };
        }

        public function applySmoothBG():void
        {
            if (this.map == null)
            {
                return;
            };
            if (this.rootClass.litePreference.data.bSmoothBG)
            {
                this.clearMapBmps();
            }
            else
            {
                this.rebuildMapBMP(this.map);
            };
        }

        private function mapResizeCheck(_arg_1:TimerEvent):void
        {
            if (((!(this.map == null)) && (this.mapBmps.length > 0)))
            {
                if (this.mapNW != this.rootClass.stage.stageWidth)
                {
                    this.rasterize(this.mapBmps);
                };
            };
        }

        private function clearMapBmps():void
        {
            var _local_1:MapBitmapItem;
            if (this.mapBmps.length > 0)
            {
                for each (var _local_4:* in this.mapBmps)
                {
                    _local_1 = _local_4;
                    _local_4;
                    if (((_local_1.bmDO) && (_local_1.bmDO.parent)))
                    {
                        _local_1.bmDO.parent.removeChild(_local_1.bmDO);
                    };
                    if (_local_1.bmd != null)
                    {
                        _local_1.bmd.dispose();
                    };
                    if (_local_1.child != null)
                    {
                        (_local_1.child.visible = true);
                    };
                    (_local_1.child = null);
                    (_local_1.bmd = null);
                    (_local_1.bm = null);
                };
            };
            (this.mapBmps = new Vector.<MapBitmapItem>());
        }

        public function initMap():mapData
        {
            (this.mData = new mapData(this.rootClass));
            return (this.mData);
        }

        public function initCutscenes():cutsceneHandler
        {
            if (this.cHandle != null)
            {
                this.cHandle.cancel();
            };
            (this.cHandle = new cutsceneHandler(this.rootClass));
            return (this.cHandle);
        }

        public function initSound(_arg_1:Sound):soundController
        {
            if (((!(this.sController == null)) && (!(this.sController.mChannel == null))))
            {
                try
                {
                    this.sController.mChannel.stop();
                }
                catch(e:Error)
                {
                };
            };
            (this.sController = new soundController(_arg_1, this.rootClass));
            return (this.sController);
        }

        public function gotoHouse(_arg_1:String):void
        {
            (_arg_1 = _arg_1.toLowerCase());
            if ((((!(this.objHouseData == null)) && (this.objHouseData.unm == _arg_1)) && (this.strMapName == "house")))
            {
                return;
            };
            this.rootClass.sfc.sendXtMessage("zm", "house", [_arg_1], "str", 1);
        }

        public function isHouseEquipped():Boolean
        {
            var _local_1:int;
            _local_1 = 0;
            while (_local_1 < this.myAvatar.houseitems.length)
            {
                if (this.myAvatar.houseitems[_local_1].bEquip)
                {
                    return (true);
                };
                _local_1++;
            };
            return (false);
        }

        public function isMyHouse():*
        {
            return (((!(this.objHouseData == null)) && (this.objHouseData.unm == this.myAvatar.objData.strUsername.toLowerCase())) && (this.strMapName == "house"));
        }

        public function showHouseOptions(_arg_1:String):void
        {
            var _local_2:MovieClip;
            _local_2 = this.rootClass.ui.mcPopup.mcHouseOptions;
            switch (_arg_1)
            {
                case "default":
                case "save":
                default:
                    (_local_2.visible = true);
                    (_local_2.bg.x = 0);
                    (_local_2.cnt.x = 0);
                    (_local_2.tTitle.x = 5);
                    (_local_2.bExpand.x = 190);
                    (_local_2.bg.visible = true);
                    (_local_2.cnt.visible = true);
                    (_local_2.tTitle.visible = true);
                    (_local_2.bExpand.visible = false);
                    return;
                case "hide":
                    (_local_2.visible = true);
                    (_local_2.bg.x = 181);
                    (_local_2.cnt.x = 181);
                    (_local_2.tTitle.x = 186);
                    (_local_2.bExpand.x = 120);
                    (_local_2.bg.visible = false);
                    (_local_2.cnt.visible = false);
                    (_local_2.tTitle.visible = false);
                    (_local_2.bExpand.visible = true);
            };
        }

        public function hideHouseOptions():void
        {
            var _local_1:MovieClip;
            var _local_2:int;
            _local_1 = this.rootClass.ui.mcPopup.mcHouseOptions;
            if (_local_1.visible)
            {
                _local_2 = 0;
                while (_local_2 < _local_1.numChildren)
                {
                    (_local_1.getChildAt(_local_2).x = 190);
                    _local_2++;
                };
            };
            (_local_1.visible = false);
        }

        public function onHouseOptionsDesignClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.toggleHouseEdit();
        }

        public function onHouseOptionsSaveClick(_arg_1:MouseEvent):void
        {
            if (this.hasModified)
            {
                this.rootClass.mixer.playSound("Click");
                this.saveHouseSetup();
            };
        }

        public function onHouseOptionsHideClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.showHouseOptions("hide");
        }

        public function onHouseOptionsExpandClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.showHouseOptions("default");
        }

        public function onHouseOptionsFloorClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.showHouseInventory(70);
        }

        public function onHouseOptionsWallClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.showHouseInventory(72);
        }

        public function onHouseOptionsMiscClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.showHouseInventory(73);
        }

        public function onHouseOptionsHouseReset(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            var _local_3:*;
            this.rootClass.mixer.playSound("Click");
            _local_2 = new ModalMC();
            _local_3 = {};
            (_local_3.params = {});
            (_local_3.strBody = "Are you sure you want to reset the entire house?");
            (_local_3.callback = this.confirmClear);
            (_local_3.btns = "dual");
            this.rootClass.ui.ModalStack.addChild(_local_2);
            _local_2.init(_local_3);
        }

        public function confirmClear(_arg_1:Object):void
        {
            var _local_2:int;
            var _local_3:DisplayObject;
            if (_arg_1.accept)
            {
                _local_2 = 0;
                while (_local_2 < this.CHARS.numChildren)
                {
                    _local_3 = this.CHARS.getChildAt(_local_2);
                    if (((_local_3.hasOwnProperty("isHouseItem")) && (MovieClip(_local_3).isHouseItem)))
                    {
                        this.CHARS.removeChild(_local_3);
                        _local_2--;
                    };
                    _local_2++;
                };
                (this.objHouseData.sHouseInfo = "");
                (this.objHouseData.arrPlacement = []);
                this.initEquippedItems(this.objHouseData.arrPlacement);
                this.sendSaveHouseSetup(this.objHouseData.sHouseInfo);
                this.rootClass.requestAPI("HouseSaveRoom", {"frame":"*"}, this.callbackC, this.callbackB, true);
            };
        }

        public function callbackC(_arg_1:Event):void
        {
            if (_arg_1.target.data == "cleared")
            {
                this.rootClass.addUpdate("House cleared successfully.");
                this.rootClass.chatF.pushMsg("server", "House cleared successfully.", "SERVER", "", 0);
                this.cleanEverything();
            }
            else
            {
                this.rootClass.chatF.pushMsg("warning", (("Error clearing your house. (CODE: " + _arg_1.target.data) + ")"), "SERVER", "", 0);
            };
        }

        public function cleanEverything():void
        {
            var _local_1:int;
            var _local_2:DisplayObject;
            _local_1 = 0;
            while (_local_1 < this.CHARS.numChildren)
            {
                _local_2 = this.CHARS.getChildAt(_local_1);
                if (((_local_2.hasOwnProperty("isHouseItem")) && (MovieClip(_local_2).isHouseItem)))
                {
                    this.CHARS.removeChild(_local_2);
                    _local_1--;
                };
                _local_1++;
            };
            (this.objHouseData.sHouseInfo = "");
            (this.objHouseData.sData = new Object());
            (this.objHouseData.arrPlacement = []);
            this.initEquippedItems(this.objHouseData.arrPlacement);
        }

        public function onHouseOptionsHouseClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            this.gotoTown("buyhouse", "Enter", "Spawn");
        }

        public function showHouseInventory(_arg_1:int):*
        {
            if (this.myAvatar.houseitems != null)
            {
                this.sendLoadShopRequest(_arg_1);
            };
        }

        public function discardHouseChanges(_arg_1:Object):*
        {
            var _local_2:DisplayObject;
            var _local_3:int;
            var _local_4:*;
            var _local_5:int;
            if (_arg_1.accept)
            {
                this.saveHouseSetup();
            }
            else
            {
                (this.hasModified = false);
                if (this.rootClass.ui.mcPopup.mcHouseItemHandle.visible)
                {
                    (this.rootClass.ui.mcPopup.mcHouseItemHandle.tgt = null);
                    (this.rootClass.ui.mcPopup.mcHouseItemHandle.x = 1000);
                    (this.rootClass.ui.mcPopup.mcHouseItemHandle.visible = false);
                };
                _local_3 = 0;
                while (_local_3 < this.CHARS.numChildren)
                {
                    _local_2 = this.CHARS.getChildAt(_local_3);
                    if (((_local_2.hasOwnProperty("isHouseItem")) && (MovieClip(_local_2).isHouseItem)))
                    {
                        this.CHARS.removeChild(_local_2);
                        _local_3--;
                    };
                    _local_3++;
                };
                if (this.isLegacy())
                {
                    _local_3 = 0;
                    while (_local_3 < this.objHouseData.arrPlacement.length)
                    {
                        if (this.strFrame == this.objHouseData.arrPlacement[_local_3].c)
                        {
                            this.objHouseData.arrPlacement.splice(_local_3, 1);
                            _local_3--;
                        };
                        _local_3++;
                    };
                    for each (var _local_8:* in this.frameCopy)
                    {
                        _local_4 = _local_8;
                        _local_8;
                        this.objHouseData.arrPlacement.push(_local_4);
                    };
                }
                else
                {
                    (this.objHouseData.arrPlacement[this.strFrame] = new Object());
                    (this.objHouseData.arrPlacement[this.strFrame]["xi"] = []);
                    _local_5 = 0;
                    for each (_local_8 in this.frameCopy)
                    {
                        _local_4 = _local_8;
                        _local_8;
                        this.objHouseData.arrPlacement[this.strFrame]["xi"].push(_local_4);
                        _local_5++;
                    };
                    if (_local_5 == 0)
                    {
                        (this.objHouseData.arrPlacement[this.strFrame] = null);
                    };
                };
                this.updateHouseItems();
            };
            if (((!(this.hasModified)) && (this.rootClass.ui.mcPopup.mcHouseMenu.visible)))
            {
                this.toggleHouseEdit();
            };
        }

        public function toggleHouseEdit():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:int;
            var _local_4:DisplayObject;
            var _local_5:*;
            if (((this.isMyHouse()) && (!(this.myAvatar.houseitems == null))))
            {
                if (this.rootClass.ui.mcPopup.mcHouseMenu.visible)
                {
                    if (this.hasModified)
                    {
                        _local_1 = new ModalMC();
                        _local_2 = {};
                        (_local_2.params = {});
                        (_local_2.strBody = "Do you want to Save (Yes) or Undo (No) the room?");
                        (_local_2.callback = this.discardHouseChanges);
                        (_local_2.btns = "dual");
                        this.rootClass.ui.ModalStack.addChild(_local_1);
                        _local_1.init(_local_2);
                        return;
                    };
                    this.rootClass.ui.mcPopup.mcHouseMenu.hideEditMenu();
                    this.setEditMode(false);
                }
                else
                {
                    if (this.arrHouseItemQueue.length > 0)
                    {
                        this.rootClass.showMessageBox("Please wait for your house items to finish loading on your screen before being able to edit them.");
                        return;
                    };
                    if (this.isLegacy())
                    {
                        (this.frameCopy = []);
                        _local_3 = 0;
                        while (_local_3 < this.CHARS.numChildren)
                        {
                            _local_4 = this.CHARS.getChildAt(_local_3);
                            if (((_local_4.hasOwnProperty("isHouseItem")) && (MovieClip(_local_4).isHouseItem)))
                            {
                                if (MovieClip(_local_4).isStable)
                                {
                                    this.frameCopy.push({
                                        "c":this.strFrame,
                                        "ID":MovieClip(_local_4).ItemID,
                                        "x":_local_4.x,
                                        "y":_local_4.y
                                    });
                                };
                            };
                            _local_3++;
                        };
                    }
                    else
                    {
                        (this.frameCopy = []);
                        if (this.objHouseData.arrPlacement[this.strFrame])
                        {
                            for each (var _local_8:* in this.objHouseData.arrPlacement[this.strFrame]["xi"])
                            {
                                _local_5 = _local_8;
                                _local_8;
                                this.frameCopy.push(_local_5);
                            };
                        };
                    };
                    this.rootClass.ui.mcPopup.mcHouseMenu.showEditMenu();
                    this.setEditMode(true);
                };
            }
            else
            {
                if (this.strMapName == "buyhouse")
                {
                    if (!this.rootClass.ui.mcPopup.mcHouseMenu.visible)
                    {
                        this.rootClass.ui.mcPopup.mcHouseMenu.showEditMenu();
                    }
                    else
                    {
                        this.rootClass.ui.mcPopup.mcHouseMenu.hideEditMenu();
                    };
                };
            };
        }

        private function houseBounds(_arg_1:Event):void
        {
            if (((((!(this.isMyHouse())) || (!(this.strFrame == this.houseFrame))) || (this.bitWalk)) || (!(this.strMapName == "house"))))
            {
                (this.houseFrame = "");
                this.removeEventListener(Event.ENTER_FRAME, this.houseBounds);
                this.toggleHouseEdit();
                this.setEditMode(false);
            };
        }

        public function setEditMode(_arg_1:Boolean):*
        {
            var _local_2:*;
            if (_arg_1)
            {
                (this.houseFrame = this.strFrame);
                for each (var _local_5:* in this.avatars)
                {
                    _local_2 = _local_5;
                    _local_5;
                    if (_local_2.pMC)
                    {
                        (_local_2.pMC.visible = false);
                        _local_2.unloadPet();
                    };
                };
                (this.myAvatar.isWorldCamera = true);
                (this.bitWalk = false);
                this.addEventListener(Event.ENTER_FRAME, this.houseBounds, false, 0, true);
            }
            else
            {
                for each (_local_5 in this.avatars)
                {
                    _local_2 = _local_5;
                    _local_5;
                    if (((_local_2.pMC) && ((_local_2.isMyAvatar) || ((!(_local_2.dataLeaf == null)) && (String(_local_2.dataLeaf.strFrame) == this.strFrame)))))
                    {
                        (_local_2.pMC.visible = true);
                        _local_2.loadPet();
                    };
                };
                (this.myAvatar.isWorldCamera = false);
                (this.bitWalk = true);
            };
        }

        public function loadHouseInventory():*
        {
            this.rootClass.sfc.sendXtMessage("zm", "loadHouseInventory", [], "str", this.curRoom);
        }

        public function updateHouseItems():void
        {
            var _local_1:int;
            var _local_2:Object;
            var _local_3:*;
            if (this.objHouseData != null)
            {
                if (this.isMyHouse())
                {
                    this.initEquippedItems(this.objHouseData.arrPlacement);
                };
                (this.arrHouseItemQueue = []);
                try
                {
                    this.ldr_House.close();
                }
                catch(e:Error)
                {
                };
                if (this.isLegacy())
                {
                    _local_1 = 0;
                    while (_local_1 < this.objHouseData.arrPlacement.length)
                    {
                        if (this.strFrame == this.objHouseData.arrPlacement[_local_1].c)
                        {
                            _local_2 = this.getHouseItem(this.objHouseData.arrPlacement[_local_1].ID);
                            if (_local_2 != null)
                            {
                                this.loadHouseItem(_local_2, this.objHouseData.arrPlacement[_local_1].x, this.objHouseData.arrPlacement[_local_1].y);
                            };
                        };
                        _local_1++;
                    };
                }
                else
                {
                    for (var _local_6:* in this.objHouseData.arrPlacement)
                    {
                        _local_3 = _local_6;
                        _local_6;
                        if (this.strFrame == _local_3)
                        {
                            if (!((!(this.objHouseData.arrPlacement[_local_3])) || (!(this.objHouseData.arrPlacement[_local_3]["xi"]))))
                            {
                                _local_1 = 0;
                                while (_local_1 < this.objHouseData.arrPlacement[_local_3]["xi"].length)
                                {
                                    (_local_2 = this.getHouseItem(this.objHouseData.arrPlacement[_local_3]["xi"][_local_1]["ID"]));
                                    if (_local_2 != null)
                                    {
                                        this.loadHouseItem(_local_2, this.objHouseData.arrPlacement[_local_3]["xi"][_local_1]["x"], this.objHouseData.arrPlacement[_local_3]["xi"][_local_1]["y"], this.objHouseData.arrPlacement[_local_3]["xi"][_local_1]["f"], this.objHouseData.arrPlacement[_local_3]["xi"][_local_1]["m"]);
                                    };
                                    _local_1++;
                                };
                            };
                        };
                    };
                };
            };
        }

        public function attachHouseItem(_arg_1:Object):void
        {
            var _local_3:*;
            var _local_4:MovieClip;
            if (this.objHouseData == null)
            {
                return;
            };
            if (((_arg_1.item.sLink == null) || (!(this.loaderD.hasDefinition(_arg_1.item.sLink)))))
            {
                if (_arg_1.item.sLink != null)
                {
                    trace(((("[Load] ERR missing linkage " + _arg_1.item.sLink) + " ") + _arg_1.item.sFile));
                };
                return;
            };
            var _local_2:Class = (this.loaderD.getDefinition(_arg_1.item.sLink) as Class);
            _local_3 = new (_local_2)();
            (_local_3.f = _arg_1.f);
            (_local_3.x = _arg_1.x);
            (_local_3.y = _arg_1.y);
            (_local_3.ItemID = _arg_1.item.ItemID);
            (_local_3.item = _arg_1.item);
            (_local_3.isHouseItem = true);
            (_local_3.isStable = false);
            _local_3.addEventListener(MouseEvent.MOUSE_DOWN, this.onHouseItemClick, false, 0, true);
            if (_local_3.f)
            {
                (_local_3.scaleX = (_local_3.scaleX * -1));
            };
            this.setHouseItemScale(_local_3, int(_arg_1.m), false);
            _local_4 = (this.CHARS.addChild(_local_3) as MovieClip);
            (_local_4.name = ("mc" + getQualifiedClassName(_local_4)));
            this.houseItemValidate(_local_3);
        }

        public function houseScaleRange(_arg_1:MovieClip):Array
        {
            var _local_2:Rectangle;
            var _local_3:int;
            var _local_4:int;
            _local_2 = _arg_1.getBounds(_arg_1);
            if (((_local_2.width <= 0) || (_local_2.height <= 0)))
            {
                return (null);
            };
            _local_3 = int(Math.ceil(((100 * HOUSE_MIN_PX) / Math.min(_local_2.width, _local_2.height))));
            _local_4 = int(Math.floor((100 * Math.min((960 / _local_2.width), (550 / _local_2.height)))));
            return ([Math.max(HOUSE_MAG_MIN, Math.min(_local_3, 100)), Math.min(HOUSE_MAG_MAX, Math.max(_local_4, 100))]);
        }

        public function houseMagOf(_arg_1:MovieClip):int
        {
            var _local_2:int;
            _local_2 = int(_arg_1.houseMag);
            return ((_local_2 > 0) ? _local_2 : 100);
        }

        public function setHouseItemScale(_arg_1:MovieClip, _arg_2:int, _arg_3:Boolean=true):int
        {
            var _local_4:Array;
            var _local_5:Number;
            if (_arg_2 <= 0)
            {
                (_arg_2 = 100);
            };
            _local_4 = ((_arg_3) ? this.houseScaleRange(_arg_1) : null);
            if (_local_4 == null)
            {
                (_local_4 = [HOUSE_MAG_MIN, HOUSE_MAG_MAX]);
            };
            (_arg_2 = Math.max(_local_4[0], Math.min(_local_4[1], _arg_2)));
            (_arg_1.houseMag = _arg_2);
            _local_5 = (_arg_2 / 100);
            (_arg_1.scaleX = ((_arg_1.scaleX < 0) ? -(_local_5) : _local_5));
            (_arg_1.scaleY = _local_5);
            return (_arg_2);
        }

        public function onHouseItemClick(_arg_1:Event):void
        {
            var _local_2:MovieClip;
            _local_2 = (_arg_1.currentTarget as MovieClip);
            if (((this.isMyHouse()) && (this.rootClass.ui.mcPopup.mcHouseMenu.visible)))
            {
                this.rootClass.ui.mcPopup.mcHouseMenu.drawItemHandle(MovieClip(_arg_1.currentTarget));
                this.rootClass.ui.mcPopup.mcHouseMenu.onHandleMoveClick(_arg_1.clone());
            }
            else
            {
                if (((_local_2.btnButton == null) || (!(_local_2.btnButton.hasEventListener(MouseEvent.CLICK)))))
                {
                    this.onWalkClick();
                };
            };
        }

        public function houseItemValidate(_arg_1:MovieClip):void
        {
            var _local_2:*;
            var _local_3:int;
            var _local_4:DisplayObject;
            _local_2 = this.getHouseItem(_arg_1.ItemID);
            if (_local_2 == null)
            {
                MovieClip(_arg_1.parent).removeChild(_arg_1);
                return;
            };
            if (_local_2.sType == "Floor Item")
            {
                (_arg_1.isStable = false);
                _arg_1.addEventListener(Event.ENTER_FRAME, this.onHouseItemEnterFrame, false, 0, true);
            }
            else
            {
                if (_local_2.sType == "Wall Item")
                {
                    (_arg_1.isStable = true);
                    _local_3 = 0;
                    while (_local_3 < this.map.numChildren)
                    {
                        _local_4 = this.map.getChildAt(_local_3);
                        if ((((_local_4 is MovieClip) && (MovieClip(_local_4).isFloor)) && (MovieClip(_local_4).hitTestObject(_arg_1))))
                        {
                            (_arg_1.isStable = false);
                            break;
                        };
                        _local_3++;
                    };
                    if (!_arg_1.isStable)
                    {
                        (_arg_1.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 150, 0, 0, 0));
                    }
                    else
                    {
                        (_arg_1.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0));
                    };
                };
            };
        }

        public function onHouseItemEnterFrame(_arg_1:Event):void
        {
            var _local_2:MovieClip;
            var _local_3:int;
            var _local_4:DisplayObject;
            var _local_5:Rectangle;
            _local_2 = (_arg_1.currentTarget as MovieClip);
            if (_local_2 == null)
            {
                return;
            };
            if (((_local_2.parent == null) || (this.map == null)))
            {
                _local_2.removeEventListener(Event.ENTER_FRAME, this.onHouseItemEnterFrame);
                return;
            };
            _local_3 = 0;
            while (_local_3 < this.map.numChildren)
            {
                _local_4 = this.map.getChildAt(_local_3);
                if ((((_local_4 is MovieClip) && (MovieClip(_local_4).isFloor)) && (MovieClip(_local_4).hitTestPoint(_local_2.x, _local_2.y))))
                {
                    _local_2.removeEventListener(Event.ENTER_FRAME, this.onHouseItemEnterFrame);
                    (_local_2.isStable = true);
                    break;
                };
                _local_3++;
            };
            if (!_local_2.isStable)
            {
                _local_5 = _local_2.getBounds(this.rootClass.stage);
                if ((_local_5.y + (_local_5.height / 2)) > 495)
                {
                    (_local_2.isStable = true);
                    (_local_2.y = Math.ceil((_local_5.y - (_local_5.y - _local_2.y))));
                    _local_2.removeEventListener(Event.ENTER_FRAME, this.onHouseItemEnterFrame);
                }
                else
                {
                    (_local_2.y = (_local_2.y + 10));
                };
                if (((this.rootClass.ui.mcPopup.mcHouseMenu) && (this.rootClass.ui.mcPopup.mcHouseMenu.visible)))
                {
                    this.rootClass.ui.mcPopup.mcHouseMenu.drawItemHandle(_local_2);
                };
            };
        }

        public function isLegacy():Boolean
        {
            if (((!(this.objHouseData == null)) && ((this.objHouseData.sData == "") && (this.objHouseData.sHouseInfo == ""))))
            {
                return (false);
            };
            return (!((!(this.objHouseData == null)) && (!(this.objHouseData.sData == ""))));
        }

        public function initHouseData(_arg_1:Object):void
        {
            (this.arrHouseItemQueue = []);
            try
            {
                this.ldr_House.close();
            }
            catch(eHL:Error)
            {
            };
            (this.objHouseData = _arg_1);
            if (this.objHouseData != null)
            {
                if (!this.isLegacy())
                {
                    if (this.isMyHouse())
                    {
                        this.searchForInequalities();
                    };
                    (this.objHouseData.arrPlacement = this.objHouseData.sData);
                    if (this.objHouseData.sData == "")
                    {
                        (this.objHouseData.arrPlacement = {});
                    };
                    if (this.isMyHouse())
                    {
                        this.rootClass.chatF.pushMsg("server", "Your house data has been upgraded.", "SERVER", "", 0);
                    };
                }
                else
                {
                    (this.objHouseData.arrPlacement = this.createItemPlacementArray(this.objHouseData.sHouseInfo));
                    if (this.isMyHouse())
                    {
                        this.rootClass.chatF.pushMsg("server", "Your house data needs to be upgraded. Upgrading will start shortly.", "SERVER", "", 0);
                    };
                };
                this.verifyItemQty();
            };
            if (((this.isMyHouse()) && (this.imbalancedHouseCells.length > 0)))
            {
                this.massAutoSave();
            };
        }

        public function massAutoSave():void
        {
            (this.convertTimer = new Timer(500, 1));
            this.convertTimer.addEventListener(TimerEvent.TIMER, this.onAutoSave, false, 0, true);
            this.convertTimer.start();
        }

        public function onAutoSave(_arg_1:TimerEvent):void
        {
            var _local_2:String;
            _local_2 = this.imbalancedHouseCells.shift();
            this.rootClass.mcConnDetail.showConn((("Upgrading room " + _local_2) + "..."), false, true);
            this.rootClass.chatF.pushMsg("server", (("Saving room " + _local_2) + "..."), "SERVER", "", 0);
            this.rootClass.requestAPI("HouseSaveRoom", {
                "frame":_local_2,
                "layout":this.objHouseData.sData[_local_2]
            }, this.callbackA, this.callbackB, true);
            if (this.imbalancedHouseCells.length < 1)
            {
                this.rootClass.mcConnDetail.hideConn();
                this.convertTimer.removeEventListener(TimerEvent.TIMER, this.onSendConvert);
                this.convertTimer.reset();
                (this.convertTimer = null);
            };
        }

        public function searchForInequalities():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:Array;
            var _local_4:int;
            var _local_5:Boolean;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            var _local_9:int;
            _local_1 = {};
            for (var _local_12:* in this.objHouseData.sData)
            {
                _local_2 = _local_12;
                _local_12;
                if (!((!(this.objHouseData.sData[_local_2])) || (!(this.objHouseData.sData[_local_2]["xi"]))))
                {
                    _local_4 = 0;
                    while (_local_4 < this.objHouseData.sData[_local_2]["xi"].length)
                    {
                        _local_7 = this.objHouseData.sData[_local_2]["xi"][_local_4]["ID"];
                        if (_local_1[_local_7] == null)
                        {
                            (_local_1[_local_7] = 1);
                        }
                        else
                        {
                            _local_1[_local_7]++;
                        };
                        _local_4++;
                    };
                };
            };
            _local_3 = [];
            _local_4 = 0;
            while (_local_4 < this.myAvatar.houseitems.length)
            {
                _local_8 = this.myAvatar.houseitems[_local_4];
                if (Number(_local_1[_local_8.ItemID]) > Number(_local_8.iQty))
                {
                    _local_3.push(_local_8.ItemID);
                };
                _local_4++;
            };
            if (_local_3.length == 0)
            {
                return;
            };
            (this.imbalancedHouseCells = []);
            _local_5 = false;
            for (_local_12 in this.objHouseData.sData)
            {
                _local_6 = _local_12;
                _local_12;
                (_local_5 = false);
                if (!((!(this.objHouseData.sData[_local_6])) || (!(this.objHouseData.sData[_local_6]["xi"]))))
                {
                    _local_9 = 0;
                    while (_local_9 < this.objHouseData.sData[_local_6]["xi"].length)
                    {
                        if (_local_3.indexOf(this.objHouseData.sData[_local_6]["xi"][_local_9]["ID"]) > -1)
                        {
                            this.objHouseData.sData[_local_6]["xi"].splice(_local_9, 1);
                            _local_9--;
                            (_local_5 = true);
                        };
                        _local_9++;
                    };
                    if (_local_5)
                    {
                        this.imbalancedHouseCells.push(_local_6);
                    };
                };
            };
        }

        public function initMassConvert():void
        {
            if (this.objHouseData != null)
            {
                if (this.objHouseData.sHouseInfo != "")
                {
                    if (this.isLegacy())
                    {
                        this.massConvert();
                    };
                };
            };
        }

        public function verifyItemQty():void
        {
            var _local_1:*;
            var _local_2:int;
            var _local_3:*;
            var _local_4:*;
            _local_1 = {};
            if (this.isLegacy())
            {
                _local_2 = 0;
                while (_local_2 < this.objHouseData.arrPlacement.length)
                {
                    _local_3 = this.objHouseData.arrPlacement[_local_2].ID;
                    if (_local_1[_local_3] == null)
                    {
                        (_local_1[_local_3] = 1);
                    }
                    else
                    {
                        _local_1[_local_3]++;
                    };
                    _local_2++;
                };
            }
            else
            {
                for (var _local_7:* in this.objHouseData.arrPlacement)
                {
                    _local_4 = _local_7;
                    _local_7;
                    if (_local_4 == this.strFrame)
                    {
                        if (!((!(this.objHouseData.arrPlacement[_local_4])) || (!(this.objHouseData.arrPlacement[_local_4]["xi"]))))
                        {
                            _local_2 = 0;
                            while (_local_2 < this.objHouseData.arrPlacement[_local_4]["xi"].length)
                            {
                                (_local_3 = this.objHouseData.arrPlacement[_local_4]["xi"][_local_2]["ID"]);
                                if (_local_1[_local_3] == null)
                                {
                                    (_local_1[_local_3] = 1);
                                }
                                else
                                {
                                    _local_1[_local_3]++;
                                };
                                _local_2++;
                            };
                        };
                    };
                };
            };
        }

        public function getHouseItem(_arg_1:int):Object
        {
            var _local_2:int;
            var _local_3:int;
            if (this.isMyHouse())
            {
                _local_2 = 0;
                while (_local_2 < this.myAvatar.houseitems.length)
                {
                    if (this.myAvatar.houseitems[_local_2].ItemID == _arg_1)
                    {
                        return (this.myAvatar.houseitems[_local_2]);
                    };
                    _local_2++;
                };
            }
            else
            {
                _local_3 = 0;
                while (_local_3 < this.objHouseData.items.length)
                {
                    if (this.objHouseData.items[_local_3].ItemID == _arg_1)
                    {
                        return (this.objHouseData.items[_local_3]);
                    };
                    _local_3++;
                };
            };
            return (null);
        }

        public function removeSelectedItem():void
        {
            var _local_1:MovieClip;
            if (this.objHouseData.selectedMC == null)
            {
                this.rootClass.MsgBox.notify("Please selected an item to be removed.");
            }
            else
            {
                _local_1 = this.objHouseData.selectedMC;
                _local_1.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHouseItemClick);
                this.unequipHouseItem(_local_1.ItemID);
                this.CHARS.removeChild(_local_1);
                delete this.objHouseData.selectedMC;
            };
        }

        public function equipHouse(_arg_1:Object):void
        {
            var _local_2:*;
            var _local_3:*;
            _local_2 = new ModalMC();
            _local_3 = {};
            (_local_3.strBody = (("Are you sure you want to equip '" + _arg_1.sName) + "'?"));
            (_local_3.params = {"item":_arg_1});
            (_local_3.callback = this.equipHouseRequest);
            this.rootClass.ui.ModalStack.addChild(_local_2);
            _local_2.init(_local_3);
        }

        public function equipHouseRequest(_arg_1:*):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.sendEquipItemRequest(_arg_1.item);
                this.rootClass.world.equipHouseByID(_arg_1.item.ItemID);
            };
        }

        public function equipHouseByID(_arg_1:int):void
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.myAvatar.houseitems.length)
            {
                (this.myAvatar.houseitems[_local_2].bEquip = ((this.myAvatar.houseitems[_local_2].ItemID == _arg_1) ? 1 : 0));
                _local_2++;
            };
            if (this.rootClass.ui.mcPopup.currentLabel == "HouseInventory")
            {
                MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshItems"});
            };
        }

        public function massConvert():void
        {
            var _local_1:*;
            (this.houseJson = new Object());
            for each (var _local_4:* in this.createItemPlacementArray(this.objHouseData.sHouseInfo))
            {
                _local_1 = _local_4;
                _local_4;
                if (_local_1.c)
                {
                    if (!this.frameExists(_local_1.c))
                    {
                        trace(("[Map] massConvert: skipping missing frame " + _local_1.c));
                    }
                    else
                    {
                        if (!this.houseJson.hasOwnProperty(_local_1.c))
                        {
                            (this.houseJson[_local_1.c] = new Object());
                            (this.houseJson[_local_1.c]["xi"] = []);
                        };
                        this.houseJson[_local_1.c]["xi"].push({
                            "ID":parseInt(_local_1.ID),
                            "x":parseInt(_local_1.x),
                            "y":parseInt(_local_1.y)
                        });
                    };
                };
            };
            (this.finishedCells = []);
            this.retrieveUnsentCell();
            (this.convertTimer = new Timer(500, 1));
            this.convertTimer.addEventListener(TimerEvent.TIMER, this.onSendConvert, false, 0, true);
            this.convertTimer.start();
        }

        public function retrieveUnsentCell():void
        {
            var _local_1:*;
            for (var _local_4:* in this.houseJson)
            {
                _local_1 = _local_4;
                _local_4;
                if (this.finishedCells.indexOf(_local_1) == -1)
                {
                    (this.activeCell = _local_1);
                    this.finishedCells.push(_local_1);
                    return;
                };
            };
            this.rootClass.mcConnDetail.hideConn();
            if (this.convertTimer)
            {
                this.convertTimer.removeEventListener(TimerEvent.TIMER, this.onSendConvert);
                this.convertTimer.reset();
                (this.convertTimer = null);
            };
        }

        public function onSendConvert(_arg_1:TimerEvent):void
        {
            var _local_2:*;
            this.rootClass.mcConnDetail.showConn((("Converting frame " + this.activeCell) + " from legacy house data..."), false, true);
            this.rootClass.chatF.pushMsg("server", (("Saving room " + this.activeCell) + "..."), "SERVER", "", 0);
            this.rootClass.requestAPI("HouseSaveRoom", {
                "frame":this.activeCell,
                "layout":this.houseJson[this.activeCell]
            }, this.callbackA, this.callbackB, true);
            for each (var _local_5:* in this.houseJson[this.activeCell]["xi"])
            {
                _local_2 = _local_5;
                _local_5;
            };
            this.retrieveUnsentCell();
        }

        public function saveHouseSetup():void
        {
            var _local_1:int;
            var _local_2:Object;
            var _local_3:DisplayObject;
            var _local_4:*;
            _local_1 = 0;
            while (_local_1 < this.CHARS.numChildren)
            {
                _local_3 = this.CHARS.getChildAt(_local_1);
                if (((_local_3.hasOwnProperty("isHouseItem")) && (MovieClip(_local_3).isHouseItem)))
                {
                    if (!MovieClip(_local_3).isStable)
                    {
                        this.rootClass.showMessageBox((MovieClip(_local_3).item.sName + " is not properly placed!"));
                        return;
                    };
                };
                _local_1++;
            };
            _local_2 = new Object();
            (_local_2["xi"] = []);
            _local_1 = 0;
            while (_local_1 < this.CHARS.numChildren)
            {
                (_local_3 = this.CHARS.getChildAt(_local_1));
                if (((_local_3.hasOwnProperty("isHouseItem")) && (MovieClip(_local_3).isHouseItem)))
                {
                    if (MovieClip(_local_3).isStable)
                    {
                        _local_4 = {
                            "ID":int(MovieClip(_local_3).ItemID),
                            "x":int(_local_3.x),
                            "y":int(_local_3.y)
                        };
                        if (MovieClip(_local_3).scaleX < 0)
                        {
                            (_local_4["f"] = 1);
                        };
                        if (this.houseMagOf(MovieClip(_local_3)) != 100)
                        {
                            (_local_4["m"] = this.houseMagOf(MovieClip(_local_3)));
                        };
                        _local_2["xi"].push(_local_4);
                    }
                    else
                    {
                        this.rootClass.chatF.pushMsg("warning", (MovieClip(_local_3).item.sName + " was removed for being in an invalid position."), "SERVER", "", 0);
                        this.unequipHouseItem(MovieClip(_local_3).ItemID);
                        _local_3.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHouseItemClick);
                        this.CHARS.removeChild(_local_3);
                    };
                };
                _local_1++;
            };
            (this.objHouseData.arrPlacement[this.strFrame] = _local_2);
            this.rootClass.requestAPI("HouseSaveRoom", {
                "frame":this.strFrame,
                "layout":_local_2
            }, this.callbackA, this.callbackB, true);
            (this.hasModified = false);
        }

        public function callbackA(_arg_1:Event):void
        {
            if (_arg_1.target.data == "success")
            {
                this.rootClass.addUpdate("House saved successfully.");
                this.rootClass.chatF.pushMsg("server", "House saved successfully.", "SERVER", "", 0);
                if (this.convertTimer)
                {
                    this.convertTimer.start();
                };
            }
            else
            {
                this.rootClass.chatF.pushMsg("warning", (("Error saving your house. (CODE: " + _arg_1.target.data) + ")"), "SERVER", "", 0);
                this.convertTimer.removeEventListener(TimerEvent.TIMER, this.onSendConvert);
                this.convertTimer.reset();
                (this.convertTimer = null);
                this.rootClass.mcConnDetail.hideConn();
            };
        }

        public function callbackB(_arg_1:IOErrorEvent):void
        {
            this.rootClass.chatF.pushMsg("warning", "IOError occurred.", "SERVER", "", 0);
        }

        public function createItemPlacementString(_arg_1:Array):String
        {
            var _local_2:String;
            var _local_3:int;
            var _local_4:*;
            _local_2 = "";
            if (_arg_1.length > 0)
            {
                _local_3 = 0;
                while (_local_3 < _arg_1.length)
                {
                    for (var _local_7:* in _arg_1[_local_3])
                    {
                        _local_4 = _local_7;
                        _local_7;
                        (_local_2 = ((((_local_2 + _local_4) + ":") + _arg_1[_local_3][_local_4]) + ","));
                    };
                    (_local_2 = _local_2.substring(0, (_local_2.length - 1)));
                    (_local_2 = (_local_2 + "|"));
                    _local_3++;
                };
                (_local_2 = _local_2.substring(0, (_local_2.length - 1)));
            };
            return (_local_2);
        }

        public function createItemPlacementArray(_arg_1:String):Array
        {
            var _local_2:Array;
            var _local_3:*;
            var _local_4:int;
            var _local_5:*;
            var _local_6:*;
            var _local_7:int;
            _local_2 = [];
            if (_arg_1.length > 0)
            {
                _local_3 = _arg_1.split("|");
                _local_4 = 0;
                while (_local_4 < _local_3.length)
                {
                    _local_5 = {};
                    _local_6 = _local_3[_local_4].split(",");
                    _local_7 = 0;
                    while (_local_7 < _local_6.length)
                    {
                        (_local_5[_local_6[_local_7].split(":")[0]] = _local_6[_local_7].split(":")[1]);
                        _local_7++;
                    };
                    if (this.getHouseItem(parseInt(_local_5["ID"])) != null)
                    {
                        _local_2.push(_local_5);
                    };
                    _local_4++;
                };
            };
            return (_local_2);
        }

        public function sendSaveHouseSetup(_arg_1:*):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "housesave", [_arg_1], "str", 1);
        }

        public function frameExists(_arg_1:String):Boolean
        {
            var _local_2:*;
            if (!_arg_1)
            {
                return (false);
            };
            for each (var _local_5:* in this.rootClass.world.map.currentScene.labels)
            {
                _local_2 = _local_5;
                _local_5;
                if (_local_2.name == _arg_1)
                {
                    return (true);
                };
            };
            return (false);
        }

        public function initEquippedItems(_arg_1:*):void
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:*;
            if (!this.objHouseData)
            {
                return;
            };
            if (this.isLegacy())
            {
                _local_2 = 0;
                while (_local_2 < this.myAvatar.houseitems.length)
                {
                    if (this.myAvatar.houseitems[_local_2].sType != "House")
                    {
                        (this.myAvatar.houseitems[_local_2].bEquip = 0);
                        _local_3 = 0;
                        while (_local_3 < _arg_1.length)
                        {
                            if (((this.myAvatar.houseitems[_local_2].ItemID == _arg_1[_local_3].ID) && (this.frameExists(_arg_1[_local_3].c))))
                            {
                                (this.myAvatar.houseitems[_local_2].bEquip = (this.myAvatar.houseitems[_local_2].bEquip + 1));
                            };
                            _local_3++;
                        };
                    };
                    _local_2++;
                };
            }
            else
            {
                _local_2 = 0;
                while (_local_2 < this.myAvatar.houseitems.length)
                {
                    if (this.myAvatar.houseitems[_local_2].sType != "House")
                    {
                        (this.myAvatar.houseitems[_local_2].bEquip = 0);
                        for (var _local_7:* in _arg_1)
                        {
                            _local_4 = _local_7;
                            _local_7;
                            if (this.frameExists(_local_4))
                            {
                                if (_arg_1[_local_4])
                                {
                                    _local_3 = 0;
                                    while (_local_3 < _arg_1[_local_4]["xi"].length)
                                    {
                                        if (this.myAvatar.houseitems[_local_2].ItemID == _arg_1[_local_4]["xi"][_local_3].ID)
                                        {
                                            (this.myAvatar.houseitems[_local_2].bEquip = (this.myAvatar.houseitems[_local_2].bEquip + 1));
                                        };
                                        _local_3++;
                                    };
                                };
                            };
                        };
                    };
                    _local_2++;
                };
            };
        }

        public function initHouseInventory(_arg_1:*):void
        {
            var _local_2:Array;
            var _local_3:int;
            (this.myAvatar.houseitems = ((_arg_1.items == null) ? [] : _arg_1.items));
            this.initEquippedItems(this.createItemPlacementArray(_arg_1.sHouseInfo));
            _local_2 = this.myAvatar.houseitems;
            _local_3 = 0;
            while (_local_3 < _local_2.length)
            {
                (_local_2[_local_3].iQty = int(_local_2[_local_3].iQty));
                (this.rootClass.world.invTree[_local_2[_local_3].ItemID] = _local_2[_local_3]);
                _local_3++;
            };
        }

        public function unequipHouseItem(_arg_1:int):void
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.myAvatar.houseitems.length)
            {
                if (this.myAvatar.houseitems[_local_2].ItemID == _arg_1)
                {
                    (this.myAvatar.houseitems[_local_2].bEquip = (this.myAvatar.houseitems[_local_2].bEquip - 1));
                };
                _local_2++;
            };
        }

        public function loadHouseItem(item:Object, x:int, y:int, f:int=0, m:int=100):void
        {
            if (((item.sLink == null) || (!(this.loaderD.hasDefinition(item.sLink)))))
            {
                this.arrHouseItemQueue.push({
                    "item":item,
                    "typ":"A",
                    "x":x,
                    "y":y,
                    "f":f,
                    "m":m
                });
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItem();
                };
                return;
            };
            try
            {
                this.attachHouseItem({
                    "item":item,
                    "x":x,
                    "y":y,
                    "f":f,
                    "m":m
                });
            }
            catch(err:Error)
            {
                arrHouseItemQueue.push({
                    "item":item,
                    "typ":"A",
                    "x":x,
                    "y":y,
                    "f":f,
                    "m":m
                });
                if (arrHouseItemQueue.length > 0)
                {
                    loadNextHouseItem();
                };
            };
        }

        public function loadNextHouseItem():void
        {
            this.ldr_House.load(new URLRequest(this.rootClass.vswf((this.rootClass.getFilePath() + this.arrHouseItemQueue[0].item.sFile))), this.loaderC);
            if (!this.ldr_House.hasEventListener(Event.COMPLETE))
            {
                this.ldr_House.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onHouseItemComplete);
                this.ldr_House.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onHouseItemError);
            };
        }

        public function onHouseItemError(_arg_1:IOErrorEvent):void
        {
            var _local_2:*;
            this.rootClass.debugMessage(_arg_1.text);
            _local_2 = this.arrHouseItemQueue[0];
            if (_local_2 == null)
            {
                return;
            };
            if (_local_2.typ == "A")
            {
                this.arrHouseItemQueue.splice(0, 1);
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItem();
                };
            }
            else
            {
                this.arrHouseItemQueue.splice(0, 1);
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItemB();
                };
            };
        }

        public function onHouseItemComplete(e:Event):void
        {
            var loaderEntry:* = undefined;
            loaderEntry = this.arrHouseItemQueue[0];
            if (loaderEntry == null)
            {
                return;
            };
            if (loaderEntry.typ == "A")
            {
                try
                {
                    this.attachHouseItem(loaderEntry);
                }
                catch(eAt:Error)
                {
                    trace(("[Load] ERR attachHouseItem: " + eAt.message));
                };
                this.arrHouseItemQueue.splice(0, 1);
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItem();
                };
            }
            else
            {
                this.rootClass.ui.mcPopup.mcHouseMenu.previewHouseItem(loaderEntry);
                this.arrHouseItemQueue.splice(0, 1);
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItemB();
                };
            };
        }

        public function loadHouseItemB(item:Object):void
        {
            var sPrevB:String;
            sPrevB = item.sLink;
            if (((item.sType == "House") && (!(item.sFile == null))))
            {
                (sPrevB = (item.sFile.substr(0, -4).substr((item.sFile.lastIndexOf("/") + 1)).split("-").join("_") + "_preview"));
            };
            if (((sPrevB == null) || (!(this.loaderD.hasDefinition(sPrevB)))))
            {
                (this.rootClass.ui.mcPopup.mcHouseMenu.preview.t2.visible = true);
                (this.rootClass.ui.mcPopup.mcHouseMenu.preview.cnt.visible = false);
                (this.rootClass.ui.mcPopup.mcHouseMenu.preview.bAdd.visible = false);
                this.arrHouseItemQueue.push({
                    "item":item,
                    "typ":"B"
                });
                if (this.arrHouseItemQueue.length > 0)
                {
                    this.loadNextHouseItemB();
                };
                return;
            };
            try
            {
                this.rootClass.ui.mcPopup.mcHouseMenu.previewHouseItem({"item":item});
            }
            catch(err:Error)
            {
                (rootClass.ui.mcPopup.mcHouseMenu.preview.t2.visible = true);
                (rootClass.ui.mcPopup.mcHouseMenu.preview.cnt.visible = false);
                (rootClass.ui.mcPopup.mcHouseMenu.preview.bAdd.visible = false);
                arrHouseItemQueue.push({
                    "item":item,
                    "typ":"B"
                });
                if (arrHouseItemQueue.length > 0)
                {
                    loadNextHouseItemB();
                };
            };
        }

        public function loadNextHouseItemB():void
        {
            var _local_1:Object;
            var _local_2:String;
            _local_1 = this.arrHouseItemQueue[0].item;
            _local_2 = _local_1.sFile;
            if (_local_1.sType == "House")
            {
                (_local_2 = (("maps/" + _local_1.sFile.substr(0, -4)) + "_preview.swf"));
            };
            this.ldr_House.load(new URLRequest(this.rootClass.vswf((this.rootClass.getFilePath() + _local_2))), this.loaderC);
            if (!this.ldr_House.hasEventListener(Event.COMPLETE))
            {
                this.ldr_House.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onHouseItemComplete);
                this.ldr_House.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onHouseItemError);
            };
        }

        public function playerInit():*
        {
            var roomList:* = undefined;
            var s:* = undefined;
            var userList:* = undefined;
            var i:* = undefined;
            var a:Array;
            trace(("[Avatar] playerInit: " + this.rootClass.sfc.myUserName));
            roomList = this.rootClass.sfc.getAllRooms();
            for (var _local_4:* in roomList)
            {
                s = _local_4;
                _local_4;
            };
            userList = this.rootClass.sfc.getRoom(this.curRoom).getUserList();
            a = [];
            var uid:int;
            for (_local_4 in userList)
            {
                i = _local_4;
                _local_4;
                a.push(userList[i].getId());
            };
            if (a.length > 0)
            {
                this.objectByIDArray(a);
            };
            (this.myAvatar = this.avatars[this.rootClass.sfc.myUserId]);
            if (this.myAvatar != null)
            {
                (this.myAvatar.isMyAvatar = true);
                if (this.myAvatar.pMC != null)
                {
                    this.myAvatar.pMC.disablePNameMouse();
                };
            };
            try
            {
                if (this.rootClass.flushPendingSelfInitData != null)
                {
                    this.rootClass.flushPendingSelfInitData();
                };
            }
            catch(e:Error)
            {
                trace(("[Avatar] ERR flushPendingSelfInitData: " + e.message));
            };
            (this.rootClass.sfcSocial = true);
        }

        public function objectByIDArray(a:Array):*
        {
            var i:int;
            var uid:int;
            var uo:* = undefined;
            var unm:String;
            var uoLeaf:Object;
            var strF:String;
            var b:Array;
            var selfIdx:int;
            trace((("[Avatar] objectByIDArray: " + a.length) + " uids"));
            b = [];
            i = 0;
            while (i < a.length)
            {
                (uid = a[i]);
                try
                {
                    (uoLeaf = this.getUoLeafById(uid));
                    if (uoLeaf != null)
                    {
                        (unm = uoLeaf.uoName);
                        (strF = String(uoLeaf.strFrame));
                        if (uid == this.rootClass.sfc.myUserId)
                        {
                            (strF = this.strFrame);
                        };
                        if (this.avatars[uid] == null)
                        {
                            (this.avatars[uid] = new Avatar(this.rootClass));
                            (this.avatars[uid].uid = uid);
                            (this.avatars[uid].pnm = unm);
                        };
                        (this.avatars[uid].dataLeaf = uoLeaf);
                        if (((this.avatars[uid].pMC == null) && (strF == this.strFrame)))
                        {
                            (this.avatars[uid].pMC = this.createAvatarMC(uid));
                            this.avatars[uid].showMC();
                            b.push(uid);
                        }
                        else
                        {
                            if (((!(this.avatars[uid].pMC == null)) && (strF == this.strFrame)))
                            {
                                (this.avatars[uid].pMC.visible = true);
                                this.avatars[uid].pMC.resumeHidden();
                                if (this.avatars[uid].petMC != null)
                                {
                                    (this.avatars[uid].petMC.visible = true);
                                    this.avatars[uid].petMC.resumeHidden();
                                };
                                if (this.avatars[uid].pMC.isLoaded)
                                {
                                    this.avatars[uid].pMC.gotoAndPlay("in2");
                                };
                                if (!this.rootClass.world.CHARS.contains(this.avatars[uid].pMC))
                                {
                                    this.avatars[uid].showMC();
                                };
                                if (uid != this.rootClass.sfc.myUserId)
                                {
                                    b.push(uid);
                                }
                                else
                                {
                                    if (((this.avatars[uid].items == null) || (this.avatars[uid].items.length < 1)))
                                    {
                                        b.push(uid);
                                    };
                                };
                            }
                            else
                            {
                                if (((!(this.avatars[uid].pMC == null)) && (!(strF == this.strFrame))))
                                {
                                    if (uid != this.rootClass.sfc.myUserId)
                                    {
                                        (this.avatars[uid].pMC.visible = false);
                                        this.avatars[uid].pMC.pauseHidden();
                                        if (this.avatars[uid].petMC != null)
                                        {
                                            (this.avatars[uid].petMC.visible = false);
                                            this.avatars[uid].petMC.pauseHidden();
                                        };
                                    };
                                };
                            };
                        };
                        this.updateUserDisplay(uid);
                    }
                    else
                    {
                        trace(("[Avatar] ERR objectByIDArray: no uoLeaf for uid " + uid));
                    };
                }
                catch(e:Error)
{
    trace(((("[Avatar] ERR objectByIDArray: uid " + uid) + " ") + e.message));
    trace(e.getStackTrace());

    if (((((uid == rootClass.sfc.myUserId) && (!(avatars[uid] == null))) && (!(avatars[uid].pMC == null))) && (b.indexOf(uid) < 0)))
    {
        b.push(uid);
    };
};
                i = (i + 1);
            };
            if (b.length > 0)
            {
                selfIdx = b.indexOf(this.rootClass.sfc.myUserId);
                if (selfIdx > -1)
                {
                    b.splice(selfIdx, 1);
                    this.getUserDataById(this.rootClass.sfc.myUserId);
                };
                if (b.length > 0)
                {
                    this.getUserDataByIds(b);
                };
            };
        }

        public function objectByID(_arg_1:Number):*
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            trace(("[Avatar] objectByID: uid " + _arg_1));
            _local_2 = this.getUoLeafById(_arg_1);
            if (_local_2 != null)
            {
                _local_3 = _local_2.uoName;
                _local_4 = String(_local_2.strFrame);
                if (_arg_1 == this.rootClass.sfc.myUserId)
                {
                    (_local_4 = this.strFrame);
                };
                if (this.avatars[_arg_1] == null)
                {
                    (this.avatars[_arg_1] = new Avatar(this.rootClass));
                    (this.avatars[_arg_1].uid = _arg_1);
                    (this.avatars[_arg_1].pnm = _local_3);
                };
                (this.avatars[_arg_1].dataLeaf = _local_2);
                if (((this.avatars[_arg_1].pMC == null) && (_local_4 == this.strFrame)))
                {
                    (this.avatars[_arg_1].pMC = this.createAvatarMC(_arg_1));
                    this.getUserDataById(_arg_1);
                };
                this.updateUserDisplay(_arg_1);
            };
        }

        public function createAvatarMC(_arg_1:Number):AvatarMC
        {
            var _local_2:AvatarMC;
            _local_2 = new AvatarMC();
            (_local_2.name = ("a" + _arg_1));
            (_local_2.x = -600);
            (_local_2.y = 0);
            (_local_2.pAV = this.avatars[_arg_1]);
            (_local_2.world = this);
            return (_local_2);
        }

        public function destroyAvatar(_arg_1:Number):*
        {
            var _local_2:*;
            var _local_3:*;
            if (this.avatars[_arg_1] != null)
            {
                if (!this.avatars[_arg_1].isMyAvatar)
                {
                    _local_2 = this.avatars[_arg_1];
                    try
                    {
                        _local_2.unloadPet();
                    }
                    catch(eDP:Error)
                    {
                    };
                    _local_3 = _local_2.pMC;
                    if (_local_3 != null)
                    {
                        try
                        {
                            _local_3.fClose();
                        }
                        catch(eDC:Error)
                        {
                        };
                        try
                        {
                            if (_local_3.parent != null)
                            {
                                _local_3.parent.removeChild(_local_3);
                            };
                        }
                        catch(eDR:Error)
                        {
                        };
                    };
                    try
                    {
                        _local_2.cleanup();
                    }
                    catch(eDL:Error)
                    {
                    };
                    delete this.avatars[_arg_1];
                };
            };
        }

        public function updateUserDisplay(_arg_1:Number):*
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            _local_2 = this.getMCByUserID(_arg_1);
            _local_3 = this.getUoLeafById(_arg_1);
            if (((_local_2 == null) || (_local_3 == null)))
            {
                return;
            };
            _local_4 = String(_local_3.strFrame);
            if (_arg_1 == this.rootClass.sfc.myUserId)
            {
                (_local_4 = this.strFrame);
            };
            if (_local_4 == this.strFrame)
            {
                (_local_2.mvts = Number(_local_3.mvts));
                (_local_2.mvtd = Number(_local_3.mvtd));
                (_local_2.px = int(_local_3.px));
                (_local_2.py = int(_local_3.py));
                (_local_2.tx = int(_local_3.tx));
                (_local_2.ty = int(_local_3.ty));
                (_local_2.sp = int(_local_3.sp));
                _local_5 = int(_local_3.intState);
                _local_6 = null;
                if (((("strPad" in _local_3) && (!(_local_3.strPad.toLowerCase() == "none"))) && (_local_3.strPad in this.map)))
                {
                    (_local_6 = this.map[_local_3.strPad]);
                };
                if (((!(_local_2.tx == 0)) || (!(_local_2.ty == 0))))
                {
                    if (this.bPvP)
                    {
                        (_local_2.mcChar.onMove = true);
                    }
                    else
                    {
                        if (!this.testTxTy(new Point(_local_2.tx, _local_2.ty), _local_2))
                        {
                            _local_7 = this.solveTxTy(new Point(_local_2.tx, _local_2.ty), _local_2);
                            if (_local_7 != null)
                            {
                                (_local_2.x = _local_7.x);
                                (_local_2.y = _local_7.y);
                            }
                            else
                            {
                                (_local_2.x = int((960 / 2)));
                                (_local_2.y = int((550 / 2)));
                            };
                        }
                        else
                        {
                            (_local_2.x = _local_2.tx);
                            (_local_2.y = _local_2.ty);
                        };
                    };
                }
                else
                {
                    if (this.bPvP)
                    {
                        _local_2.destroyWalkFrame();
                        _local_2.resetSyncVars();
                    };
                    if (_local_6 != null)
                    {
                        (_local_2.x = int(((_local_6.x + int((Math.random() * 10))) - 5)));
                        (_local_2.y = int(((_local_6.y + int((Math.random() * 10))) - 5)));
                    }
                    else
                    {
                        (_local_2.x = int((960 / 2)));
                        (_local_2.y = int((550 / 2)));
                    };
                };
                _local_2.scale(this.SCALE);
                if (_local_5)
                {
                    _local_2.mcChar.gotoAndStop("Idle");
                }
                else
                {
                    _local_2.mcChar.gotoAndStop("Dead");
                };
                if (this.showHPBar)
                {
                    _local_2.showHPBar();
                }
                else
                {
                    _local_2.hideHPBar();
                };
                if (_arg_1 == this.rootClass.sfc.myUserId)
                {
                    (this.bitWalk = true);
                    if (((!(this.myAvatar == null)) && (!(this.myAvatar.petMC == null))))
                    {
                        this.myAvatar.petPos();
                    };
                };
                if (((this.CELL_MODE == "normal") || (_arg_1 == this.rootClass.sfc.myUserId)))
                {
                    _local_2.pAV.showMC();
                }
                else
                {
                    _local_2.pAV.hideMC();
                };
                if ((((this.bPvP) && (!(_local_3.pvpTeam == null))) && (_local_3.pvpTeam > -1)))
                {
                    (_local_2.mcChar.pvpFlag.visible = true);
                    _local_2.mcChar.pvpFlag.gotoAndStop(new Array("a", "b", "c")[_local_3.pvpTeam]);
                }
                else
                {
                    (_local_2.mcChar.pvpFlag.visible = false);
                };
                if (!_local_2.isLoaded)
                {
                    if (((!(_local_2.currentLabel == "hold")) && (!(_local_2.currentLabel == "in1"))))
                    {
                        _local_2.gotoAndPlay("hold");
                    };
                }
                else
                {
                    if (_local_2.currentLabel != "in2")
                    {
                        _local_2.gotoAndPlay("in2");
                    };
                };
                if (_local_2.isLoaded)
                {
                    (_local_2.pAV.isMyAvatar = (_arg_1 == this.rootClass.sfc.myUserId));
                    _local_2.handleAfterAvatarLoad();
                };
            };
        }

        public function repairAvatars():void
        {
            var _local_1:Avatar;
            var _local_2:Boolean;
            this.rootClass.chatF.pushMsg("server", "Attempting to repair incomplete Avatars...", "SERVER", "", 0);
            _local_2 = false;
            for each (var _local_5:* in this.avatars)
            {
                _local_1 = _local_5;
                _local_5;
                if (!_local_1.pMC.isLoaded)
                {
                    (_local_2 = true);
                    if (_local_1.objData != null)
                    {
                        this.rootClass.chatF.pushMsg("server", (" > repairing " + _local_1.objData.strUsername), "SERVER", "", 0);
                        _local_1.initAvatar(_local_1.objData);
                    }
                    else
                    {
                        if (_local_1.pnm != null)
                        {
                            this.rootClass.chatF.pushMsg("warning", ((" *> Data load incomplete for " + _local_1.pnm) + ", repair cannot continue."), "SERVER", "", 0);
                        }
                        else
                        {
                            this.rootClass.chatF.pushMsg("warning", " *> Avatar instantiated but no data exists at all!", "SERVER", "", 0);
                        };
                    };
                };
            };
            if (!_local_2)
            {
                this.rootClass.chatF.pushMsg("server", " > No incomplete Avatars found!", "SERVER", "", 0);
            };
        }

        private function solveTxTy(_arg_1:Point, _arg_2:MovieClip):Point
        {
            var _local_3:int;
            var _local_4:int;
            var _local_5:int;
            var _local_6:Point;
            var _local_7:Point;
            var _local_8:Array;
            var _local_9:int;
            var _local_10:int;
            var _local_11:int;
            _local_3 = 20;
            _local_4 = int((960 / _local_3));
            _local_5 = int((550 / _local_3));
            _local_8 = [];
            _local_9 = 0;
            while (_local_9 <= _local_4)
            {
                _local_10 = 0;
                while (_local_10 <= _local_5)
                {
                    (_local_6 = new Point((_local_9 * _local_3), (_local_10 * _local_3)));
                    if (this.testTxTy(_local_6, _arg_2))
                    {
                        _local_8.push({
                            "x":_local_6.x,
                            "y":_local_6.y,
                            "d":Math.abs(Point.distance(_arg_1, _local_6))
                        });
                    };
                    _local_10++;
                };
                _local_9++;
            };
            if (_local_8.length)
            {
                _local_8.sortOn(["d"], [Array.NUMERIC]);
                (_local_7 = new Point(((_local_8[0].x + int((Math.random() * 10))) - 5), ((_local_8[0].y + int((Math.random() * 10))) - 5)));
                _local_11 = 0;
                while (((!(this.testTxTy(_local_7, _arg_2))) && (_local_11 < 100)))
                {
                    (_local_7 = new Point(((_local_8[0].x + int((Math.random() * 10))) - 5), ((_local_8[0].y + int((Math.random() * 10))) - 5)));
                    _local_11++;
                };
                return (_local_7);
            };
            return (null);
        }

        private function testTxTy(_arg_1:Point, _arg_2:MovieClip):Boolean
        {
            var _local_3:int;
            var _local_4:int;
            var _local_5:int;
            var _local_6:int;
            var _local_7:Rectangle;
            var _local_8:MovieClip;
            var _local_9:Boolean;
            var _local_10:int;
            _local_3 = _arg_2.shadow.width;
            _local_4 = _arg_2.shadow.height;
            _local_5 = int((_arg_1.x - (_local_3 / 2)));
            _local_6 = int((_arg_1.y - (_local_4 / 2)));
            _local_7 = new Rectangle(_local_5, _local_6, _local_3, _local_4);
            _local_8 = null;
            _local_9 = false;
            _local_10 = 0;
            while (_local_10 < this.arrSolid.length)
            {
                if (!(((this.arrSolid[_local_10] == null) || (this.arrSolid[_local_10].shadow == null)) || (this.arrSolid[_local_10].stage == null)))
                {
                    (_local_8 = MovieClip(this.arrSolid[_local_10].shadow));
                    (this._collisionRect.x = _local_8.x);
                    (this._collisionRect.y = _local_8.y);
                    (this._collisionRect.width = _local_8.width);
                    (this._collisionRect.height = _local_8.height);
                    if (this._collisionRect.intersects(_local_7))
                    {
                        return (false);
                    };
                    (_local_9 = true);
                };
                _local_10++;
            };
            return (_local_9);
        }

        public function updatePortrait(_arg_1:Avatar):*
        {
            var _local_2:Array;
            var _local_3:MovieClip;
            var _local_4:int;
            var _local_5:int;
            var _local_6:int;
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            _local_4 = 0;
            _local_5 = 0;
            if (_arg_1 != this.myAvatar)
            {
                (_local_2 = [this.rootClass.ui.mcPortraitTarget]);
            }
            else
            {
                if (_arg_1 == this.myAvatar.target)
                {
                    (_local_2 = [this.rootClass.ui.mcPortraitTarget, this.rootClass.ui.mcPortrait]);
                }
                else
                {
                    (_local_2 = [this.rootClass.ui.mcPortrait]);
                };
            };
            _local_4 = 0;
            while (_local_4 < _local_2.length)
            {
                _local_7 = {};
                (_local_3 = _local_2[_local_4]);
                (_local_3.strName.mouseEnabled = false);
                (_local_3.strClass.mouseEnabled = false);
                if (_arg_1.npcType == "monster")
                {
                    (_local_7 = this.monTree[_arg_1.objData.MonMapID]);
                    (_local_3.strName.text = _arg_1.objData.strMonName.toUpperCase());
                    (_local_3.strClass.text = ((_arg_1.objData.sRace != "None") ? _arg_1.objData.sRace : "Monster"));
                    if (("stars" in _local_3))
                    {
                        (_local_6 = int(Math.round((Math.pow((_arg_1.objData.intLevel * 1.3), 0.5) / 2))));
                        _local_5 = 1;
                        while (_local_5 < 6)
                        {
                            if (_local_5 <= _local_6)
                            {
                                (_local_3.stars.getChildByName(("s" + _local_5)).visible = true);
                            }
                            else
                            {
                                (_local_3.stars.getChildByName(("s" + _local_5)).visible = false);
                            };
                            _local_5++;
                        };
                    };
                };
                if (_arg_1.npcType == "player")
                {
                    (_local_7 = this.uoTree[_arg_1.pnm]);
                    (_local_3.strName.text = _arg_1.objData.strUsername.toUpperCase());
                    (_local_3.strClass.text = ((_arg_1.objData.strClassName + ", Rank ") + _arg_1.objData.iRank));
                    if (("stars" in _local_3))
                    {
                        _local_5 = 1;
                        while (_local_5 < 6)
                        {
                            (_local_3.stars.getChildByName(("s" + _local_5)).visible = false);
                            _local_5++;
                        };
                    };
                };
                if (((_arg_1.npcType == "monster") || (_arg_1.npcType == "player")))
                {
                    (_local_3.strLevel.text = _arg_1.objData.intLevel);
                    _local_8 = 0;
                    _local_9 = 0;
                    _local_10 = null;
                    (_local_8 = _local_7.intHP);
                    (_local_9 = _local_7.intHPMax);
                    (_local_10 = _local_3.HP);
                    if (_local_7.intHP >= 0)
                    {
                        (_local_10.strIntHP.text = String(_local_7.intHP));
                    }
                    else
                    {
                        (_local_10.strIntHP.text = "X");
                    };
                    if (_local_7.intSG > 0)
                    {
                        (_local_10.strIntHP.text = ((String(_local_7.intHP) + " +") + String(_local_7.intSG)));
                    };
                    if (_local_8 < 0)
                    {
                        (_local_8 = 0);
                    };
                    if (_local_8 > _local_9)
                    {
                        (_local_8 = _local_9);
                    };
                    (_local_10.intHPbar.x = Math.min(-(_local_10.intHPbar.width * (1 - (_local_8 / _local_9))), 0));
                    (_local_8 = _local_7.intMP);
                    (_local_9 = _local_7.intMPMax);
                    (_local_10 = _local_3.MP);
                    if (_local_7.intMP >= 0)
                    {
                        (_local_10.strIntMP.text = String(_local_7.intMP));
                    }
                    else
                    {
                        (_local_10.strIntMP.text = "X");
                    };
                    if (_local_8 < 0)
                    {
                        (_local_8 = 0);
                    };
                    if (_local_8 > _local_9)
                    {
                        (_local_8 = _local_9);
                    };
                    (_local_10.intMPbar.x = Math.min(-(_local_10.intMPbar.width * (1 - (_local_8 / _local_9))), 0));
                    if (((_arg_1.isMyAvatar) && (_local_3.SP)))
                    {
                        (_local_8 = _local_7.intSP);
                        (_local_9 = 100);
                        (_local_10 = _local_3.SP);
                        if (_local_7.intSP >= 0)
                        {
                            (_local_10.strIntSP.text = String(_local_7.intSP));
                        }
                        else
                        {
                            (_local_10.strIntSP.text = "100");
                        };
                        if (_local_8 < 0)
                        {
                            (_local_8 = 0);
                        };
                        if (_local_8 > _local_9)
                        {
                            (_local_8 = _local_9);
                        };
                        (_local_10.intSPbar.x = Math.min(-(_local_10.intSPbar.width * (1 - (_local_8 / _local_9))), 0));
                    };
                };
                _local_4++;
            };
        }

        public function getAvatarByUserID(_arg_1:int):Avatar
        {
            var _local_2:String;
            _local_2 = String(_arg_1);
            if ((_local_2 in this.avatars))
            {
                return (this.avatars[_local_2]);
            };
            return (null);
        }

        public function getAvatarByUserName(_arg_1:String):Avatar
        {
            var _local_2:String;
            for (var _local_5:* in this.avatars)
            {
                _local_2 = _local_5;
                _local_5;
                if ((((!(this.avatars[_local_2] == null)) && (!(this.avatars[_local_2].pnm == null))) && (this.avatars[_local_2].pnm.toLowerCase() == _arg_1.toLowerCase())))
                {
                    return (this.avatars[_local_2]);
                };
            };
            return (null);
        }

        public function getMCByUserName(_arg_1:*):AvatarMC
        {
            var _local_2:String;
            for (var _local_5:* in this.avatars)
            {
                _local_2 = _local_5;
                _local_5;
                if ((((!(this.avatars[_local_2] == null)) && (!(this.avatars[_local_2].pnm == null))) && (this.avatars[_local_2].pnm.toLowerCase() == _arg_1.toLowerCase())))
                {
                    if (this.avatars[_local_2].pMC != null)
                    {
                        return (this.avatars[_local_2].pMC);
                    };
                };
            };
            return (null);
        }

        public function getMCByUserID(_arg_1:*):AvatarMC
        {
            if (((!(this.avatars[_arg_1] == undefined)) && (!(this.avatars[_arg_1].pMC == null))))
            {
                return (this.avatars[_arg_1].pMC);
            };
            return (null);
        }

        public function getUserByName(_arg_1:*):*
        {
            var _local_2:Array;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            _local_2 = this.rootClass.sfc.getAllRooms();
            for (var _local_9:* in _local_2)
            {
                _local_3 = _local_9;
                _local_9;
                _local_4 = _local_2[_local_3];
                for (var _local_11:* in _local_4.getUserList())
                {
                    _local_5 = _local_11;
                    _local_11;
                    _local_6 = _local_4.getUserList()[_local_5];
                    if (String(_local_6.getName()) == _arg_1)
                    {
                        return (_local_6);
                    };
                };
            };
            return (null);
        }

        public function getUserById(_arg_1:Number):*
        {
            return (this.rootClass.sfc.getRoom(this.curRoom).getUser(Number(_arg_1)));
        }

        public function getUoLeafById(_arg_1:*):Object
        {
            var _local_2:Object;
            for each (var _local_5:* in this.uoTree)
            {
                _local_2 = _local_5;
                _local_5;
                if (_local_2.entID == _arg_1)
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function getUoLeafByName(_arg_1:String):Object
        {
            var _local_2:Object;
            (_arg_1 = _arg_1.toLowerCase());
            for each (var _local_5:* in this.uoTree)
            {
                _local_2 = _local_5;
                _local_5;
                if (_local_2.uoName == _arg_1)
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function getUserDataById(_arg_1:*):*
        {
            trace(("[Avatar] getUserDataById: uid " + _arg_1));
            this.rootClass.sfc.sendXtMessage("zm", "retrieveUserData", [_arg_1], "str", this.curRoom);
        }

        public function getUserDataByIds(_arg_1:Array):*
        {
            trace((("[Avatar] getUserDataByIds: " + _arg_1.length) + " uids"));
            this.rootClass.sfc.sendXtMessage("zm", "retrieveUserDatas", _arg_1, "str", this.curRoom);
        }

        public function getUsersByCell(_arg_1:String):Array
        {
            var _local_2:Array;
            var _local_3:String;
            _local_2 = [];
            for (var _local_6:* in this.avatars)
            {
                _local_3 = _local_6;
                _local_6;
                if (this.avatars[_local_3].dataLeaf.strFrame == _arg_1)
                {
                    _local_2.push(this.avatars[_local_3]);
                };
            };
            return (_local_2);
        }

        public function getAllAvatarsInCell():Array
        {
            var _local_1:Array;
            _local_1 = [];
            (_local_1 = this.getMonstersByCell(this.myAvatar.dataLeaf.strFrame));
            (_local_1 = _local_1.concat(this.getUsersByCell(this.myAvatar.dataLeaf.strFrame)));
            return (_local_1);
        }

        private function lookAtValue(_arg_1:String, _arg_2:int):Number
        {
            return (parseInt(_arg_1.charAt(_arg_2), 36));
        }

        private function updateValue(_arg_1:*, _arg_2:int, _arg_3:Number):String
        {
            var _local_4:String;
            if (((_arg_3 >= 0) && (_arg_3 < 10)))
            {
                (_local_4 = String(_arg_3));
            }
            else
            {
                if (((_arg_3 >= 10) && (_arg_3 < 36)))
                {
                    (_local_4 = String.fromCharCode((_arg_3 + 55)));
                }
                else
                {
                    (_local_4 = "0");
                };
            };
            return (this.rootClass.strSetCharAt(_arg_1, _arg_2, _local_4));
        }

        public function getQuestValue(_arg_1:Number):Number
        {
            var _local_2:int;
            var _local_3:String;
            if (((!(this.myAvatar == null)) && (!(this.myAvatar.objData == null))))
            {
                _local_2 = int((_arg_1 / 100));
                _local_3 = ((_local_2 > 0) ? ("strQuests" + (_local_2 + 1)) : "strQuests");
                if (this.myAvatar.objData[_local_3] == null)
                {
                    return (-1);
                };
                return (this.lookAtValue(this.myAvatar.objData[_local_3], (_arg_1 - (_local_2 * 100))));
            };
            return (-1);
        }

        public function setQuestValue(_arg_1:Number, _arg_2:Number):void
        {
            var _local_3:int;
            var _local_4:String;
            _local_3 = int((_arg_1 / 100));
            _local_4 = ((_local_3 > 0) ? ("strQuests" + (_local_3 + 1)) : "strQuests");
            if ((_local_4 in this.myAvatar.objData))
            {
                (this.myAvatar.objData[_local_4] = this.updateValue(this.myAvatar.objData[_local_4], (_arg_1 - (_local_3 * 100)), _arg_2));
            };
        }

        public function sendUpdateQuestRequest(_arg_1:Number, _arg_2:Number):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "updateQuest", [_arg_1, _arg_2], "str", this.curRoom);
        }

        public function setHomeTownCurrent():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "setHomeTown", [], "str", this.curRoom);
            (this.myAvatar.objData.strHomeTown = this.myAvatar.objData.strMapName);
        }

        public function setHomeTown(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "setHomeTown", [_arg_1], "str", this.curRoom);
            (this.myAvatar.objData.strHomeTown = _arg_1);
        }

        private function isHouseOrRegularFull(_arg_1:Object):Boolean
        {
            if (InvCat.isHouse(_arg_1))
            {
                return (this.myAvatar.houseitems.length >= this.myAvatar.objData.iHouseSlots);
            };
            return (((this.rootClass.ui.mcPopup.currentLabel == "Bank") && (InvCat.isFullFor(this.myAvatar.items, _arg_1, this.myAvatar.objData.iBagSlots))) || ((this.rootClass.ui.mcPopup.currentLabel == "HouseBank") && (this.myAvatar.houseitems.length >= this.myAvatar.objData.iHouseSlots)));
        }

        public function sendBankFromInvRequest(_arg_1:Object):*
        {
            var _local_2:ModalMC;
            var _local_3:Object;
            if (InvCat.isClass(_arg_1))
            {
                (_local_2 = new ModalMC());
                (_local_3 = {});
                (_local_3.strBody = "Classes cannot be banked.");
                (_local_3.params = {});
                (_local_3.glow = "red,medium");
                (_local_3.btns = "mono");
                this.rootClass.ui.ModalStack.addChild(_local_2);
                _local_2.init(_local_3);
            }
            else
            {
                if (_arg_1.bEquip)
                {
                    (_local_2 = new ModalMC());
                    (_local_3 = {});
                    (_local_3.strBody = "You must unequip the item before storing it in the bank!");
                    (_local_3.params = {});
                    (_local_3.glow = "red,medium");
                    (_local_3.btns = "mono");
                    this.rootClass.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                }
                else
                {
                    if (((_arg_1.bCoins == 0) && (this.myAvatar.iBankCount >= this.myAvatar.objData.iBankSlots)))
                    {
                        (_local_2 = new ModalMC());
                        (_local_3 = {});
                        (_local_3.strBody = "You have exceeded your maximum bank storage for non-AC items!");
                        (_local_3.params = {});
                        (_local_3.glow = "red,medium");
                        (_local_3.btns = "mono");
                        this.rootClass.ui.ModalStack.addChild(_local_2);
                        _local_2.init(_local_3);
                    }
                    else
                    {
                        this.rootClass.sfc.sendXtMessage("zm", "bankFromInv", [_arg_1.ItemID, _arg_1.CharItemID], "str", this.curRoom);
                    };
                };
            };
        }

        public function sendBankToInvRequest(_arg_1:Object):*
        {
            var _local_2:*;
            var _local_3:*;
            if (this.isHouseOrRegularFull(_arg_1))
            {
                _local_2 = new ModalMC();
                _local_3 = {};
                (_local_3.strBody = ((InvCat.isMisc(_arg_1)) ? (("Your misc inventory is full! (" + this.myAvatar.objData.iBagSlots) + " max)") : "You have exceeded your maximum inventory storage!"));
                (_local_3.params = {});
                (_local_3.glow = "red,medium");
                (_local_3.btns = "mono");
                this.rootClass.ui.ModalStack.addChild(_local_2);
                _local_2.init(_local_3);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "bankToInv", [_arg_1.ItemID, _arg_1.CharItemID], "str", this.curRoom);
            };
        }

        public function sendBankSwapInvRequest(_arg_1:Object, _arg_2:Object):*
        {
            var _local_3:ModalMC;
            var _local_4:Object;
            if (InvCat.isClass(_arg_2))
            {
                (_local_3 = new ModalMC());
                (_local_4 = {});
                (_local_4.strBody = "Classes cannot be banked.");
                (_local_4.params = {});
                (_local_4.glow = "red,medium");
                (_local_4.btns = "mono");
                this.rootClass.ui.ModalStack.addChild(_local_3);
                _local_3.init(_local_4);
            }
            else
            {
                if (_arg_2.bEquip)
                {
                    (_local_3 = new ModalMC());
                    (_local_4 = {});
                    (_local_4.strBody = "You must unequip the item before storing it in the bank!");
                    (_local_4.params = {});
                    (_local_4.glow = "red,medium");
                    (_local_4.btns = "mono");
                    this.rootClass.ui.ModalStack.addChild(_local_3);
                    _local_3.init(_local_4);
                }
                else
                {
                    if ((((_arg_2.bCoins == 0) && (_arg_1.bCoins == 1)) && (this.myAvatar.iBankCount >= this.myAvatar.objData.iBankSlots)))
                    {
                        (_local_3 = new ModalMC());
                        (_local_4 = {});
                        (_local_4.strBody = "You have exceeded your maximum bank storage for non-AC items!");
                        (_local_4.params = {});
                        (_local_4.glow = "red,medium");
                        (_local_4.btns = "mono");
                        this.rootClass.ui.ModalStack.addChild(_local_3);
                        _local_3.init(_local_4);
                    }
                    else
                    {
                        if ((((InvCat.isMisc(_arg_1)) && (!(InvCat.isMisc(_arg_2)))) && (InvCat.isFullFor(this.myAvatar.items, _arg_1, this.myAvatar.objData.iBagSlots))))
                        {
                            (_local_3 = new ModalMC());
                            (_local_4 = {});
                            (_local_4.strBody = (("Your misc inventory is full! (" + this.myAvatar.objData.iBagSlots) + " max)"));
                            (_local_4.params = {});
                            (_local_4.glow = "red,medium");
                            (_local_4.btns = "mono");
                            this.rootClass.ui.ModalStack.addChild(_local_3);
                            _local_3.init(_local_4);
                        }
                        else
                        {
                            if ((((InvCat.isBag(_arg_1)) && (!(InvCat.isBag(_arg_2)))) && (InvCat.countBag(this.myAvatar.items) >= this.myAvatar.objData.iBagSlots)))
                            {
                                (_local_3 = new ModalMC());
                                (_local_4 = {});
                                (_local_4.strBody = "You have exceeded your maximum inventory storage!");
                                (_local_4.params = {});
                                (_local_4.glow = "red,medium");
                                (_local_4.btns = "mono");
                                this.rootClass.ui.ModalStack.addChild(_local_3);
                                _local_3.init(_local_4);
                            }
                            else
                            {
                                this.rootClass.sfc.sendXtMessage("zm", "bankSwapInv", [_arg_2.ItemID, _arg_2.CharItemID, _arg_1.ItemID, _arg_1.CharItemID], "str", this.curRoom);
                            };
                        };
                    };
                };
            };
        }

        public function getInventory(_arg_1:*):*
        {
            this.rootClass.sfc.sendXtMessage("zm", "retrieveInventory", [_arg_1], "str", this.curRoom);
        }

        public function sendChangeColorRequest(_arg_1:int, _arg_2:int, _arg_3:int, _arg_4:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "changeColor", [_arg_1, _arg_2, _arg_3, _arg_4, this.hairshopinfo.HairShopID], "str", this.curRoom);
        }

        public function sendChangeArmorColorRequest(_arg_1:int, _arg_2:int, _arg_3:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "changeArmorColor", [_arg_1, _arg_2, _arg_3], "str", this.curRoom);
        }

        public function sendLoadBankRequest(_arg_1:Array=null):void
        {
            if (_arg_1[0] == "*")
            {
                (_arg_1 = ["All"]);
            };
            this.bankinfo.addRequestedTypes(_arg_1);
            this.rootClass.sfc.sendXtMessage("zm", "loadBank", _arg_1, "str", this.curRoom);
        }

        public function sendReloadShopRequest(_arg_1:int):void
        {
            if ((((!(this.shopinfo == null)) && (this.shopinfo.ShopID == _arg_1)) && (!(this.shopinfo.bLimited == null))))
            {
                this.rootClass.sfc.sendXtMessage("zm", "reloadShop", [_arg_1], "str", this.curRoom);
            };
        }

        public function sendLoadShopRequest(_arg_1:int):void
        {
            if (((this.shopinfo == null) || ((!(this.shopinfo.ShopID == _arg_1)) || (this.shopinfo.bLimited))))
            {
                if (this.coolDown("loadShop"))
                {
                    this.rootClass.menuClose();
                    this.rootClass.sfc.sendXtMessage("zm", "loadShop", [_arg_1], "str", this.curRoom);
                };
            }
            else
            {
                this.rootClass.menuClose();
                if (this.shopinfo.bHouse == 1)
                {
                    this.rootClass.ui.mcPopup.fOpen("Shop");
                }
                else
                {
                    if (this.rootClass.isMergeShop(this.shopinfo))
                    {
                        this.rootClass.ui.mcPopup.fOpen("MergeShop");
                    }
                    else
                    {
                        this.rootClass.ui.mcPopup.fOpen("Shop");
                    };
                };
            };
        }

        public function sendLoadHairShopRequest(_arg_1:int):void
        {
            if (((this.hairshopinfo == null) || (!(this.hairshopinfo.HairShopID == _arg_1))))
            {
                this.rootClass.sfc.sendXtMessage("zm", "loadHairShop", [_arg_1], "str", this.curRoom);
            }
            else
            {
                this.rootClass.openCharacterCustomize();
            };
        }

        public function sendLoadEnhShopRequest(_arg_1:int):void
        {
            var _local_2:ModalMC;
            var _local_3:Object;
            _local_2 = new ModalMC();
            _local_3 = {};
            (_local_3.strBody = "Old enhancement shops are disabled on the PTR.  Please visit Battleon for the new shops.");
            (_local_3.params = {});
            (_local_3.btns = "mono");
            this.rootClass.ui.ModalStack.addChild(_local_2);
            _local_2.init(_local_3);
        }

        public function sendEnhItemRequest(_arg_1:Object):void
        {
            (this.enhItem = _arg_1);
            this.rootClass.sfc.sendXtMessage("zm", "enhanceItem", [_arg_1.ItemID, _arg_1.EnhID, this.enhShopID], "str", this.curRoom);
        }

        public function sendEnhItemRequestShop(_arg_1:Array, _arg_2:Object):void
        {
            var _local_3:*;
            var _local_4:*;
            if (this.pendBusy("enhanceItemShop"))
            {
                return;
            };
            if (this.coolDown("buyItem"))
            {
                (this.enhItem = _arg_1);
                if (this.myAvatar.objData.intGold < (_arg_2.iCost * _arg_1.length))
                {
                    this.rootClass.MsgBox.notify("Insufficient Funds!");
                    return;
                };
                _local_3 = new ModalMC();
                _local_4 = {};
                (_local_4.params = {
                    "item":_arg_1,
                    "enh":_arg_2
                });
                (_local_4.strBody = (((("Are you sure you want to enhance " + _arg_1.length) + " item(s) for ") + this.rootClass.strNumWithCommas((_arg_2.iCost * _arg_1.length))) + " gold?"));
                (_local_4.callback = this.confirmSendEnhItemRequestShop);
                (_local_4.glow = "white,medium");
                (_local_4.greedy = true);
                this.rootClass.ui.ModalStack.addChild(_local_3);
                _local_3.init(_local_4);
            };
        }

        public function confirmSendEnhItemRequestShop(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                if (this.pendBusy("enhanceItemShop"))
                {
                    return;
                };
                this.rootClass.sfc.sendXtMessage("zm", "enhanceItemShop", [_arg_1.item, _arg_1.enh.ItemID, this.shopinfo.ShopID], "str", this.curRoom);
                this.pendSet("enhanceItemShop");
            };
        }

        public function sendEnhItemRequestLocal(_arg_1:Array, _arg_2:Object):void
        {
            if (this.pendBusy("enhanceItemLocal"))
            {
                return;
            };
            if (this.coolDown("buyItem"))
            {
                (this.enhItem = _arg_1);
                this.rootClass.sfc.sendXtMessage("zm", "enhanceItemLocal", [_arg_1[0], _arg_2.ItemID], "str", this.curRoom);
                this.pendSet("enhanceItemLocal");
            };
        }

        public function sendBuyItemRequest(_arg_1:Object):void
        {
            if (this.pendBusy("buyItem"))
            {
                return;
            };
            if (this.coolDown("buyItem"))
            {
                if (((_arg_1.bStaff == 1) && (Number(_arg_1.bStaffAccess) != 1)))
                {
                    this.rootClass.MsgBox.notify("Test Item: Cannot be purchased yet!");
                }
                else
                {
                    if (((!(this.shopinfo.sField == "")) && (!(this.getAchievement(this.shopinfo.sField, this.shopinfo.iIndex) == 1))))
                    {
                        this.rootClass.MsgBox.notify("Item Locked: Special requirement not met.");
                    }
                    else
                    {
                        if (((_arg_1.bUpg == 1) && (!(this.myAvatar.isUpgraded()))))
                        {
                            this.rootClass.showUpgradeWindow();
                        }
                        else
                        {
                            if (((_arg_1.FactionID > 1) && (this.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep)))
                            {
                                this.rootClass.MsgBox.notify("Item Locked: Reputation Requirement not met.");
                            }
                            else
                            {
                                if (!this.rootClass.validateArmor(_arg_1))
                                {
                                    this.rootClass.MsgBox.notify("Item Locked: Class Requirement not met.");
                                }
                                else
                                {
                                    if (((_arg_1.iQSindex >= 0) && (this.getQuestValue(_arg_1.iQSindex) < int(_arg_1.iQSvalue))))
                                    {
                                        this.rootClass.MsgBox.notify("Item Locked: Quest Requirement not met.");
                                    }
                                    else
                                    {
                                        if (((InvCat.isToken(_arg_1)) && (InvCat.tokenHave(_arg_1, this) < InvCat.tokenNeed(_arg_1, ((Number(_arg_1.iQty)) || (1))))))
                                        {
                                            this.rootClass.MsgBox.notify((((("You need " + InvCat.tokenNeed(_arg_1, ((Number(_arg_1.iQty)) || (1)))) + " x ") + InvCat.tokenName(_arg_1, this)) + "."));
                                        }
                                        else
                                        {
                                            if ((((this.myAvatar.isItemInInventory(_arg_1.ItemID)) || (this.myAvatar.isItemInBank(_arg_1.ItemID))) && (this.myAvatar.isItemStackMaxed(_arg_1.ItemID))))
                                            {
                                                this.rootClass.MsgBox.notify((("You cannot have more than " + _arg_1.iStk) + " of that item!"));
                                            }
                                            else
                                            {
                                                if (((_arg_1.bCoins == 0) && (_arg_1.iCost > this.myAvatar.objData.intGold)))
                                                {
                                                    this.rootClass.MsgBox.notify("Insufficient Funds!");
                                                }
                                                else
                                                {
                                                    if (((_arg_1.bCoins == 1) && (_arg_1.iCost > this.myAvatar.objData.intCoins)))
                                                    {
                                                        this.rootClass.MsgBox.notify("Insufficient Funds!");
                                                    }
                                                    else
                                                    {
                                                        if (((!(this.rootClass.isHouseItem(_arg_1))) && (InvCat.isFullFor(this.myAvatar.items, _arg_1, this.myAvatar.objData.iBagSlots, InvCat.freedBy(this.myAvatar.items, _arg_1, int(_arg_1.iQty))))))
                                                        {
                                                            this.rootClass.MsgBox.notify(InvCat.fullMsg(_arg_1));
                                                        }
                                                        else
                                                        {
                                                            if (((this.rootClass.isHouseItem(_arg_1)) && (this.myAvatar.houseitems.length >= this.myAvatar.objData.iHouseSlots)))
                                                            {
                                                                this.rootClass.MsgBox.notify("Inventory Full!");
                                                            }
                                                            else
                                                            {
                                                                if (((this.shopBuyItem == null) || (!(this.shopBuyItem.ShopItemID == _arg_1.ShopItemID))))
                                                                {
                                                                    (this.shopBuyItem = _arg_1);
                                                                };
                                                                this.rootClass.sfc.sendXtMessage("zm", "buyItem", [this.shopBuyItem.ItemID, this.shopinfo.ShopID, this.shopBuyItem.ShopItemID], "str", this.curRoom);
                                                                this.pendSet("buyItem");
                                                            };
                                                        };
                                                    };
                                                };
                                            };
                                        };
                                    };
                                };
                            };
                        };
                    };
                };
            };
        }

        public function sendBuyItemRequestWithQuantity(_arg_1:Object):*
        {
            var _local_2:int;
            if (_arg_1.accept)
            {
                if (this.pendBusy("buyItem"))
                {
                    return;
                };
                if (InvCat.isQuestLocked(_arg_1.iSel, this))
                {
                    this.rootClass.MsgBox.notify("Item Locked: Quest Requirement not met.");
                    return;
                };
                if (InvCat.isToken(_arg_1.iSel))
                {
                    _local_2 = InvCat.tokenNeed(_arg_1.iSel, _arg_1.iQty);
                    if (InvCat.tokenHave(_arg_1.iSel, this) < _local_2)
                    {
                        this.rootClass.MsgBox.notify((((("You need " + _local_2) + " x ") + InvCat.tokenName(_arg_1.iSel, this)) + "."));
                        return;
                    };
                };
                (this.shopBuyItem = _arg_1.iSel);
                this.rootClass.sfc.sendXtMessage("zm", "buyItem", [_arg_1.iSel.ItemID, this.shopinfo.ShopID, _arg_1.iSel.ShopItemID, _arg_1.iQty], "str", this.curRoom);
                this.pendSet("buyItem");
            };
        }

        public function maximumShopBuys(_arg_1:Object):int
        {
            var _local_2:*;
            var _local_3:Number;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            var _local_9:Number;
            if (_arg_1 == null)
            {
                return (0);
            };
            _local_2 = this.myAvatar.getItemByID(_arg_1.ItemID);
            if (_arg_1.sES == "ar")
            {
                return (1);
            };
            _local_3 = ((_local_2 != null) ? (_arg_1.iStk - _local_2.iQty) : _arg_1.iStk);
            if (_local_3 < 1)
            {
                return (0);
            };
            if (_arg_1.iCost > 0)
            {
                _local_4 = ((_arg_1.bCoins == 1) ? Math.floor((this.myAvatar.objData.intCoins / _arg_1.iCost)) : Math.floor((this.myAvatar.objData.intGold / _arg_1.iCost)));
                (_local_3 = Math.min(_local_4, _local_3));
            };
            if (_arg_1.turnin != null)
            {
                _local_5 = 0;
                while (_local_5 < _arg_1.turnin.length)
                {
                    _local_6 = _arg_1.turnin[_local_5];
                    _local_7 = this.myAvatar.getItemByID(_local_6.ItemID);
                    if (_local_7 == null)
                    {
                        return (0);
                    };
                    _local_8 = Math.floor((_local_7.iQty / _local_6.iQty));
                    if (_local_8 == 0)
                    {
                        return (0);
                    };
                    (_local_3 = Math.min(_local_3, _local_8));
                    _local_5++;
                };
                (_local_3 = (_local_3 * _arg_1.iQty));
            };
            if (InvCat.isToken(_arg_1))
            {
                _local_9 = Math.floor((InvCat.tokenHave(_arg_1, this) / Number(_arg_1.TokQty)));
                (_local_3 = Math.min(_local_3, (_local_9 * _arg_1.iQty)));
            };
            (_local_3 = Math.min(_local_3, 100000));
            (_local_3 = Math.min(_local_3, ((_local_2 != null) ? (_arg_1.iStk - _local_2.iQty) : _arg_1.iStk)));
            return (_local_3);
        }

        public function sendSellItemRequest(_arg_1:Object):void
        {
            if (this.pendBusy("sellItem"))
            {
                return;
            };
            if (this.coolDown("sellItem"))
            {
                this.rootClass.sfc.sendXtMessage("zm", "sellItem", [_arg_1.ItemID, _arg_1.iQty, _arg_1.CharItemID], "str", this.curRoom);
                this.pendSet("sellItem");
            };
        }

        public function sendSellItemRequestWithQuantity(_arg_1:Object):*
        {
            if (_arg_1.accept)
            {
                if (this.pendBusy("sellItem"))
                {
                    return;
                };
                if (this.coolDown("sellItem"))
                {
                    this.rootClass.sfc.sendXtMessage("zm", "sellItem", [_arg_1.iSel.ItemID, _arg_1.iQty, _arg_1.iSel.CharItemID], "str", this.curRoom);
                    this.pendSet("sellItem");
                };
            };
        }

        public function maximumShopSells(_arg_1:Object):int
        {
            var _local_2:*;
            if (_arg_1.sES == "ar")
            {
                return (1);
            };
            _local_2 = this.myAvatar.getItemByID(_arg_1.ItemID);
            return ((_local_2 == null) ? 0 : _local_2.iQty);
        }

        public function sendRemoveItemRequest(_arg_1:Object, _arg_2:int=1):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            if (_arg_2 == 1)
            {
                this.rootClass.sfc.sendXtMessage("zm", "removeItem", [_arg_1.ItemID, _arg_1.CharItemID], "str", this.curRoom);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "removeItem", [_arg_1.ItemID, _arg_1.CharItemID, _arg_2], "str", this.curRoom);
            };
        }

        public function sendRemoveTempItemRequest(_arg_1:int, _arg_2:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "removeTempItem", [_arg_1, _arg_2], "str", this.curRoom);
            this.myAvatar.removeTempItem(_arg_1, _arg_2);
        }

        public function sendEquipItemRequest(_arg_1:Object):Boolean
        {
            var _local_2:Boolean;
            _local_2 = true;
            if (((!(_arg_1 == null)) && (!(this.myAvatar.isItemEquipped(_arg_1.ItemID)))))
            {
                if (this.coolDown("equipItem"))
                {
                    this.rootClass.sfc.sendXtMessage("zm", "equipItem", [_arg_1.ItemID], "str", this.curRoom);
                }
                else
                {
                    (_local_2 = false);
                };
            }
            else
            {
                (_local_2 = false);
            };
            return (_local_2);
        }

        public function sendForceEquipRequest(_arg_1:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "forceEquipItem", [_arg_1], "str", this.curRoom);
        }

        public function sendUnequipItemRequest(_arg_1:Object):void
        {
            if (((!(_arg_1 == null)) && (this.myAvatar.isItemEquipped(_arg_1.ItemID))))
            {
                if (this.coolDown("unequipItem"))
                {
                    this.rootClass.sfc.sendXtMessage("zm", "unequipItem", [_arg_1.ItemID], "str", this.curRoom);
                };
            };
        }

        public function sendChangeClassRequest(_arg_1:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "changeClass", [_arg_1], "str", this.curRoom);
        }

        public function selfMute(_arg_1:int=1):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "cmd", ["mute", _arg_1, this.myAvatar.objData.strUsername.toLowerCase()], "str", this.rootClass.world.curRoom);
        }

        public function equipUseableItem(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_3:int;
            var _local_4:Object;
            _local_3 = 0;
            _local_3 = 0;
            while (_local_3 < this.actions.active.length)
            {
                if (((this.actions.active[_local_3]) && (this.actions.active[_local_3].ref == "i1")))
                {
                    (_local_2 = this.actions.active[_local_3]);
                };
                _local_3++;
            };
            (_local_2.sArg1 = String(_arg_1.ItemID));
            (_local_2.sArg2 = String(_arg_1.sDesc));
            this.rootClass.updateIcons(this.getActIcons(_local_2), [_arg_1.sFile], _arg_1);
            this.rootClass.updateActionObjIcon(_local_2);
            _local_3 = 0;
            while (_local_3 < this.myAvatar.items.length)
            {
                (_local_4 = this.myAvatar.items[_local_3]);
                if (((_local_4.sType.toLowerCase() == "item") && (!(_local_4.sLink.toLowerCase() == "none"))))
                {
                    if (_local_4.ItemID == _arg_1.ItemID)
                    {
                        (_local_4.bEquip = 1);
                        (this.lockdownPots = true);
                        (this.lockdownPotsTS = new Date().getTime());
                        this.rootClass.sfc.sendXtMessage("zm", "geia", [_local_4.sLink, _local_4.sMeta, _arg_1.ItemID], "str", this.rootClass.world.curRoom);
                    }
                    else
                    {
                        (_local_4.bEquip = 0);
                    };
                };
                _local_3++;
            };
            if (this.rootClass.ui.mcPopup.mcInventory != null)
            {
                this.rootClass.ui.mcPopup.mcInventory.mcItemList.refreshList();
                this.rootClass.ui.mcPopup.mcInventory.refreshDetail();
            };
        }

        public function unequipUseableItem(_arg_1:Object=null):void
        {
            var _local_2:Object;
            var _local_3:Object;
            var _local_4:int;
            _local_4 = 0;
            _local_4 = 0;
            while (_local_4 < this.actions.active.length)
            {
                if (((this.actions.active[_local_4]) && (this.actions.active[_local_4].ref == "i1")))
                {
                    (_local_2 = this.actions.active[_local_4]);
                };
                _local_4++;
            };
            (_local_2.sArg1 = "");
            (_local_2.sArg2 = "");
            this.rootClass.updateIcons(this.getActIcons(_local_2), ["icu1"], null);
            if (_arg_1 == null)
            {
                _local_4 = 0;
                while (_local_4 < this.myAvatar.items.length)
                {
                    (_local_3 = this.myAvatar.items[_local_4]);
                    if (String(_local_3.ItemID) == _local_2.sArg1)
                    {
                        (_arg_1 = _local_3);
                    };
                    _local_4++;
                };
            };
            (_arg_1.bEquip = 0);
            if (this.rootClass.ui.mcPopup.mcInventory != null)
            {
                this.rootClass.ui.mcPopup.mcInventory.mcItemList.refreshList();
                this.rootClass.ui.mcPopup.mcInventory.refreshDetail();
            };
        }

        public function tryUseItem(_arg_1:Object):void
        {
            if (_arg_1.sType.toLowerCase() == "clientuse")
            {
                switch (_arg_1.sLink)
                {
                };
            }
            else
            {
                if (_arg_1.sType.toLowerCase() == "serveruse")
                {
                    this.sendUseItemRequest(_arg_1);
                };
            };
        }

        public function sendUseItemRequest(_arg_1:Object):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", ["+", _arg_1.ItemID], "str", -1);
        }

        public function sendUseItemArrayRequest(_arg_1:Array):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", _arg_1, "str", -1);
        }

        public function bankHasRequested(_arg_1:Array):Boolean
        {
            return (this.bankinfo.hasRequested(_arg_1));
        }

        public function addItemsToBank(_arg_1:Array):void
        {
            this.bankinfo.addItemsToBank(_arg_1);
        }

        public function toggleBank():void
        {
            if (this.myAvatar.bank == null)
            {
                this.rootClass.getBank();
            };
            if (!this.uiLock)
            {
                if (this.rootClass.ui.mcPopup.currentLabel == "Bank")
                {
                    MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcBank")).fClose();
                }
                else
                {
                    this.rootClass.ui.mcPopup.fOpen("Bank");
                };
            };
        }

        public function toggleHouseBank():void
        {
            if (this.rootClass.ui.mcPopup.currentLabel != "Bank")
            {
                (this.bankOpenHouse = true);
            };
            this.toggleBank();
        }

        public function sendReport(_arg_1:Array):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "cmd", _arg_1, "str", this.rootClass.world.curRoom);
        }

        public function sendWhoRequest():void
        {
            if (this.coolDown("who"))
            {
                this.rootClass.sfc.sendXtMessage("zm", "cmd", ["who"], "str", this.curRoom);
            };
        }

        public function sendRewardReferralRequest(_arg_1:*):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "rewardReferral", [], "str", this.curRoom);
        }

        public function sendGetAdDataRequest():void
        {
            if (this.rootClass.world.myAvatar.objData.iDailyAds < this.rootClass.world.myAvatar.objData.iDailyAdCap)
            {
                this.rootClass.sfc.sendXtMessage("zm", "getAdData", [], "str", this.curRoom);
            };
        }

        public function sendGetAdRewardRequest():void
        {
            if (this.rootClass.world.myAvatar.objData.iDailyAds < this.rootClass.world.myAvatar.objData.iDailyAdCap)
            {
                this.rootClass.sfc.sendXtMessage("zm", "getAdReward", [], "str", this.curRoom);
            };
        }

        public function sendWarVarsRequest():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "loadWarVars", [], "str", this.curRoom);
        }

        public function loadQuestStringData():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "loadQuestStringData", [], "str", this.curRoom);
        }

        public function buyBagSlots(_arg_1:int):void
        {
            if (this.pendBusy("buyBagSlots"))
            {
                return;
            };
            this.rootClass.sfc.sendXtMessage("zm", "buyBagSlots", [_arg_1], "str", this.curRoom);
            this.pendSet("buyBagSlots");
        }

        public function buyBankSlots(_arg_1:int):void
        {
            if (this.pendBusy("buyBankSlots"))
            {
                return;
            };
            this.rootClass.sfc.sendXtMessage("zm", "buyBankSlots", [_arg_1], "str", this.curRoom);
            this.pendSet("buyBankSlots");
        }

        public function buyHouseSlots(_arg_1:int):void
        {
            if (this.pendBusy("buyHouseSlots"))
            {
                return;
            };
            this.rootClass.sfc.sendXtMessage("zm", "buyHouseSlots", [_arg_1], "str", this.curRoom);
            this.pendSet("buyHouseSlots");
        }

        public function sendLoadFriendsListRequest():*
        {
            this.rootClass.sfc.sendXtMessage("zm", "loadFriendsList", [], "str", this.curRoom);
        }

        public function sendLoadFactionRequest():*
        {
            this.rootClass.sfc.sendXtMessage("zm", "loadFactions", [], "str", this.curRoom);
        }

        public function initAchievements():void
        {
            var _local_2:* = this.myAvatar.objData;
            with (_local_2)
            {
                (ip0 = uint(ip0));
                (ia0 = uint(ia0));
                (ia1 = uint(ia1));
                (id0 = uint(id0));
                (id1 = uint(id1));
                (id2 = uint(id2));
                (im0 = uint(im0));
                (iq0 = uint(iq0));
            };
        }

        public function getAchievement(_arg_1:String, _arg_2:int):int
        {
            var _local_3:*;
            if (((_arg_2 < 0) || (_arg_2 > 31)))
            {
                return (-1);
            };
            _local_3 = this.myAvatar.objData[_arg_1];
            if (_local_3 == null)
            {
                return (-1);
            };
            return (((_local_3 & Math.pow(2, _arg_2)) == 0) ? 0 : 1);
        }

        public function setAchievement(_arg_1:String, _arg_2:int, _arg_3:int=1):void
        {
            var _local_4:*;
            _local_4 = ["ia0", "iq0"];
            if (((((_local_4.indexOf(_arg_1) >= 0) && (_arg_2 >= 0)) && (_arg_2 < 32)) && (!(this.getAchievement(_arg_1, _arg_2) == _arg_3))))
            {
                this.rootClass.sfc.sendXtMessage("zm", "setAchievement", [_arg_1, _arg_2, _arg_3], "str", this.curRoom);
            };
        }

        public function updateAchievement(_arg_1:String, _arg_2:int, _arg_3:int):void
        {
            if (_arg_3 == 0)
            {
                (this.myAvatar.objData[_arg_1] = (this.myAvatar.objData[_arg_1] & (~(Math.pow(2, _arg_2)))));
            }
            else
            {
                if (_arg_3 == 1)
                {
                    (this.myAvatar.objData[_arg_1] = (this.myAvatar.objData[_arg_1] | Math.pow(2, _arg_2)));
                };
            };
            this.rootClass.readIA1Preferences();
        }

        public function showFriendsList():void
        {
            var _local_1:*;
            var _local_2:*;
            if ((((!(this.myAvatar.friends == null)) && (this.myAvatar.friendsLoaded)) && (((new Date().getTime() - this.myAvatar.friendsLoaded) / 1000) < 30)))
            {
                _local_1 = {};
                (_local_1.typ = "userListFriends");
                for each (var _local_5:* in this.myAvatar.friends)
                {
                    _local_2 = _local_5;
                    _local_5;
                    (_local_2.bOffline = ((_local_2.sServer == this.rootClass.objServerInfo.sName) ? 0 : ((_local_2.sServer == "Offline") ? 2 : 1)));
                };
                this.myAvatar.friends.sortOn("sName", Array.CASEINSENSITIVE);
                this.myAvatar.friends.sortOn(["bOffline", "sServer", "sName"], [Array.NUMERIC, Array.CASEINSENSITIVE, Array.CASEINSENSITIVE]);
                (_local_1.ul = this.myAvatar.friends);
                this.rootClass.ui.mcOFrame.fOpenWith(_local_1);
            }
            else
            {
                (this.myAvatar.friendsLoaded = new Date().getTime());
                this.rootClass.sfc.sendXtMessage("zm", "getfriendlist", [], "str", -1);
            };
        }

        public function showGuildList():void
        {
            if (this.myAvatar.objData.guild != null)
            {
                this.rootClass.ui.mcPopup.fOpen("GuildPanelNew");
            }
            else
            {
                this.rootClass.MsgBox.notify("You need to create or join a guild first.");
            };
        }

        public function showIgnoreList():void
        {
            var _local_1:Object;
            if (((!(this.rootClass.chatF.ignoreList.data.users == null)) && (this.rootClass.chatF.ignoreList.data.users.length > 0)))
            {
                _local_1 = {};
                (_local_1.typ = "userListIgnore");
                this.rootClass.ui.mcOFrame.fOpenWith(_local_1);
            }
            else
            {
                this.rootClass.chatF.pushMsg("warning", "Your ignore list is empty.", "SERVER", "", 0);
            };
        }

        public function isModerator(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "isModerator", [_arg_1], "str", -1);
        }

        public function toggleName(_arg_1:*, _arg_2:String):*
        {
            if (_arg_2 == "on")
            {
                (this.getMCByUserID(_arg_1).pname.visible = true);
            };
            if (_arg_2 == "off")
            {
                (this.getMCByUserID(_arg_1).pname.visible = false);
            };
        }

        public function toggleHPBar():void
        {
            var _local_1:String;
            var _local_2:MovieClip;
            var _local_3:Avatar;
            (this.showHPBar = (!(this.showHPBar)));
            for (var _local_6:* in this.avatars)
            {
                _local_1 = _local_6;
                _local_6;
                (_local_3 = this.avatars[_local_1]);
                if (_local_3.pMC != null)
                {
                    (_local_2 = _local_3.pMC);
                    if (this.showHPBar)
                    {
                        _local_2.showHPBar();
                    }
                    else
                    {
                        _local_2.hideHPBar();
                    };
                };
            };
        }

        public function resPlayer():*
        {
            this.afkPostpone();
            this.rootClass.sfc.sendXtMessage("zm", "resPlayerTimed", [this.rootClass.sfc.myUserId], "str", this.curRoom);
        }

        public function showResCounter():*
        {
            var _local_1:*;
            _local_1 = MovieClip(this.rootClass.ui.mcRes);
            if (_local_1.currentLabel == "in")
            {
                return;
            };
            _local_1.gotoAndPlay("in");
            (_local_1.resC = 10);
            if (_local_1.resTimer == null)
            {
                (_local_1.resTimer = new Timer(1000));
                _local_1.resTimer.addEventListener("timer", this.resTimer);
            }
            else
            {
                _local_1.resTimer.reset();
            };
            _local_1.resTimer.start();
        }

        public function resTimer(_arg_1:TimerEvent):*
        {
            var _local_2:*;
            _local_2 = MovieClip(this.rootClass.ui.mcRes);
            _local_2.resC--;
            if (_local_2.resC > 0)
            {
                (_local_2.mcTomb.ti.text = ("0" + _local_2.resC));
            }
            else
            {
                (_local_2.mcTomb.ti.text = "00");
                _arg_1.target.reset();
                (_local_2.visible = false);
                _local_2.gotoAndStop(1);
                this.resPlayer();
            };
        }

        public function danceRequest(_arg_1:*):*
        {
            var _local_2:*;
            if (_arg_1.accept)
            {
                this.rootClass.chatF.submitMsg(_arg_1.emote1, "emote", this.rootClass.sfc.myUserName);
            }
            else
            {
                _local_2 = {};
                (_local_2.typ = "danceDenied");
                (_local_2.cell = this.strFrame);
                this.rootClass.sfc.sendObjectToGroup(_local_2, [_arg_1.sender.getId()], this.curRoom);
            };
        }

        public function rest():void
        {
            if (this.myAvatar.dataLeaf.intState != 1)
            {
                return;
            };
            if (!this.restTimer.running)
            {
                this.rootClass.sfc.sendXtMessage("zm", "restRequest", [""], "str", 1);
                this.myAvatar.pMC.mcChar.gotoAndPlay("Rest");
                this.rootClass.sfc.sendXtMessage("zm", "emotea", ["rest"], "str", 1);
                this.restStart();
            };
        }

        public function restStart():*
        {
            this.afkPostpone();
            this.restTimer.reset();
            this.restTimer.start();
        }

        public function restRequest(_arg_1:TimerEvent):*
        {
            var _local_2:*;
            _local_2 = this.getUoLeafById(this.myAvatar.uid);
            if ((((((!(_local_2.intHP == _local_2.intHPMax)) || (!(_local_2.intMP == _local_2.intMPMax))) || (!(_local_2.intSP == 100))) && (this.myAvatar.pMC.mcChar.currentLabel == "Rest")) && (_local_2.intState == 1)))
            {
                if (this.coolDown("rest"))
                {
                    this.restTimer.reset();
                }
                else
                {
                    this.restStart();
                };
            }
            else
            {
                this.restTimer.reset();
            };
        }

        public function afkToggle():void
        {
            var _local_1:*;
            _local_1 = this.uoTree[this.rootClass.sfc.myUserName];
            if (_local_1 != null)
            {
                this.rootClass.sfc.sendXtMessage("zm", "afk", [(!(_local_1.afk))], "str", 1);
            };
        }

        public function afkTimerHandler(_arg_1:Event):void
        {
            var _local_2:*;
            _local_2 = this.uoTree[this.rootClass.sfc.myUserName];
            if (_local_2 != null)
            {
                this.rootClass.sfc.sendXtMessage("zm", "afk", [true], "str", 1);
            };
        }

        public function afkPostpone():void
        {
            var _local_1:*;
            var _local_2:*;
            _local_1 = new Date().getTime();
            _local_2 = this.uoTree[this.rootClass.sfc.myUserName];
            if ((((!(_local_2 == null)) && (_local_2.afk)) && ((_local_2.afkts == null) || (_local_1 > (_local_2.afkts + 500)))))
            {
                this.rootClass.sfc.sendXtMessage("zm", "afk", [false], "str", 1);
                (_local_2.afkts = _local_1);
            };
        }

        public function hideAllPets(_arg_1:Boolean=true):void
        {
            var _local_2:*;
            for (var _local_5:* in this.avatars)
            {
                _local_2 = _local_5;
                _local_5;
                if (!((!(_arg_1)) && (this.avatars[_local_2] == this.myAvatar)))
                {
                    if (this.avatars[_local_2] != null)
                    {
                        this.avatars[_local_2].unloadPet();
                    };
                };
            };
        }

        public function showAllPets(_arg_1:Boolean=true):void
        {
            var _local_2:*;
            var _local_3:Object;
            var _local_4:*;
            for (var _local_7:* in this.avatars)
            {
                _local_2 = _local_7;
                _local_7;
                if (!((!(_arg_1)) && (this.avatars[_local_2] == this.myAvatar)))
                {
                    _local_3 = this.getUoLeafById(_local_2);
                    _local_4 = String(_local_3.strFrame);
                    if (_local_4 == this.strFrame)
                    {
                        this.avatars[_local_2].loadPet();
                    };
                };
            };
        }

        public function updateMonsters():*
        {
            var i:int;
            if (this.monmap != null)
            {
                i = 0;
                while (i < this.monmap.length)
                {
                    if (this.monmap[i].strFrame == this.strFrame)
                    {
                        try
                        {
                            this.updateMonster(this.monmap[i]);
                        }
                        catch(eUM:Error)
                        {
                            trace(("[Combat] ERR updateMonsters: " + eUM.message));
                        };
                    };
                    i = (i + 1);
                };
            };
        }

        public function updateMonster(_arg_1:Object):void
        {
            var _local_3:*;
            var _local_4:*;
            var _local_2:* = this.getMonsterDefinition(_arg_1.MonID);
            _local_3 = this.getMonster(_arg_1.MonMapID);
            if (((_local_3 == null) || (_local_3.pMC == null)))
            {
                trace(("[Combat] ERR updateMonster: monster pad missing MonMapID " + _arg_1.MonMapID));
                return;
            };
            (_local_3.objData.intMPMax = int(_local_3.objData.intMPMax));
            (_local_3.objData.intHPMax = int(_local_3.objData.intHPMax));
            _local_4 = this.monTree[_arg_1.MonMapID];
            if (_local_4 == null)
            {
                trace(("[Combat] ERR updateMonster: no monTree leaf for MonMapID " + _arg_1.MonMapID));
                return;
            };
            if (((!(_local_4.MonID == _local_3.objData.MonID)) || (_local_4.intState == 0)))
            {
                (_local_3.pMC.visible = false);
            };
            if (((((!(this.myAvatar == null)) && (!(this.myAvatar.pMC == null))) && (_local_3.pMC.x < this.myAvatar.pMC.x)) && (_local_4.intState == 1)))
            {
                _local_3.pMC.turn("right");
            }
            else
            {
                if (_local_4.intState == 1)
                {
                    _local_3.pMC.turn("left");
                };
            };
            _local_3.pMC.updateNamePlate();
        }

        public function createMonsterMC(monPad:MovieClip, MonID:int, randomName:Boolean=false, force:Boolean=false):MonsterMC
        {
            var mondef:* = undefined;
            var isCharMon:Boolean;
            var monMC:MonsterMC;
            var rand:int;
            var AssetClass:Class;
            mondef = this.getMonsterDefinition(MonID);
            if (mondef == null)
            {
                return (null);
            };
            isCharMon = (((Number(this.objExtra["bChar"]) == 1) && (!(this.myAvatar == null))) && (!(this.myAvatar.objData == null)));
            if ((((!(force)) && (!(isCharMon))) && (this.getClass(mondef.strLinkage) == null)))
            {
                return (null);
            };
            if (((((randomName) && (this.chaosNames.length > 0)) && (!(this.myAvatar == null))) && (!(this.myAvatar.objData == null))))
            {
                rand = int(Math.round((Math.random() * (this.chaosNames.length - 1))));
                if (this.chaosNames[rand] != this.rootClass.world.myAvatar.objData.strUsername)
                {
                    (monMC = new MonsterMC(this.chaosNames[rand]));
                }
                else
                {
                    (rand = ((rand == 0) ? ((this.chaosNames.length > 1) ? 1 : 0) : (rand - 1)));
                    (monMC = new MonsterMC(this.chaosNames[rand]));
                };
            }
            else
            {
                if ((((Number(this.objExtra["bChar"]) == 1) && (!(this.myAvatar == null))) && (!(this.myAvatar.objData == null))))
                {
                    (monMC = new MonsterMC(this.myAvatar.objData.strUsername));
                }
                else
                {
                    (monMC = new MonsterMC(mondef.strMonName));
                };
            };
            this.CHARS.addChild(monMC);
            (monMC.x = monPad.x);
            (monMC.y = monPad.y);
            (monMC.ox = monMC.x);
            (monMC.oy = monMC.y);
            try
            {
                if ((((Number(this.objExtra["bChar"]) == 1) && (!(this.myAvatar == null))) && (!(this.myAvatar.objData == null))))
                {
                    monMC.removeChildAt(1);
                    monMC.addChildAt((new dummyMC() as MovieClip), 1);
                    this.copyAvatarMC((monMC.getChildAt(1) as MovieClip));
                }
                else
                {
                    AssetClass = this.getClass(mondef.strLinkage);
                    if (AssetClass != null)
                    {
                        monMC.removeChildAt(1);
                        monMC.addChildAt(new (AssetClass)(), 1);
                    };
                };
                (monMC.mouseEnabled = false);
                (monMC.bubble.mouseEnabled = (monMC.bubble.mouseChildren = false));
                monMC.init();
                if (("strDir" in monPad))
                {
                    if (monPad.strDir.toLowerCase() == "static")
                    {
                        (monMC.isStatic = true);
                    };
                };
                if (("noMove" in monPad))
                {
                    (monMC.noMove = monPad.noMove);
                };
                if (this.rootClass.litePreference.data.bFreezeMons)
                {
                    (monMC.noMove = true);
                };
                if (this.rootClass.litePreference.data.bMonsType)
                {
                    (monMC.pname.typ.text = (("< " + mondef.sRace) + " >"));
                    (monMC.pname.typ.visible = (!(mondef.sRace == "None")));
                }
                else
                {
                    (monMC.pname.typ.visible = false);
                };
                if (this.rootClass.litePreference.data.bComicSans)
                {
                    this.rootClass.applyComicSansPname(monMC.pname, true);
                };
            }
            catch(eMk:Error)
            {
                trace(((("[Load] ERR createMonsterMC " + mondef.strLinkage) + ": ") + eMk.message));
                try
                {
                    monMC.fClose();
                }
                catch(eMk2:Error)
                {
                };
                try
                {
                    if (monMC.parent != null)
                    {
                        monMC.parent.removeChild(monMC);
                    };
                }
                catch(eMk3:Error)
                {
                };
                return (null);
            };
            return (monMC);
        }

        public function retrieveMonData():*
        {
            this.rootClass.sfc.sendXtMessage("zm", "retrieveMonData", [], "str", 1);
        }

        private function getMonID(_arg_1:int):int
        {
            var _local_2:String;
            var _local_3:*;
            for (var _local_6:* in this.monTree)
            {
                _local_2 = _local_6;
                _local_6;
                _local_3 = this.monTree[_local_2];
                if (_local_3.MonMapID == _arg_1)
                {
                    return (_local_3.MonID);
                };
            };
            return (-1);
        }

        private function getMonsterDefinition(_arg_1:int):Object
        {
            if (this.mondefMap[_arg_1] != null)
            {
                return (this.mondefMap[_arg_1]);
            };
            return (null);
        }

        public function getMonster(_arg_1:int):Avatar
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.monsters.length)
            {
                if ((((this.monsters[_local_2].objData.MonMapID == _arg_1) && (!(this.monTree[_arg_1] == null))) && (this.monsters[_local_2].objData.MonID == this.monTree[_arg_1].MonID)))
                {
                    return (this.monsters[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getMonsters(_arg_1:int):Array
        {
            var _local_2:Array;
            var _local_3:int;
            _local_2 = [];
            _local_3 = 0;
            while (_local_3 < this.monsters.length)
            {
                if (this.monsters[_local_3].objData.MonMapID == _arg_1)
                {
                    _local_2.push(this.monsters[_local_3]);
                };
                _local_3++;
            };
            if (_local_2.length > 0)
            {
                return (_local_2);
            };
            return (null);
        }

        public function getMonsterCluster(_arg_1:int):Array
        {
            var _local_2:*;
            var _local_3:int;
            _local_2 = [];
            _local_3 = 0;
            while (_local_3 < this.monsters.length)
            {
                if (this.monsters[_local_3].objData.MonMapID == _arg_1)
                {
                    _local_2.push(this.monsters[_local_3]);
                };
                _local_3++;
            };
            return (_local_2);
        }

        public function getMonstersByCell(_arg_1:String):Array
        {
            var _local_2:Array;
            var _local_3:int;
            _local_2 = [];
            _local_3 = 0;
            while (_local_3 < this.monsters.length)
            {
                if (((!(this.monsters[_local_3].dataLeaf == null)) && (this.monsters[_local_3].dataLeaf.strFrame == _arg_1)))
                {
                    _local_2.push(this.monsters[_local_3]);
                };
                _local_3++;
            };
            return (_local_2);
        }

        public function initMonsters(_arg_1:Array, _arg_2:Array):*
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_5:int;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            _local_3 = 0;
            this.monLoadGen++;
            (this.monLoadsSettled = 0);
            (this.monLoadsExpected = 0);
            if (((!(_arg_1 == null)) && (!(_arg_2 == null))))
            {
                (this.monswf = []);
                (this.monsters = new Vector.<Avatar>());
                _local_4 = null;
                _local_3 = 0;
                while (_local_3 < _arg_2.length)
                {
                    _local_5 = 0;
                    while (_local_5 < _arg_1.length)
                    {
                        if (_arg_2[_local_3].MonID == _arg_1[_local_5].MonID)
                        {
                            (_local_4 = _arg_1[_local_5]);
                        };
                        _local_5++;
                    };
                    this.monsters.push(new Avatar(this.rootClass));
                    _local_6 = this.monsters[(this.monsters.length - 1)];
                    (_local_6.npcType = "monster");
                    if (_local_6.objData == null)
                    {
                        (_local_6.objData = {});
                    };
                    for (var _local_11:* in _local_4)
                    {
                        _local_7 = _local_11;
                        _local_11;
                        (_local_6.objData[_local_7] = _local_4[_local_7]);
                    };
                    for (_local_11 in _arg_2[_local_3])
                    {
                        _local_7 = _local_11;
                        _local_11;
                        (_local_6.objData[_local_7] = _arg_2[_local_3][_local_7]);
                    };
                    _local_8 = this.monTree[String(_local_6.objData.MonMapID)];
                    (_local_8.strFrame = String(_local_6.objData.strFrame));
                    if (_local_8.MonID == _local_6.objData.MonID)
                    {
                        (_local_6.dataLeaf = this.monTree[_local_6.objData.MonMapID]);
                    }
                    else
                    {
                        (_local_6.dataLeaf = null);
                    };
                    _local_3++;
                };
                (this.monLoadsExpected = _arg_1.length);
                _local_3 = 0;
                while (_local_3 < _arg_1.length)
                {
                    trace(("[Load] initMonsters: queue " + _arg_1[_local_3].strMonFileName));
                    this.queueLoad({
                        "strFile":((this.rootClass.getFilePath() + "mon/") + _arg_1[_local_3].strMonFileName),
                        "callBackA":this.monLoadCB(this.monLoadGen, this.onMonLoadComplete),
                        "callBackB":this.monLoadCB(this.monLoadGen, this.onMonLoadError)
                    });
                    _local_3++;
                };
            };
            if (((this.monLoadsExpected == 0) || (this.canStreamMonsters())))
            {
                this.enterMap();
            };
        }

        private function canStreamMonsters():Boolean
        {
            return ((!(this.strMapName == "trickortreat")) && (!(this.strMapName == "caroling")));
        }

        private function monLoadCB(gen:int, fn:Function):Function
        {
            return (function (_arg_1:*):void
            {
                if (gen != monLoadGen)
                {
                    return;
                };
                fn(_arg_1);
            });
        }

        private function onMonLoadComplete(event:Event):*
        {
            try
            {
                this.monswf.push(MovieClip(Loader(event.target.loader).content));
            }
            catch(e:Error)
            {
                rootClass.debugMessage("monster swf content invalid");
            };
            this.monLoadSettled();
        }

        private function onMonLoadError(_arg_1:*):void
        {
            this.rootClass.debugMessage("monster swf failed to load");
            this.monLoadSettled();
        }

        private function monLoadSettled():void
        {
            this.monLoadsSettled++;
            if (!this.mapEntered)
            {
                if (this.monLoadsSettled >= this.monLoadsExpected)
                {
                    this.enterMap();
                };
                return;
            };
            this.placeMissingCellMonsters((this.monLoadsSettled >= this.monLoadsExpected));
        }

        private function placeMissingCellMonsters(force:Boolean=false):void
        {
            var monName:Boolean;
            var placed:Boolean;
            var i:int;
            var child:MovieClip;
            var Mons:Array;
            var Mon:Avatar;
            if (((this.map == null) || (!(this.mapEntered))))
            {
                return;
            };
            if (!this.canStreamMonsters())
            {
                return;
            };
            if (((this.intBlankWait >= 0) || ((!(this.cHandle == null)) && (this.cHandle.isPending()))))
            {
                return;
            };
            monName = (Number(this.objExtra["bMonName"]) == 1);
            placed = false;
            i = 0;
            while (i < this.map.numChildren)
            {
                child = (this.map.getChildAt(i) as MovieClip);
                if (!((child == null) || (!(child.isMonster))))
                {
                    Mons = this.getMonsters(child.MonMapID);
                    for each (var _local_5:* in Mons)
                    {
                        Mon = _local_5;
                        _local_5;
                        if (!((Mon == null) || (!(Mon.pMC == null))))
                        {
                            try
                            {
                                (Mon.pMC = this.createMonsterMC(child, Mon.objData.MonID, monName, force));
                                if (Mon.pMC == null) continue;
                                (placed = true);
                                Mon.pMC.scale(this.SCALE);
                                (Mon.pMC.pAV = Mon);
                                Mon.pMC.setData();
                                if (Mon.dataLeaf == null)
                                {
                                    this.TRASH.addChild(Mon.pMC);
                                }
                                else
                                {
                                    if (this.rootClass.litePreference.data.bMonsType)
                                    {
                                        (Mon.pMC.pname.typ.text = (("< " + Mon.pMC.pAV.objData.sRace) + " >"));
                                        (Mon.pMC.pname.typ.visible = (!(Mon.pMC.pAV.objData.sRace == "None")));
                                    }
                                    else
                                    {
                                        (Mon.pMC.pname.typ.visible = false);
                                    };
                                };
                            }
                            catch(ePM:Error)
                            {
                                trace(("[Load] ERR placeMissingCellMonsters: " + ePM.message));
                            };
                        };
                    };
                };
                i = (i + 1);
            };
            if (placed)
            {
                this.updateMonsters();
            };
        }

        public function toggleMonsters():*
        {
            var _local_1:DisplayObject;
            var _local_2:int;
            (this.rootClass.ui.monsterIcon.redX.visible = this.showMonsters);
            (this.showMonsters = (!(this.showMonsters)));
            _local_2 = 0;
            while (_local_2 < this.CHARS.numChildren)
            {
                (_local_1 = this.CHARS.getChildAt(_local_2));
                if (((_local_1.hasOwnProperty("isMonster")) && (MovieClip(_local_1).isMonster)))
                {
                    MovieClip(_local_1).setVisible();
                };
                _local_2++;
            };
        }

        public function setTarget(_arg_1:*):*
        {
            if (((this.strMapName == "caroling") && (this.CarolingMonsterKillCount >= 5)))
            {
                if (((!(_arg_1 == null)) && (!(_arg_1.npcType == "player"))))
                {
                    return;
                };
            };
            if (((((!(this.myAvatar == null)) && (!(_arg_1 == null))) && (_arg_1.npcType == "player")) && (_arg_1.isMyAvatar)))
            {
                if (this.rootClass.litePreference.data.bUntargetSelf)
                {
                    return;
                };
            };
            if (((!(this.myAvatar == null)) && (!(this.myAvatar.target == _arg_1))))
            {
                if (this.myAvatar.target != null)
                {
                    if (this.myAvatar.target.npcType == "monster")
                    {
                        if ((((this.bPvP) && (!(this.myAvatar.target.dataLeaf.react == null))) && (this.myAvatar.target.dataLeaf.react[this.myAvatar.dataLeaf.pvpTeam] == 1)))
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtPCT, "-");
                        }
                        else
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtMCT, "-");
                        };
                    };
                    if (this.myAvatar.target.npcType == "player")
                    {
                        if (((this.bPvP) && (!(this.myAvatar.target.dataLeaf.pvpTeam == this.myAvatar.dataLeaf.pvpTeam))))
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtMCT, "-");
                        }
                        else
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtPCT, "-");
                        };
                    };
                };
                if (_arg_1 != null)
                {
                    if (((!(this.bPvP)) && (_arg_1.npcType == "player")))
                    {
                        if (this.autoActionTimer != null)
                        {
                            this.cancelAutoAttack();
                        };
                    };
                    (this.myAvatar.target = _arg_1);
                    if (this.myAvatar.target.npcType == "monster")
                    {
                        if ((((this.bPvP) && (!(this.myAvatar.target.dataLeaf.react == null))) && (this.myAvatar.target.dataLeaf.react[this.myAvatar.dataLeaf.pvpTeam] == 1)))
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtPCT, "+");
                        }
                        else
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtMCT, "+");
                        };
                    };
                    if (this.myAvatar.target.npcType == "player")
                    {
                        if (((this.bPvP) && (!(this.myAvatar.target.dataLeaf.pvpTeam == this.myAvatar.dataLeaf.pvpTeam))))
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtMCT, "+");
                        }
                        else
                        {
                            this.myAvatar.target.pMC.modulateColor(this.avtPCT, "+");
                        };
                    };
                    this.rootClass.showPortraitTarget(_arg_1);
                }
                else
                {
                    this.rootClass.hidePortraitTarget();
                    if (this.myAvatar.dataLeaf.intState > 0)
                    {
                        this.exitCombat();
                    };
                    (this.myAvatar.target = null);
                };
            };
        }

        public function cancelTarget():void
        {
            if (((!(this.autoActionTimer == null)) && (this.autoActionTimer.running)))
            {
                this.cancelAutoAttack();
                if ((((!(this.myAvatar == null)) && (!(this.myAvatar.pMC == null))) && (!(this.myAvatar.pMC.mcChar == null))))
                {
                    this.myAvatar.pMC.mcChar.gotoAndStop("Idle");
                };
                return;
            };
            if (((!(this.myAvatar == null)) && (!(this.myAvatar.target == null))))
            {
                this.setTarget(null);
                return;
            };
        }

        public function approachTarget():*
        {
            var _local_1:Boolean;
            var _local_2:Object;
            var _local_3:Object;
            var _local_4:Object;
            var _local_5:Boolean;
            var _local_6:Point;
            var _local_7:Point;
            var _local_8:Number;
            var _local_9:Number;
            var _local_10:int;
            var _local_11:int;
            var _local_12:int;
            var _local_13:int;
            var _local_14:int;
            var _local_15:int;
            var _local_16:String;
            var _local_17:*;
            var _local_18:*;
            var _local_19:*;
            var _local_20:int;
            var _local_21:int;
            var _local_22:Array;
            var _local_23:Array;
            _local_1 = true;
            _local_2 = this.uoTree[this.rootClass.sfc.myUserName];
            _local_4 = this.getAutoAttack();
            if (this.myAvatar.target != null)
            {
                if (this.myAvatar.target.npcType == "monster")
                {
                    (_local_3 = this.monTree[this.myAvatar.target.objData.MonMapID]);
                }
                else
                {
                    if (this.myAvatar.target.npcType == "player")
                    {
                        (_local_3 = this.myAvatar.target.dataLeaf);
                    };
                };
                if ((((_local_3 == null) || (_local_2.intState == 0)) || (_local_3.intState == 0)))
                {
                    (_local_1 = false);
                };
                if ((((this.bPvP) && (((!(_local_3.react == null)) && (_local_3.react[_local_2.pvpTeam] == 1)) || (_local_2.pvpTeam == _local_3.pvpTeam))) || ((!(this.bPvP)) && (this.myAvatar.target.npcType == "player"))))
                {
                    (_local_1 = false);
                };
                if (_local_1)
                {
                    if (_local_4 != null)
                    {
                        if (this.actionRangeCheck(_local_4))
                        {
                            this.testAction(_local_4);
                        }
                        else
                        {
                            (this.actionReady = true);
                            _local_5 = false;
                            (this._originPoint.x = 0);
                            (this._originPoint.y = 0);
                            _local_6 = this.myAvatar.pMC.mcChar.localToGlobal(this._originPoint);
                            (this._originPoint.x = 0);
                            (this._originPoint.y = 0);
                            _local_7 = this.myAvatar.target.pMC.mcChar.localToGlobal(this._originPoint);
                            if (_local_4.range > 301)
                            {
                                _local_8 = Point.distance(_local_6, _local_7);
                                _local_9 = (_local_4.range * this.SCALE);
                                (_local_9 = (_local_9 * 0.9));
                                if (_local_9 < _local_8)
                                {
                                    (_local_7 = Point.interpolate(_local_6, _local_7, (_local_9 / _local_8)));
                                };
                                (_local_5 = (!(this.padHit(_local_7.x, _local_7.y, this.myAvatar.pMC.shadow.getBounds(this.rootClass.stage)))));
                            }
                            else
                            {
                                _local_10 = 0;
                                while (((_local_10 < 100) && (!(_local_5))))
                                {
                                    (_local_11 = int(int((50 + (Math.random() * 110)))));
                                    if (_local_10 > 50)
                                    {
                                        (_local_11 = (_local_11 * -1));
                                    };
                                    (_local_12 = (((_local_7.x - _local_6.x) >= 0) ? -(_local_11) : _local_11));
                                    (_local_13 = int(((Math.random() * 40) - 20)));
                                    (_local_12 = Math.ceil((_local_12 * this.SCALE)));
                                    (_local_13 = Math.floor((_local_13 * this.SCALE)));
                                    (_local_14 = (_local_7.x + _local_12));
                                    (_local_15 = (_local_7.y + _local_13));
                                    (_local_5 = (!(this.padHit(_local_14, _local_15, this.myAvatar.pMC.shadow.getBounds(this.rootClass.stage)))));
                                    _local_10++;
                                };
                                (_local_7.x = (_local_7.x + _local_12));
                                (_local_7.y = (_local_7.y + _local_13));
                            };
                            if (_local_5)
                            {
                                _local_16 = this.myAvatar.objData.strClassName.toLowerCase();
                                if (((_local_16.indexOf("archmage") == 0) || (_local_16.indexOf("deathknight") == 0)))
                                {
                                    this.rootClass.mixer.playSound("ClickBig");
                                };
                                if (this.bPvP)
                                {
                                    this.myAvatar.pMC.walkTo(_local_7.x, _local_7.y, this.WALKSPEED);
                                    this.pushMove(this.myAvatar.pMC, _local_7.x, _local_7.y, this.WALKSPEED);
                                }
                                else
                                {
                                    this.myAvatar.pMC.walkTo(_local_7.x, _local_7.y, (this.WALKSPEED * 2));
                                    this.pushMove(this.myAvatar.pMC, _local_7.x, _local_7.y, (this.WALKSPEED * 2));
                                };
                            }
                            else
                            {
                                this.rootClass.chatF.pushMsg("server", "No path found!", "SERVER", "", 0);
                            };
                        };
                    };
                };
            }
            else
            {
                _local_17 = this.myAvatar;
                _local_18 = null;
                _local_19 = null;
                _local_20 = (("tgtMin" in _local_4) ? _local_4.tgtMin : 1);
                _local_21 = this.getRealTgtMax(_local_4);
                _local_22 = [];
                _local_23 = this.getAllAvatarsInCell();
                for each (var _local_26:* in _local_23)
                {
                    _local_18 = _local_26;
                    _local_26;
                    (_local_3 = _local_18.dataLeaf);
                    if ((((!(_local_3 == null)) && ((((!(this.bPvP)) && (_local_18.npcType == "monster")) || (((this.bPvP) && (_local_18.npcType == "player")) && (!(_local_2.pvpTeam == _local_3.pvpTeam)))) || ((((this.bPvP) && (_local_18.npcType == "monster")) && (!(_local_3.react == null))) && (_local_3.react[_local_2.pvpTeam] == 0)))) && (this.actionRangeCheck(_local_4, _local_18))))
                    {
                        this.setTarget(_local_18);
                        this.testAction(_local_4);
                        return;
                    };
                };
                this.rootClass.chatF.pushMsg("warning", "No target selected!", "SERVER", "", 0);
            };
        }

        private function getRealTgtMax(_arg_1:*):Number
        {
            var _local_2:Number;
            var _local_3:Object;
            var _local_4:Object;
            _local_2 = (("tgtMax" in _arg_1) ? _arg_1.tgtMax : 1);
            if ((("toggleAoe" in _arg_1) && ("toggleAoeLimit" in _arg_1)))
            {
                _local_3 = this.uoTreeLeaf(this.rootClass.sfc.myUserName);
                for each (var _local_7:* in _local_3.auras)
                {
                    _local_4 = _local_7;
                    _local_7;
                    if (_local_4.nam == _arg_1.toggleAoe)
                    {
                        (_local_2 = _arg_1.toggleAoeLimit);
                        break;
                    };
                };
            };
            return (_local_2);
        }

        public function padHit(_arg_1:int, _arg_2:int, _arg_3:Rectangle):Boolean
        {
            var _local_4:int;
            var _local_5:Rectangle;
            var _local_6:MovieClip;
            _local_4 = 0;
            if (((((_arg_1 < 0) || (_arg_1 > 960)) || (_arg_2 < 10)) || (_arg_2 > 530)))
            {
                return (false);
            };
            (_arg_3.x = int((_arg_1 - (_arg_3.width / 2))));
            (_arg_3.y = int((_arg_2 - (_arg_3.height / 2))));
            _local_4 = 0;
            while (_local_4 < this.arrEvent.length)
            {
                (_local_6 = this.arrEvent[_local_4]);
                if ((("strSpawnCell" in _local_6) || ("tCell" in _local_6)))
                {
                    (_local_5 = this.arrEventR[_local_4]);
                    if (_arg_3.intersects(_local_5))
                    {
                        return (true);
                    };
                };
                _local_4++;
            };
            return (false);
        }

        public function drawRects(_arg_1:Array):void
        {
            var _local_2:Array;
            var _local_3:Sprite;
            var _local_4:Graphics;
            var _local_5:Rectangle;
            var _local_6:int;
            _local_2 = [0xFF0000, 0xFF00, 0xFF];
            _local_3 = new Sprite();
            _local_4 = _local_3.graphics;
            _local_6 = 0;
            _local_6 = 0;
            while (_local_6 < _arg_1.length)
            {
                (_local_5 = _arg_1[_local_6]);
                _local_4.moveTo(_local_5.x, _local_5.y);
                _local_4.beginFill(_local_2[_local_6], 0.3);
                _local_4.lineTo((_local_5.x + _local_5.width), _local_5.y);
                _local_4.lineTo((_local_5.x + _local_5.width), (_local_5.y + _local_5.height));
                _local_4.lineTo(_local_5.x, (_local_5.y + _local_5.height));
                _local_4.lineTo(_local_5.x, _local_5.y);
                _local_4.endFill();
                _local_6++;
            };
        }

        public function testAction(actionObj:Object, forceAARangeError:Boolean=false, _depth:int=0):*
        {
            var a:int;
            var b:int;
            var c:int;
            var cLeaf:Object;
            var tLeaf:Object;
            var cAvt:* = undefined;
            var tAvt:* = undefined;
            var pAvt:* = undefined;
            var tgtMin:int;
            var tgtMax:int;
            var targets:Array;
            var scan:Array;
            var errMsg:String;
            var forceAAloop:Boolean;
            var sCatT:String;
            var aura:Object;
            var pet:* = undefined;
            var petItem:* = undefined;
            var tgtOK:Boolean;
            var sAvt:Avatar;
            var to:Object;
            var now:Number;
            if (_depth > 3)
            {
                return;
            };
            if (((this.strMapName == "caroling") && (this.CarolingMonsterKillCount >= 5)))
            {
                return;
            };
            a = 0;
            b = 0;
            c = 0;
            cLeaf = this.uoTreeLeaf(this.rootClass.sfc.myUserName);
            cAvt = this.myAvatar;
            tAvt = null;
            pAvt = null;
            tgtMin = (("tgtMin" in actionObj) ? actionObj.tgtMin : 1);
            tgtMax = this.getRealTgtMax(actionObj);
            targets = [];
            scan = this.getAllAvatarsInCell();
            a = 0;
            while (a < scan.length)
            {
                (tAvt = scan[a]);
                if ((((tAvt.dataLeaf == null) || (tAvt.dataLeaf.intState == 0)) || ((tAvt.pMC == null) || (tAvt.pMC.x == null))))
                {
                    scan.splice(a, 1);
                    a--;
                    if (tAvt == this.myAvatar.target)
                    {
                        this.setTarget(null);
                    };
                };
                a = (a + 1);
            };
            (a = 0);
            (tAvt = null);
            if (((!(this.myAvatar.target == null)) && (scan.indexOf(this.myAvatar.target) > -1)))
            {
                scan.unshift(scan.splice(scan.indexOf(this.myAvatar.target), 1)[0]);
            };
            this.afkPostpone();
            errMsg = "none";
            forceAAloop = false;
            if (((actionObj.ref == "i1") && (this.lockdownPots)))
            {
                if ((new Date().getTime() - this.lockdownPotsTS) > 5000)
                {
                    (this.lockdownPots = false);
                }
                else
                {
                    (errMsg = "The potion is not quite ready yet.");
                };
            };
            if (!this.actionTimeCheck(actionObj))
            {
                (errMsg = (("Ability '" + actionObj.nam) + "' is not ready yet."));
            };
            if ((((errMsg == "none") && (!(actionObj.mp == null))) && (Math.round((actionObj.mp * cLeaf.sta["$cmc"])) > cLeaf.intMP)))
            {
                (errMsg = "Not enough mana!");
            };
            if (((errMsg == "none") && (!(actionObj.sp == null))))
            {
                if (!this.checkSP(actionObj.sp, cLeaf))
                {
                    (errMsg = "Not Enough Spirit Power!");
                };
            };
            if ((((errMsg == "none") && (actionObj.ref == "i1")) && (actionObj.sArg1 == "")))
            {
                (errMsg = "No item assigned to that slot!");
            };
            if ((((((errMsg == "none") && (!(this.myAvatar.target == null))) && ("filter" in actionObj)) && ("sRace" in this.myAvatar.target.objData)) && (!(this.myAvatar.target.objData.sRace.toLowerCase() == actionObj.filter.toLowerCase()))))
            {
                (errMsg = (("Target is not a " + actionObj.filter) + "!"));
            };
            if (errMsg == "none")
            {
                for each (var _local_7:* in cLeaf.auras)
                {
                    aura = _local_7;
                    _local_7;
                    try
                    {
                        (sCatT = this.auraCatOf(aura));
                        if (sCatT == "stun")
                        {
                            (errMsg = "Cannot act while stunned!");
                        };
                        if (sCatT == "stone")
                        {
                            (errMsg = "Cannot act while petrified!");
                        };
                        if (sCatT == "paralyze")
                        {
                            (errMsg = "Cannot act while paralyzed!");
                        };
                        if (((sCatT == "disable") || (sCatT == "disabled")))
                        {
                            (errMsg = "Cannot act while disabled!");
                        };
                        if (errMsg != "none")
                        {
                            (forceAAloop = true);
                        };
                    }
                    catch(e:Error)
                    {
                        trace(("[Combat] ERR testAction: aura scan " + e.message));
                    };
                };
            };
            if (errMsg == "none")
            {
                if (actionObj.pet != null)
                {
                    pet = cAvt.getItemByEquipSlot("pe");
                    if (cAvt.getItemByEquipSlot("pe") == null)
                    {
                        if (cAvt.checkTempItem(actionObj.pet, 1))
                        {
                            this.summonPet(actionObj.pet, true);
                        }
                        else
                        {
                            this.summonPet(actionObj.pet, false);
                        };
                    };
                }
                else
                {
                    if (actionObj.checkPet != null)
                    {
                        petItem = cAvt.getItemByEquipSlot("pe");
                        if (((petItem == null) || (petItem.sMeta.indexOf(actionObj.checkPet) == -1)))
                        {
                            (errMsg = "No battle pet equipped.");
                        };
                    };
                };
            };
            if (((errMsg == "none") || (forceAAloop)))
            {
                if (this.myAvatar.target != null)
                {
                    (tAvt = this.myAvatar.target);
                    if (this.myAvatar.target.npcType == "monster")
                    {
                        (tLeaf = this.monTree[tAvt.objData.MonMapID]);
                    }
                    else
                    {
                        if (tAvt.npcType == "player")
                        {
                            (tLeaf = tAvt.dataLeaf);
                        };
                    };
                };
                switch (actionObj.tgt)
                {
                    case "h":
                        if (tAvt == null)
                        {
                            if (tgtMin > 0)
                            {
                                for each (_local_7 in scan)
                                {
                                    tAvt = _local_7;
                                    _local_7;
                                    (tLeaf = tAvt.dataLeaf);
                                    if ((((!(tLeaf == null)) && ((((!(this.bPvP)) && (tAvt.npcType == "monster")) || (((this.bPvP) && (tAvt.npcType == "player")) && (!(cLeaf.pvpTeam == tLeaf.pvpTeam)))) || ((((this.bPvP) && (tAvt.npcType == "monster")) && (!(tLeaf.react == null))) && (tLeaf.react[cLeaf.pvpTeam] == 0)))) && (this.actionRangeCheck(actionObj, tAvt))))
                                    {
                                        this.setTarget(tAvt);
                                        this.testAction(actionObj, false, (_depth + 1));
                                        return;
                                    };
                                };
                                (errMsg = "No target selected!");
                                if (actionObj.typ == "aa")
                                {
                                    this.cancelAutoAttack();
                                };
                            };
                        }
                        else
                        {
                            if (((((!(this.bPvP)) && (tAvt.npcType == "player")) || (((this.bPvP) && (tAvt.npcType == "player")) && (cLeaf.pvpTeam == tLeaf.pvpTeam))) || ((((this.bPvP) && (tAvt.npcType == "monster")) && (!(tLeaf.react == null))) && (tLeaf.react[cLeaf.pvpTeam] == 1))))
                            {
                                (errMsg = "Can't attack that target!");
                                if (actionObj.typ == "aa")
                                {
                                    this.cancelAutoAttack();
                                };
                            };
                            if (((tgtMin > 0) && (tAvt.dataLeaf.intState == 0)))
                            {
                                (errMsg = "Your target is dead!");
                            };
                        };
                        break;
                    case "f":
                        if (tAvt == null)
                        {
                            this.setTarget(this.myAvatar);
                            (tAvt = this.myAvatar);
                            (tLeaf = tAvt.dataLeaf);
                        };
                        if (((((!(this.bPvP)) && (tAvt.npcType == "monster")) || ((this.bPvP) && (!(cLeaf.pvpTeam == tLeaf.pvpTeam)))) || ((((this.bPvP) && (tAvt.npcType == "monster")) && (!(tLeaf.react == null))) && (tLeaf.react[cLeaf.pvpTeam] == 1))))
                        {
                            (tAvt = this.myAvatar);
                        };
                        (tLeaf = tAvt.dataLeaf);
                        break;
                    case "s":
                        if (tAvt == null)
                        {
                            this.setTarget(this.myAvatar);
                            (tAvt = this.myAvatar);
                        };
                        if (((!(tAvt == null)) && (!(tAvt == this.myAvatar))))
                        {
                            (tAvt = this.myAvatar);
                        };
                        (tLeaf = tAvt.dataLeaf);
                        break;
                };
                (pAvt = tAvt);
                if ((((errMsg == "none") && (!(this.actionRangeCheck(actionObj, pAvt)))) || (forceAAloop)))
                {
                    if (!forceAAloop)
                    {
                        (errMsg = "You are out of range!  Move closer to your target!");
                    };
                    if (actionObj.typ == "aa")
                    {
                        (this.autoActionTimer.delay = 500);
                        this.autoActionTimer.reset();
                        this.autoActionTimer.start();
                    };
                };
                tgtOK = true;
                if (errMsg == "none")
                {
                    while (scan.length > 0)
                    {
                        (tAvt = scan[0]);
                        (tLeaf = tAvt.dataLeaf);
                        (tgtOK = true);
                        if (tLeaf.intState == 0)
                        {
                            (tgtOK = false);
                        };
                        if ((((!(tAvt == null)) && ("filter" in actionObj)) && ("sRace" in tAvt.objData)))
                        {
                            if (tAvt.objData.sRace.toLowerCase() != actionObj.filter.toLowerCase())
                            {
                                (tgtOK = false);
                            };
                        };
                        switch (actionObj.tgt)
                        {
                            case "h":
                                if (((((!(this.bPvP)) && (tAvt.npcType == "player")) || (((this.bPvP) && (tAvt.npcType == "player")) && (cLeaf.pvpTeam == tLeaf.pvpTeam))) || ((((this.bPvP) && (tAvt.npcType == "monster")) && (!(tLeaf.react == null))) && (tLeaf.react[cLeaf.pvpTeam] == 1))))
                                {
                                    (tgtOK = false);
                                };
                                break;
                            case "f":
                                if (((((!(this.bPvP)) && (tAvt.npcType == "monster")) || ((this.bPvP) && (!(cLeaf.pvpTeam == tLeaf.pvpTeam)))) || ((((this.bPvP) && (tAvt.npcType == "monster")) && (!(tLeaf.react == null))) && (tLeaf.react[cLeaf.pvpTeam] == 1))))
                                {
                                    (tgtOK = false);
                                };
                                break;
                            case "s":
                                if (((!(tAvt == null)) && (!(tAvt == this.myAvatar))))
                                {
                                    (tgtOK = false);
                                };
                                break;
                        };
                        if (tgtOK)
                        {
                            (sAvt = this.myAvatar);
                            if (((actionObj.fx == "c") && (targets.length > 0)))
                            {
                                (sAvt = targets[(targets.length - 1)].avt);
                            };
                            (a = Math.abs((tAvt.pMC.x - sAvt.pMC.x)));
                            (b = Math.abs((tAvt.pMC.y - sAvt.pMC.y)));
                            (c = Math.pow(((a * a) + (b * b)), 0.5));
                            if (this.actionRangeCheck(actionObj, tAvt))
                            {
                                targets.push({
                                    "avt":tAvt,
                                    "d":c,
                                    "hp":tLeaf.intHP
                                });
                            };
                        };
                        scan.shift();
                    };
                };
                targets.sortOn("hp", Array.NUMERIC);
                if (pAvt != null)
                {
                    a = 0;
                    while (a < targets.length)
                    {
                        (to = targets[a]);
                        if (to.avt == pAvt)
                        {
                            targets.unshift(targets.splice(a, 1)[0]);
                        };
                        a = (a + 1);
                    };
                };
                if (targets.length > tgtMax)
                {
                    (targets = targets.splice(0, tgtMax));
                };
                if (targets.length > 0)
                {
                    if (pAvt != null)
                    {
                        if (((!(targets[0].avt == null)) && (!(targets[0].avt.dataLeaf == null))))
                        {
                            (tAvt = targets[0].avt);
                            (tLeaf = tAvt.dataLeaf);
                        }
                        else
                        {
                            (tAvt = null);
                            (tLeaf = null);
                        };
                    }
                    else
                    {
                        (tAvt = null);
                        (tLeaf = null);
                    };
                };
            };
            if (errMsg == "none")
            {
                if (cLeaf.intState != 0)
                {
                    if ((((!(actionObj.lock)) && ((tLeaf == null) || (!(tLeaf.intState == 0)))) && (targets.length >= tgtMin)))
                    {
                        this.doAction(actionObj, targets);
                    };
                    if (((this.myAvatar.target == null) || ((tLeaf == null) || (tLeaf.intState == 0))))
                    {
                        this.exitCombat();
                    };
                };
            }
            else
            {
                now = new Date().getTime();
                if (((errMsg == "You are out of range!  Move closer to your target!") && ((!(actionObj.typ == "aa")) || (forceAARangeError))))
                {
                    if ((now - this.actionRangeSpamTS) > 3000)
                    {
                        (this.actionRangeSpamTS = now);
                        this.rootClass.chatF.pushMsg("warning", errMsg, "SERVER", "", 0);
                    };
                }
                else
                {
                    if (actionObj.typ != "aa")
                    {
                        this.rootClass.chatF.pushMsg("warning", errMsg, "SERVER", "", 0);
                    };
                };
            };
        }

        public function summonPet(_arg_1:int, _arg_2:Boolean):*
        {
            if (_arg_2)
            {
                this.rootClass.sfc.sendXtMessage("zm", "equipItem", [_arg_1], "str", this.curRoom);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "summonPet", [_arg_1], "str", this.curRoom);
            };
        }

        public function autoActionHandler(_arg_1:TimerEvent):*
        {
            if (((((this.rootClass.litePreference.data.bUntargetDead) && (!(this.myAvatar.target == null))) && (!(this.myAvatar.target.isMyAvatar))) && (this.myAvatar.target.dataLeaf.intState == 0)))
            {
                this.cancelTarget();
                return;
            };
            if ((((((!(this.myAvatar.dataLeaf == null)) && (!(this.myAvatar.dataLeaf.intState == 0))) && (!(this.myAvatar.target == null))) && (!(this.myAvatar.target.dataLeaf == null))) && (!(this.myAvatar.target.dataLeaf.intState == 0))))
            {
                this.testAction(this.getAutoAttack(), true);
            }
            else
            {
                this.exitCombat();
            };
        }

        public function getAutoAttack():Object
        {
            var _local_1:*;
            _local_1 = 0;
            while (_local_1 < this.actions.active.length)
            {
                if ((((!(this.actions.active[_local_1] == null)) && (!(this.actions.active[_local_1].auto == null))) && (this.actions.active[_local_1].auto == true)))
                {
                    return (this.actions.active[_local_1]);
                };
                _local_1++;
            };
            return (this.actions.active[0]);
        }

        public function exitCombat():*
        {
            var _local_1:int;
            (this.actionReady = false);
            if (((!(this.actions == null)) && (!(this.actions.active == null))))
            {
                _local_1 = 0;
                while (_local_1 < this.actions.active.length)
                {
                    if (this.actions.active[_local_1])
                    {
                        (this.actions.active[_local_1].lock = false);
                    };
                    _local_1++;
                };
            };
            if (this.myAvatar != null)
            {
                if (((((!(this.myAvatar.pMC == null)) && (!(this.myAvatar.pMC.mcChar == null))) && (!(this.myAvatar.pMC.mcChar.onMove))) && (!(this.myAvatar.pMC.mcChar.currentLabel == "Rest"))))
                {
                    this.myAvatar.pMC.mcChar.gotoAndStop("Idle");
                };
                if (this.myAvatar.dataLeaf != null)
                {
                    (this.myAvatar.dataLeaf.targets = {});
                };
                this.cancelAutoAttack();
                if (this.myAvatar.pMC != null)
                {
                    this.myAvatar.pMC.clearQueue();
                };
            };
        }

        public function cancelAutoAttack():*
        {
            var icon:MovieClip;
            var i:* = undefined;
            if (this.autoActionTimer != null)
            {
                this.autoActionTimer.reset();
            };
            if (this.AATestTimer != null)
            {
                this.AATestTimer.reset();
            };
            i = 0;
            while (i < this.actionMap.length)
            {
                try
                {
                    if (this.actionMap[i] == "aa")
                    {
                        (icon = MovieClip(this.rootClass.ui.mcInterface.actBar.getChildByName(("i" + (i + 1)))));
                        icon.bg.gotoAndStop(1);
                    };
                }
                catch(e:Error)
                {
                    trace(("[Combat] ERR cancelAutoAttack: " + e.message));
                };
                i++;
            };
        }

        public function doAction(_arg_1:*, _arg_2:*):*
        {
            var _local_3:Avatar;
            var _local_4:int;
            this.afkPostpone();
            if (_arg_2.length > 0)
            {
                (_local_3 = _arg_2[0].avt);
                if (_local_3 != this.myAvatar)
                {
                    if ((_local_3.pMC.x - this.myAvatar.pMC.x) >= 0)
                    {
                        this.myAvatar.pMC.turn("right");
                    }
                    else
                    {
                        this.myAvatar.pMC.turn("left");
                    };
                };
            };
            _local_4 = 0;
            while (_local_4 < _arg_2.length)
            {
                (_local_3 = _arg_2[_local_4].avt);
                switch (_local_3.npcType)
                {
                    case "monster":
                        if (this.myAvatar.dataLeaf.targets[_local_3.objData.MonMapID] == null)
                        {
                            (this.myAvatar.dataLeaf.targets[_local_3.objData.MonMapID] = "m");
                        };
                        break;
                    case "player":
                        if (this.myAvatar.dataLeaf.targets[_local_3.objData.uid] == null)
                        {
                            (this.myAvatar.dataLeaf.targets[_local_3.objData.uid] = "p");
                        };
                        break;
                };
                _local_4++;
            };
            this.getActionResult(_arg_1, _arg_2);
        }

        public function aggroMap(_arg_1:String, _arg_2:String, _arg_3:*):void
        {
            var _local_4:Array;
            var _local_5:Array;
            var _local_6:String;
            var _local_7:String;
            var _local_8:String;
            var _local_9:String;
            var _local_12:Object;
            var _local_13:Object;
            var _local_14:*;
            var _local_15:*;
            _local_4 = _arg_1.split(":");
            _local_5 = _arg_2.split(":");
            _local_6 = _local_4[0];
            _local_7 = _local_4[1];
            _local_8 = _local_5[0];
            _local_9 = _local_5[1];
            var _local_10:* = "";
            var _local_11:* = "";
            _local_12 = {};
            _local_13 = {};
            if (_local_6 == "p")
            {
                (_local_12 = this.getUoLeafById(_local_7));
            }
            else
            {
                (_local_12 = this.monTree[_local_7]);
            };
            if (_local_8 == "p")
            {
                (_local_13 = this.getUoLeafById(_local_9));
            }
            else
            {
                (_local_13 = this.monTree[_local_9]);
            };
            if (!("targets" in _local_12))
            {
                (_local_12.targets = {});
            };
            if (!("targets" in _local_13))
            {
                (_local_13.targets = {});
            };
            if (_local_8 == "m")
            {
                if (!(_local_9 in _local_12.targets))
                {
                    (_local_12.targets[_local_9] = _local_8);
                };
                if (!(_local_7 in _local_13.targets))
                {
                    (_local_13.targets[_local_7] = _local_6);
                };
            };
            if ((((_local_6 == "p") && (_local_8 == "p")) && (_arg_3)))
            {
                for (var _local_18:* in this.monTree)
                {
                    _local_14 = _local_18;
                    _local_18;
                    _local_15 = this.monTree[_local_14];
                    if (((!(_local_15.targets[_local_9] == null)) && (!(_local_7 in _local_15.targets))))
                    {
                        (_local_15.targets[_local_7] = _local_6);
                    };
                };
            };
        }

        public function actionTimeCheck(_arg_1:*, _arg_2:Boolean=false):Boolean
        {
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:int;
            _local_3 = new Date().getTime();
            _local_4 = (1 - Math.min(Math.max(this.myAvatar.dataLeaf.sta.$tha, -1), 0.5));
            if (_arg_1.auto)
            {
                if (this.autoActionTimer.running)
                {
                    return (false);
                };
                return (true);
            };
            if (!_arg_2)
            {
                if ((_local_3 - this.GCDTS) < this.GCD)
                {
                    return (false);
                };
            };
            if (_arg_1.OldCD != null)
            {
                (_local_5 = Math.round((_arg_1.OldCD * _local_4)));
            }
            else
            {
                (_local_5 = Math.round((_arg_1.cd * _local_4)));
            };
            if ((_local_3 - _arg_1.ts) >= _local_5)
            {
                delete _arg_1.OldCD;
                return (true);
            };
            return (false);
        }

        private function actionRangeCheck(_arg_1:*, _arg_2:Avatar=null):Boolean
        {
            var _local_3:Point;
            var _local_4:Point;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            if (((_arg_2 == null) && (!(this.myAvatar.target == null))))
            {
                (_arg_2 = this.myAvatar.target);
            };
            if (_arg_2 == this.myAvatar)
            {
                return (true);
            };
            if ((("tgtMin" in _arg_1) && (_arg_1.tgtMin == 0)))
            {
                return (true);
            };
            if (_arg_2 == null)
            {
                return (false);
            };
            (this._originPoint.x = 0);
            (this._originPoint.y = 0);
            _local_3 = this.myAvatar.pMC.mcChar.localToGlobal(this._originPoint);
            (this._originPoint.x = 0);
            (this._originPoint.y = 0);
            _local_4 = _arg_2.pMC.mcChar.localToGlobal(this._originPoint);
            _local_5 = Math.abs((_local_4.x - _local_3.x));
            _local_6 = Math.abs((_local_4.y - _local_3.y));
            _local_7 = Math.pow(((_local_5 * _local_5) + (_local_6 * _local_6)), 0.5);
            _local_8 = (_arg_1.range * this.SCALE);
            if (_arg_1.range <= 301)
            {
                if (((((this.bPvP) && (_local_5 <= (_local_8 * 1.15))) && (_local_6 <= ((30 * 1.15) * this.SCALE))) || (((!(this.bPvP)) && (_local_5 <= _local_8)) && (_local_6 <= (30 * this.SCALE)))))
                {
                    return (true);
                };
                return (false);
            };
            if (_local_7 <= _local_8)
            {
                return (true);
            };
            return (false);
        }

        public function aggroAllMon():*
        {
            var _local_1:*;
            var _local_2:*;
            _local_1 = [];
            for (var _local_5:* in this.monTree)
            {
                _local_2 = _local_5;
                _local_5;
                if (this.monTree[_local_2].strFrame == this.strFrame)
                {
                    _local_1.push(_local_2);
                };
            };
            this.aggroMons(_local_1);
        }

        public function aggroMon(_arg_1:*):*
        {
            var _local_2:*;
            _local_2 = [];
            _local_2.push(_arg_1);
            this.aggroMons(_local_2);
        }

        public function aggroMons(_arg_1:*):*
        {
            if (_arg_1.length)
            {
                this.rootClass.sfc.sendXtMessage("zm", "aggroMon", _arg_1, "str", this.curRoom);
            };
        }

        public function castSpellFX(cAvt:*, spFX:*, spell:*, dur:int=0):*
        {
            var tAvt:Avatar;
            var AssetClass:Class;
            var spellFX:* = undefined;
            var targetMCs:Array;
            var i:int;
            try
            {
                if (((cAvt) && (cAvt.isCameraTool)))
                {
                    cAvt.pMC.clearSpFXQueue();
                    return;
                };
                if (((!(this.showAnimations)) || (((cAvt) && (!(cAvt.isMyAvatar))) && (!(cAvt.pMC.mcChar.visible)))))
                {
                    cAvt.pMC.clearSpFXQueue();
                    return;
                };
                if (this.rootClass.litePreference.data.bDisSkillAnim)
                {
                    if (((!(this.rootClass.litePreference.data.dOptions["animSelf"])) || (((this.rootClass.litePreference.data.dOptions["animSelf"]) && (cAvt)) && (!(cAvt.isMyAvatar)))))
                    {
                        cAvt.pMC.clearSpFXQueue();
                        return;
                    };
                };
                if (((((cAvt) && (cAvt.npcType == "player")) && (!(cAvt.isMyAvatar))) && (this.rootClass.crowdOn == true)))
                {
                    cAvt.pMC.clearSpFXQueue();
                    return;
                };
                if ((((!(spFX.strl == null)) && (!(spFX.strl == ""))) && (!(spFX.avts == null))))
                {
                    targetMCs = [];
                    i = 0;
                    if (spFX.fx == "c")
                    {
                        if (spFX.strl == "lit1")
                        {
                            targetMCs.push(cAvt.pMC.mcChar);
                            i = 0;
                            while (i < spFX.avts.length)
                            {
                                (tAvt = spFX.avts[i]);
                                if ((((!(tAvt == null)) && (!(tAvt.pMC == null))) && (!(tAvt.pMC.mcChar == null))))
                                {
                                    targetMCs.push(tAvt.pMC.mcChar);
                                };
                                i = (i + 1);
                            };
                            if (targetMCs.length > 1)
                            {
                                (AssetClass = (this.getClass("sp_C1") as Class));
                                if (AssetClass != null)
                                {
                                    (spellFX = new (AssetClass)());
                                    (spellFX.mouseEnabled = false);
                                    (spellFX.mouseChildren = false);
                                    (spellFX.visible = true);
                                    (spellFX.world = MovieClip(this));
                                    (spellFX.strl = spFX.strl);
                                    (spellFX.isSpell = true);
                                    try
                                    {
                                        (spellFX.fxDeadline = ((getTimer() + 20000) + dur));
                                    }
                                    catch(eDl:Error)
                                    {
                                    };
                                    this.rootClass.drawChainsLinear(targetMCs, 33, MovieClip(this.CHARS.addChild(spellFX)));
                                };
                            };
                        };
                    }
                    else
                    {
                        if (spFX.fx == "f")
                        {
                            targetMCs.push(cAvt.pMC.mcChar);
                            (tAvt = spFX.avts[0]);
                            if ((((!(tAvt == null)) && (!(tAvt.pMC == null))) && (!(tAvt.pMC.mcChar == null))))
                            {
                                targetMCs.push(tAvt.pMC.mcChar);
                            };
                            if (targetMCs.length > 1)
                            {
                                (spellFX = new MovieClip());
                                (spellFX.mouseEnabled = false);
                                (spellFX.mouseChildren = false);
                                (spellFX.visible = true);
                                (spellFX.world = MovieClip(this));
                                (spellFX.strl = spFX.strl);
                                (spellFX.fxDeadline = ((getTimer() + 20000) + dur));
                                this.rootClass.drawFunnel(targetMCs, MovieClip(this.CHARS.addChild(spellFX)));
                            };
                        }
                        else
                        {
                            i = 0;
                            while (i < spFX.avts.length)
                            {
                                (tAvt = spFX.avts[i]);
                                if (tAvt != null)
                                {
                                    if (tAvt.pMC != null)
                                    {
                                        (AssetClass = (this.getClass(spFX.strl) as Class));
                                        if (AssetClass != null)
                                        {
                                            (spellFX = new (AssetClass)());
                                            (spellFX.spellDur = dur);
                                            try
                                            {
                                                (spellFX.fxDeadline = ((getTimer() + 20000) + dur));
                                            }
                                            catch(eDl2:Error)
                                            {
                                            };
                                            if (spell != null)
                                            {
                                                (spellFX.transform = spell.transform);
                                            };
                                            this.CHARS.addChild(spellFX);
                                            (spellFX.mouseEnabled = false);
                                            (spellFX.mouseChildren = false);
                                            (spellFX.visible = true);
                                            (spellFX.world = MovieClip(this));
                                            (spellFX.strl = spFX.strl);
                                            (spellFX.tMC = tAvt.pMC);
                                            switch (spFX.fx)
                                            {
                                                case "p":
                                                    (spellFX.x = cAvt.pMC.x);
                                                    (spellFX.y = (cAvt.pMC.y - (cAvt.pMC.mcChar.height * 0.5)));
                                                    (spellFX.dir = (((tAvt.pMC.x - cAvt.pMC.x) >= 0) ? 1 : -1));
                                                    break;
                                                case "w":
                                                    (spellFX.x = spellFX.tMC.x);
                                                    (spellFX.y = (spellFX.tMC.y + 3));
                                                    if (cAvt != null)
                                                    {
                                                        if (spellFX.tMC.x < cAvt.pMC.x)
                                                        {
                                                            (spellFX.scaleX = (spellFX.scaleX * -1));
                                                        };
                                                    };
                                                    break;
                                            };
                                        }
                                        else
                                        {
                                            trace(("[Combat] ERR castSpellFX: could not load class " + spFX.strl));
                                        };
                                    };
                                };
                                i = (i + 1);
                            };
                        };
                    };
                };
                if (cAvt)
                {
                    (cAvt.pMC.spFX.strl = "");
                    cAvt.pMC.canCastSpFX();
                };
            }
            catch(e)
            {
                if (((cAvt) && (cAvt.pMC)))
                {
                    cAvt.pMC.clearSpFXQueue();
                };
            };
        }

        public function showSpellFXHit(_arg_1:*):*
        {
            var _local_2:*;
            _local_2 = {};
            switch (_arg_1.strl)
            {
                case "sp_ice1":
                    (_local_2.strl = "sp_ice2");
                    break;
                case "sp_el3":
                    (_local_2.strl = "sp_el2");
                    break;
                case "sp_ed3":
                    (_local_2.strl = "sp_ed1");
                    break;
                case "sp_ef1":
                case "sp_ef6":
                    (_local_2.strl = "sp_ef2");
                    break;
            };
            (_local_2.fx = "w");
            (_local_2.avts = [_arg_1.tMC.pAV]);
            this.castSpellFX(null, _local_2, null);
        }

        public function doCastIA(_arg_1:Object):void
        {
        }

        public function getActionByActID(_arg_1:int):Object
        {
            var _local_2:Object;
            var _local_3:int;
            if (_arg_1 < 0)
            {
                return (null);
            };
            _local_2 = null;
            _local_3 = 0;
            while (_local_3 < this.actions.active.length)
            {
                if (((this.actions.active[_local_3]) && (this.actions.active[_local_3].actID == _arg_1)))
                {
                    (_local_2 = this.actions.active[_local_3]);
                };
                _local_3++;
            };
            return (_local_2);
        }

        public function getActionByRef(_arg_1:String):Object
        {
            var _local_2:*;
            for each (var _local_5:* in this.actions.active)
            {
                _local_2 = _local_5;
                _local_5;
                if (((_local_2) && (_local_2.ref == _arg_1)))
                {
                    return (_local_2);
                };
            };
            for each (_local_5 in this.actions.passive)
            {
                _local_2 = _local_5;
                _local_5;
                if (_local_2.ref == _arg_1)
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function handleSAR(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_3:String;
            var _local_4:int;
            var _local_7:*;
            var _local_8:*;
            var _local_9:Array;
            var _local_10:Array;
            _local_2 = {};
            _local_3 = "";
            _local_4 = -1;
            var _local_5:* = "";
            var _local_6:int = -1;
            if (_arg_1.iRes == 1)
            {
                if (this.rootClass.bAnalyzer)
                {
                    if (this.rootClass.bAnalyzer.isRunning)
                    {
                        _local_7 = _arg_1.actionResult.cInf.split(":");
                        _local_8 = _arg_1.actionResult.tInf.split(":");
                        if (_local_7[0] == "p")
                        {
                            if (_local_7[1] == this.rootClass.sfc.myUserId)
                            {
                                if (_arg_1.actionResult.hp >= 0)
                                {
                                    this.rootClass.bAnalyzer.addDamage(_arg_1.actionResult.hp);
                                }
                                else
                                {
                                    this.rootClass.bAnalyzer.addHeal((_arg_1.actionResult.hp * -1));
                                };
                            };
                        }
                        else
                        {
                            if (_local_8[0] == "p")
                            {
                                if (_local_8[1] == this.rootClass.sfc.myUserId)
                                {
                                    if (_arg_1.actionResult.hp >= 0)
                                    {
                                        this.rootClass.bAnalyzer.addReceived(_arg_1.actionResult.hp);
                                    }
                                    else
                                    {
                                        this.rootClass.bAnalyzer.addHeal((_arg_1.actionResult.hp * -1));
                                    };
                                };
                            };
                        };
                    };
                };
                if (_arg_1.actionResult.typ == "d")
                {
                    this.actionResultsAura.push(_arg_1.actionResult);
                    (_local_2 = this.rootClass.copyObj(_arg_1.actionResult));
                    (_local_2.a = [this.rootClass.copyObj(_arg_1.actionResult)]);
                }
                else
                {
                    this.aggroMap(_arg_1.actionResult.cInf, _arg_1.actionResult.tInf, (_arg_1.actionResult.hp >= 0));
                    _local_9 = _arg_1.actionResult.cInf.split(":");
                    _local_10 = _arg_1.actionResult.tInf.split(":");
                    (_local_3 = _local_9[0]);
                    (_local_4 = int(_local_9[1]));
                    (_local_5 = _local_10[0]);
                    (_local_6 = int(_local_10[1]));
                    (_local_2 = this.rootClass.copyObj(_arg_1.actionResult));
                    (_local_2.a = [this.rootClass.copyObj(_arg_1.actionResult)]);
                    if (((_local_3 == "p") && (_local_4 == this.rootClass.sfc.myUserId)))
                    {
                        this.showActionResult(_local_2, _local_2.actID);
                    }
                    else
                    {
                        this.showIncomingAttackResult(_local_2);
                    };
                };
            };
            if (_arg_1.iRes == 0)
            {
                switch (_arg_1.actionResult.cInf.split(":")[0])
                {
                    case "p":
                        this.showActionResult(null, _arg_1.actID);
                        return;
                };
            };
        }

        public function handleSARS(_arg_1:Object):void
        {
            var _local_3:String;
            var _local_4:int;
            var _local_7:String;
            var _local_8:Array;
            var _local_9:Object;
            var _local_10:Array;
            var _local_11:int;
            var _local_2:Object = {};
            _local_3 = "";
            _local_4 = -1;
            var _local_5:* = "";
            var _local_6:int = -1;
            _local_7 = _arg_1.cInf;
            (_local_7 = _arg_1.cInf);
            _local_8 = _local_7.split(":");
            (_local_3 = _local_8[0]);
            (_local_4 = int(_local_8[1]));
            _local_9 = {};
            if (_arg_1.iRes == 1)
            {
                _local_10 = [];
                _local_11 = 0;
                while (_local_11 < _arg_1.a.length)
                {
                    if (this.rootClass.bAnalyzer)
                    {
                        if (this.rootClass.bAnalyzer.isRunning)
                        {
                            if (_local_3 == "p")
                            {
                                if (_local_4 == this.rootClass.sfc.myUserId)
                                {
                                    if (_arg_1.a[_local_11].hp >= 0)
                                    {
                                        this.rootClass.bAnalyzer.addDamage(_arg_1.a[_local_11].hp);
                                    }
                                    else
                                    {
                                        this.rootClass.bAnalyzer.addHeal((_arg_1.a[_local_11].hp * -1));
                                    };
                                };
                            }
                            else
                            {
                                if (_arg_1.a[_local_11].tInf.split(":")[0] == "p")
                                {
                                    if (_arg_1.a[_local_11].tInf.split(":")[1] == this.rootClass.sfc.myUserId)
                                    {
                                        if (_arg_1.a[_local_11].hp >= 0)
                                        {
                                            this.rootClass.bAnalyzer.addReceived(_arg_1.a[_local_11].hp);
                                        }
                                        else
                                        {
                                            this.rootClass.bAnalyzer.addHeal((_arg_1.a[_local_11].hp * -1));
                                        };
                                    };
                                };
                            };
                        };
                    };
                    (_local_9 = _arg_1.a[_local_11]);
                    this.aggroMap(_local_7, _local_9.tInf, (_local_9.hp >= 0));
                    _local_11++;
                };
                if (((_local_3 == "p") && (_local_4 == this.rootClass.sfc.myUserId)))
                {
                    this.showActionResult(this.rootClass.copyObj(_arg_1), _arg_1.actID);
                }
                else
                {
                    this.showIncomingAttackResult(this.rootClass.copyObj(_arg_1));
                };
            };
            if (_arg_1.iRes == 0)
            {
                switch (_local_7.split(":")[0])
                {
                    case "p":
                        this.showActionResult(null, _arg_1.actID);
                        return;
                };
            };
        }

        public function isNotAuto(_arg_1:*):Boolean
        {
            return ((_arg_1.auto == null) || ((!(_arg_1.auto == null)) && (_arg_1.auto == false)));
        }

        public function getActionResult(actionObj:*, targets:*):*
        {
            var xtArr:* = undefined;
            var cmd:* = undefined;
            var tgtStr:String;
            var tAvt:Avatar;
            var i:int;
            var now:Number;
            var icon:* = undefined;
            xtArr = [];
            cmd = "gar";
            tgtStr = "";
            i = 0;
            xtArr.push(this.actionID);
            if (targets.length > 0)
            {
                i = 0;
                while (i < targets.length)
                {
                    (tAvt = targets[i].avt);
                    if (i > 0)
                    {
                        (tgtStr = (tgtStr + ","));
                    };
                    (tgtStr = (tgtStr + (actionObj.ref + ">")));
                    if (tAvt.npcType == "monster")
                    {
                        (tgtStr = (tgtStr + ("m:" + tAvt.objData.MonMapID)));
                    };
                    if (tAvt.npcType == "player")
                    {
                        (tgtStr = (tgtStr + ("p:" + tAvt.uid)));
                    };
                    i = (i + 1);
                };
            }
            else
            {
                (tgtStr = (tgtStr + (actionObj.ref + ">")));
            };
            xtArr.push(tgtStr);
            if (actionObj.ref == "i1")
            {
                xtArr.push(actionObj.sArg1);
            };
            xtArr.push("wvz");
            this.rootClass.sfc.sendXtMessage("zm", cmd, xtArr, "str", 1);
            if (((!(this.map.getAction == null)) && (this.map.getAction == true)))
            {
                try
                {
                    this.map.sendAction(actionObj.ref);
                }
                catch(e:Error)
                {
                    trace(("[Combat] ERR getActionResult sendAction: " + e.message));
                };
            };
            now = new Date().getTime();
            (actionObj.lock = true);
            (actionObj.actID = this.actionID);
            this.actionID++;
            if (this.actionID > this.actionIDLimit)
            {
                (this.actionID = 0);
            };
            (actionObj.lastTS = actionObj.ts);
            (actionObj.ts = now);
            if (this.isNotAuto(actionObj))
            {
                if (actionObj.ref == "i1")
                {
                    this.globalCoolDownExcept(actionObj);
                    (this.potionAckActID = actionObj.actID);
                    (this.potionAckN = this.rootClass.sfc.sentCount);
                    (this.potionAckAt = getTimer());
                    this.potionAckTimer.reset();
                    this.potionAckTimer.start();
                    this.pulseActionIcon(actionObj);
                }
                else
                {
                    this.coolDownAct(actionObj);
                    this.globalCoolDownExcept(actionObj);
                };
                if (((!(this.autoActionTimer.running)) && (actionObj.tgt == "h")))
                {
                    this.testAction(this.getAutoAttack());
                };
            }
            else
            {
                if (this.rootClass.litePreference.data.bSkillCD)
                {
                    this.coolDownAct(actionObj);
                }
                else
                {
                    i = 0;
                    while (i < this.actionMap.length)
                    {
                        if (this.actionMap[i] == actionObj.ref)
                        {
                            icon = MovieClip(this.rootClass.ui.mcInterface.actBar.getChildByName(("i" + (i + 1))));
                            if (icon.bg.currentLabel != "pulse")
                            {
                                icon.bg.gotoAndPlay("pulse");
                            };
                        };
                        i = (i + 1);
                    };
                };
                (this.actionReady = false);
            };
        }

        public function showActionResult(actionResult:*, actID:*):*
        {
            var dat:* = undefined;
            var actObj:* = undefined;
            var potionAcked:Boolean;
            var originTS:* = undefined;
            var returnTS:* = undefined;
            var latency:* = undefined;
            var cd:* = undefined;
            var aacd:* = undefined;
            dat = new Date();
            actObj = this.getActionByActID(actID);
            potionAcked = false;
            if (actObj != null)
            {
                (actObj.lock = false);
                (actObj.actID = -1);
                if (((actObj.ref == "i1") && (actID == this.potionAckActID)))
                {
                    this.potionAckTimer.reset();
                    (this.potionAckActID = -1);
                    (potionAcked = true);
                    this.stopPulseActionIcon(actObj);
                };
                originTS = actObj.ts;
                returnTS = dat.getTime();
                latency = int(((returnTS - originTS) / 2));
                if (actObj.typ == "aa")
                {
                    cd = Math.round((actObj.cd * (1 - Math.min(Math.max(this.myAvatar.dataLeaf.sta.$tha, -1), 0.5))));
                    aacd = (cd - int((returnTS - originTS)));
                    if (aacd > cd)
                    {
                        (aacd = cd);
                    };
                    if (aacd < (cd - 100))
                    {
                        (aacd = (cd - 100));
                    };
                    (this.autoActionTimer.delay = aacd);
                    this.autoActionTimer.reset();
                    this.autoActionTimer.start();
                };
                if (actionResult == null)
                {
                    (actObj.ts = actObj.lastTS);
                    if (potionAcked)
                    {
                        this.rootClass.chatF.pushMsg("warning", "Your potion could not be used. Please try again.", "SERVER", "", 0);
                    };
                }
                else
                {
                    (actObj.ts = Math.max(int((returnTS - latency)), (originTS + this.minLatencyOneWay)));
                    this.unlockActionsExcept(actObj);
                    this.rootClass.updateActionObjIcon(actObj);
                    if (actObj.ref == "i1")
                    {
                        this.coolDownAct(actObj);
                    };
                };
            };
            if (actionResult != null)
            {
                this.playActionSound(actionResult);
                if (actionResult.type != "none")
                {
                    try
                    {
                        if (this.actionResults.length > 30)
                        {
                            this.actionResults.shift();
                        };
                    }
                    catch(e:Error)
                    {
                        trace(("[Combat] ERR showActionResult: " + e.message));
                    };
                    this.actionResults.push(actionResult);
                };
            };
        }

        public function onPotionAckTimeout(_arg_1:TimerEvent):void
        {
            var _local_2:*;
            var _local_3:Object;
            if (this.potionAckActID < 0)
            {
                return;
            };
            _local_2 = this.rootClass.sfc;
            if ((((_local_2.resuming) || (!(_local_2.taken(this.potionAckN)))) || ((this.potionAckAt <= _local_2.resumedAt) && ((getTimer() - _local_2.resumedAt) < 3000))))
            {
                this.potionAckTimer.reset();
                this.potionAckTimer.start();
                return;
            };
            _local_3 = this.getActionByRef("i1");
            if (_local_3 != null)
            {
                if (((_local_3.lock) && (_local_3.actID == this.potionAckActID)))
                {
                    (_local_3.lock = false);
                    (_local_3.ts = _local_3.lastTS);
                    (_local_3.actID = -1);
                    this.rootClass.updateActionObjIcon(_local_3);
                    this.rootClass.chatF.pushMsg("warning", "Your potion could not be used. Please try again.", "SERVER", "", 0);
                };
                this.stopPulseActionIcon(_local_3);
            };
            (this.potionAckActID = -1);
        }

        public function showIncomingAttackResult(_arg_1:Object):void
        {
            this.playActionSound(_arg_1);
            this.actionResultsMon.push(_arg_1);
        }

        public function playActionSound(_arg_1:Object):void
        {
            var _local_2:Object;
            if (((_arg_1.a.length > 0) && (!(_arg_1.a[0].type == null))))
            {
                _local_2 = _arg_1.a[0];
                switch (_local_2.type)
                {
                    case "hit":
                        if (_local_2.hp >= 0)
                        {
                            if (Math.random() < 0.5)
                            {
                                this.rootClass.mixer.playSound("Hit1");
                            }
                            else
                            {
                                this.rootClass.mixer.playSound("Hit2");
                            };
                        }
                        else
                        {
                            this.rootClass.mixer.playSound("Heal");
                        };
                        return;
                    case "crit":
                        if (_local_2.hp >= 0)
                        {
                            this.rootClass.mixer.playSound("Hit3");
                        }
                        else
                        {
                            this.rootClass.mixer.playSound("Heal");
                        };
                        return;
                    case "miss":
                        this.rootClass.mixer.playSound("Miss");
                        return;
                    case "none":
                        this.rootClass.mixer.playSound("Good");
                        return;
                };
            };
        }

        public function showActionImpact(_arg_1:*):*
        {
            var _local_2:MovieClip;
            var _local_3:*;
            var _local_4:*;
            var _local_5:String;
            var _local_6:int;
            var _local_8:Array;
            var _local_10:int;
            var _local_11:TextFormat;
            var _local_12:int;
            var _local_13:Array;
            var _local_14:Object;
            var _local_15:Array;
            var _local_16:Avatar;
            if (this.rootClass.litePreference.data.bDisDmgDisplay)
            {
                return;
            };
            _local_3 = null;
            _local_4 = null;
            _local_5 = "";
            _local_6 = 0;
            var _local_7:Array = ["GOOD", "GREAT!", "MASSIVE!!"];
            _local_8 = [0xFFFFFF, 0xFFFFFF, 0xFFFFFF];
            var _local_9:Array = [2381688, 0, 0];
            _local_10 = 0;
            _local_11 = new TextFormat();
            _local_12 = 0;
            _local_13 = _arg_1.a;
            _local_14 = {};
            _local_12 = 0;
            while (_local_12 < _local_13.length)
            {
                (_local_14 = _local_13[_local_12]);
                _local_15 = _local_14.tInf.split(":");
                (_local_5 = _local_15[0]);
                (_local_6 = int(_local_15[1]));
                switch (_local_5)
                {
                    case "p":
                        if (this.avatars[_local_6] != null)
                        {
                            (_local_2 = this.avatars[_local_6].pMC);
                        };
                        break;
                    case "m":
                        _local_16 = this.getMonster(_local_6);
                        if (_local_16 != null)
                        {
                            (_local_2 = _local_16.pMC);
                        };
                        break;
                };
                if ((((!(_local_2 == null)) && (!(_local_2.pAV == null))) && (!(_local_2.pAV.dataLeaf == null))))
                {
                    switch (_local_14.type)
                    {
                        case "hit":
                            (_local_4 = new hitDisplay());
                            (_local_4.t.ti.autoSize = "center");
                            if (_local_14.hp >= 0)
                            {
                                (_local_10 = 0);
                                (_local_4.t.ti.text = _local_14.hp);
                                (_local_4.t.ti.textColor = _local_8[_local_10]);
                                (_local_4.t.ti.filters = [this.dmgGlowHit]);
                                _local_4.t.ti.setTextFormat(_local_11);
                            }
                            else
                            {
                                (_local_4.t.ti.text = (("+" + -(_local_14.hp)) + "+"));
                                (_local_4.t.ti.textColor = 65450);
                            };
                            this.wound(_local_2, "damage");
                            break;
                        case "crit":
                            (_local_4 = new critDisplay());
                            (_local_4.t.ti.autoSize = "center");
                            if (_local_14.hp > 0)
                            {
                                (_local_4.t.ti.text = _local_14.hp);
                                (_local_4.t.ti.textColor = 16750916);
                                (_local_4.t.ti.filters = [this.dmgGlowCrit]);
                            }
                            else
                            {
                                (_local_4.t.ti.text = -(_local_14.hp));
                                (_local_4.t.ti.textColor = 65450);
                            };
                            this.wound(_local_2, "damage");
                            break;
                        case "miss":
                            (_local_4 = new avoidDisplay());
                            (_local_4.t.ti.text = "Miss!");
                            break;
                        case "dodge":
                            (_local_4 = new avoidDisplay());
                            (_local_4.t.ti.text = "Dodge!");
                            if (this.isMoveOK(_local_2.pAV.dataLeaf))
                            {
                                _local_2.queueAnim("Dodge");
                            };
                            break;
                        case "parry":
                            (_local_4 = new avoidDisplay());
                            (_local_4.t.ti.text = "Parry!");
                            if (this.isMoveOK(_local_2.pAV.dataLeaf))
                            {
                                _local_2.queueAnim("Dodge");
                            };
                            break;
                        case "block":
                            (_local_4 = new avoidDisplay());
                            (_local_4.t.ti.text = "Block!");
                            if (this.isMoveOK(_local_2.pAV.dataLeaf))
                            {
                                _local_2.queueAnim("Block");
                            };
                            break;
                        case "none":
                    };
                    if (_local_4 != null)
                    {
                        _local_2.addChild(_local_4);
                        (_local_4.x = _local_2.mcChar.x);
                        (_local_4.y = (_local_2.pname.y + 10));
                    };
                    if (_local_3 != null)
                    {
                        _local_2.addChild(_local_3);
                        (_local_3.x = _local_2.mcChar.x);
                        (_local_3.y = (_local_2.pname.y + (_local_2.mcChar.height / 2)));
                    };
                };
                _local_12++;
            };
        }

        public function showAuraImpact(_arg_1:*):*
        {
            var _local_2:MovieClip;
            var _local_3:Array;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            if (this.rootClass.litePreference.data.bDisDmgDisplay)
            {
                return;
            };
            _local_3 = _arg_1.tInf.split(":");
            _local_4 = _local_3[0];
            _local_5 = int(_local_3[1]);
            _local_6 = null;
            switch (_local_4)
            {
                case "p":
                    if ((((!(this.avatars[_local_5] == null)) && ("pMC" in this.avatars[_local_5])) && (!(this.avatars[_local_5].pMC == null))))
                    {
                        (_local_2 = this.avatars[_local_5].pMC);
                    };
                    break;
                case "m":
                    if ((((!(this.getMonster(_local_5) == null)) && ("pMC" in this.getMonster(_local_5))) && (!(this.getMonster(_local_5).pMC == null))))
                    {
                        (_local_2 = this.getMonster(_local_5).pMC);
                    };
                    break;
            };
            if (_local_2 != null)
            {
                (_local_6 = new dotDisplay());
                (_local_6.hpDisplay = _arg_1.hp);
                _local_6.init();
                _local_2.addChild(_local_6);
                (_local_6.x = _local_2.mcChar.x);
                (_local_6.y = (_local_2.pname.y + 10));
            };
        }

        public function showAuraChange(resObj:Object, tAvt:Avatar, tLeaf:Object):*
        {
            var tMC:MovieClip;
            var actionDamage:* = undefined;
            var cLeaf:Object;
            var i:int;
            var nc:int;
            var gap:int;
            var child:DisplayObject;
            var cTyp:String;
            var cID:int;
            var tTyp:String;
            var tID:int;
            var aura:Object;
            var existingAura:Object;
            var dateObj:Date;
            var isOK:Boolean;
            var tFilters:Array;
            var tFilter:* = undefined;
            var cInfParts2:Array;
            var auras:* = undefined;
            var sCatA:String;
            var ai:* = undefined;
            var actObj:* = undefined;
            var icon1:* = undefined;
            var mineMoving:Boolean;
            var sCatR:String;
            var filterIndex:int;
            tMC = tAvt.pMC;
            actionDamage = null;
            var cAvt:Avatar;
            cLeaf = null;
            if (tMC != null)
            {
                i = 0;
                nc = tMC.numChildren;
                gap = 1;
                if (resObj.cInf != null)
                {
                    cInfParts2 = resObj.cInf.split(":");
                    (cTyp = String(cInfParts2[0]));
                    (cID = int(cInfParts2[1]));
                    switch (cTyp)
                    {
                        case "p":
                            (cAvt = this.getAvatarByUserID(cID));
                            (cLeaf = this.getUoLeafById(cID));
                            break;
                        case "m":
                            (cAvt = this.getMonster(cID));
                            (cLeaf = this.monTree[cID]);
                            break;
                    };
                };
                if (resObj.auras != null)
                {
                    (gap = resObj.auras.length);
                };
                i = 0;
                while (i < nc)
                {
                    (child = tMC.getChildAt(i));
                    if ((((!(child == null)) && (!(child.toString() == null))) && (child.toString().indexOf("auraDisplay") > -1)))
                    {
                        (child.y = (child.y - (int((child.height + 3)) * gap)));
                    };
                    i = (i + 1);
                };
                aura = {};
                existingAura = {};
                dateObj = new Date();
                isOK = true;
                if (tLeaf.auras == null)
                {
                    (tLeaf.auras = []);
                };
                if (tLeaf.passives == null)
                {
                    (tLeaf.passives = []);
                };
                switch (resObj.cmd)
                {
                    case "aura+":
                    case "aura++":
                    case "aura+p":
                        i = 0;
                        while (i < resObj.auras.length)
                        {
                            (aura = resObj.auras[i]);
                            if (cLeaf != null)
                            {
                                (aura.casterType = ((cLeaf.MonID != null) ? "m" : "p"));
                                (aura.casterId = ((cLeaf.MonID != null) ? cLeaf.MonMapID : cLeaf.entID));
                            }
                            else
                            {
                                (aura.casterType = null);
                                (aura.casterId = null);
                            };
                            if (resObj.cmd == "aura+p")
                            {
                                (aura.passive = true);
                            }
                            else
                            {
                                (aura.passive = false);
                            };
                            if (!aura.passive)
                            {
                                if (aura.t != null)
                                {
                                    (aura.ts = dateObj.getTime());
                                };
                                if (((((tAvt == this.myAvatar) || (tAvt == this.myAvatar.target)) || ((!(tLeaf.targets == null)) && (!(tLeaf.targets[this.rootClass.sfc.myUserId] == null)))) || (resObj.cmd == "aura++")))
                                {
                                    if (aura.potionType != null)
                                    {
                                        if (aura.potionType.toLowerCase() == "tonic")
                                        {
                                            (tAvt.objData.Tonic = true);
                                        };
                                        if (aura.potionType.toLowerCase() == "elixir")
                                        {
                                            (tAvt.objData.Elixir = true);
                                        };
                                    };
                                    if (aura.nam == "Safeguard")
                                    {
                                        if (tAvt == this.myAvatar)
                                        {
                                            (this.rootClass.ui.mcPortrait.HP.strIntHP.text = ((String(tAvt.dataLeaf.intHP) + " +") + String(aura.val)));
                                        };
                                        if (tAvt == this.myAvatar.target)
                                        {
                                            (this.rootClass.ui.mcPortraitTarget.HP.strIntHP.text = ((String(tAvt.dataLeaf.intHP) + " +") + String(aura.val)));
                                        };
                                        (tAvt.dataLeaf.intSG = aura.val);
                                    };
                                    if (aura.nam == "Skill Locked")
                                    {
                                        ai = 0;
                                        while (ai < this.actions.active.length)
                                        {
                                            actObj = this.actions.active[ai];
                                            if (actObj)
                                            {
                                                if (actObj.nam == aura.val)
                                                {
                                                    icon1 = this.rootClass.ui.mcInterface.actBar.getChildByName(("i" + (ai + 1)));
                                                    (icon1.actObj.skillLock = true);
                                                };
                                            };
                                            ai++;
                                        };
                                    };
                                    if (!((this.rootClass.litePreference.data.bAuras) && (this.rootClass.litePreference.data.dOptions["disAuraText"])))
                                    {
                                        (actionDamage = new auraDisplay());
                                        (actionDamage.t.ti.text = (aura.nam + "!"));
                                        if (aura.nam == "Spirit Power")
                                        {
                                            (actionDamage.t.ti.text = ((aura.nam + " ") + aura.val));
                                        };
                                        tMC.addChild(actionDamage);
                                        (actionDamage.x = ((tMC.mcChar.scaleX < 0) ? 35 : (-(actionDamage.t.ti.textWidth) - 35)));
                                        (actionDamage.y = ((tMC.pname.y + 25) + ((actionDamage.height + 3) * i)));
                                    };
                                    if (aura.fx != null)
                                    {
                                        if (((!(this.rootClass.litePreference.data.bDisAuraAnim)) || (((this.rootClass.litePreference.data.bDisAuraAnim) && (tAvt == this.myAvatar)) && (this.rootClass.litePreference.data.dOptions["auraAnimSelf"]))))
                                        {
                                            this.addAuraFX(tMC, aura.fx);
                                        };
                                    };
                                };
                                if (aura.s != null)
                                {
                                    switch (aura.s)
                                    {
                                        case "s":
                                            if (tMC.mcChar.currentLabel != "Fall")
                                            {
                                                tMC.clearQueue();
                                                tMC.mcChar.gotoAndPlay("Fall");
                                            };
                                            break;
                                    };
                                };
                                sCatA = this.auraCatOf(aura);
                                if (sCatA != "")
                                {
                                    (isOK = true);
                                    for each (var _local_7:* in tLeaf.auras)
                                    {
                                        existingAura = _local_7;
                                        _local_7;
                                        try
                                        {
                                            if (((!(existingAura == aura)) && (this.auraCatOf(existingAura) == sCatA)))
                                            {
                                                if (((sCatA == "stone") || (sCatA == "paralyze")))
                                                {
                                                    if (existingAura.catTinted == true)
                                                    {
                                                        (isOK = false);
                                                    };
                                                }
                                                else
                                                {
                                                    (isOK = false);
                                                };
                                            };
                                        }
                                        catch(e:Error)
                                        {
                                            trace(("[Combat] ERR applyAuras: " + e));
                                        };
                                    };
                                    if (isOK)
                                    {
                                        switch (sCatA)
                                        {
                                            case "paralyze":
                                            case "stone":
                                                try
                                                {
                                                    mineMoving = (((!(tMC.pAV == null)) && (tMC.pAV.isMyAvatar)) && ((("walking" in tMC) && (tMC.walking)) || (("steering" in tMC) && (tMC.steering))));
                                                    if ((("stopWalking" in tMC) && (tMC.stopWalking is Function)))
                                                    {
                                                        tMC.stopWalking();
                                                    };
                                                    if (mineMoving)
                                                    {
                                                        this.steerSend(int(tMC.x), int(tMC.y));
                                                    };
                                                }
                                                catch(eSW:Error)
                                                {
                                                };
                                                tMC.modulateColor(this.statusStoneCT, "+");
                                                tMC.mcChar.stop();
                                                (aura.catTinted = true);
                                                break;
                                            case "clean":
                                                (tFilters = tMC.mcChar.filters);
                                                tFilters.push(this.dmgGlowClean);
                                                (tMC.mcChar.filters = tFilters);
                                                break;
                                        };
                                    };
                                };
                                if (((!(aura.animOn == null)) && ((cLeaf == null) || (cLeaf.intState == 2))))
                                {
                                    if (aura.animOn.indexOf("fadeFX:") > -1)
                                    {
                                        this.removeAuraFX(tMC, aura.animOn.split(":")[1], "fade");
                                    }
                                    else
                                    {
                                        if (aura.animOn.indexOf("useFX:") > -1)
                                        {
                                            this.removeAuraFX(tMC, aura.animOn.split(":")[1], "use");
                                        }
                                        else
                                        {
                                            if (aura.animOn.indexOf("removeFX:") > -1)
                                            {
                                                this.removeAuraFX(tMC, aura.animOn.split(":")[1]);
                                            }
                                            else
                                            {
                                                tMC.mcChar.gotoAndPlay(aura.animOn);
                                            };
                                        };
                                    };
                                };
                                if (aura.msgOn != null)
                                {
                                    if (aura.msgOn.charAt(0) == "@")
                                    {
                                        if (tAvt == this.myAvatar)
                                        {
                                            this.rootClass.addUpdate(aura.msgOn.substr(1));
                                        };
                                    }
                                    else
                                    {
                                        this.rootClass.addUpdate(aura.msgOn);
                                    };
                                };
                                if (aura.isNew)
                                {
                                    tLeaf.auras.push(aura);
                                }
                                else
                                {
                                    this.updateAuraData(cLeaf, aura, tLeaf);
                                };
                            }
                            else
                            {
                                tLeaf.passives.push(aura);
                            };
                            i = (i + 1);
                        };
                        return;
                    case "aura-":
                    case "aura--":
                        auras = [];
                        if (resObj.auras != null)
                        {
                            (auras = resObj.auras);
                        }
                        else
                        {
                            if (resObj.aura != null)
                            {
                                (auras = [resObj.aura]);
                            };
                        };
                        i = 0;
                        while (i < auras.length)
                        {
                            (aura = auras[i]);
                            if (this.removeAura(aura, tLeaf, tMC))
                            {
                                if (((((tAvt == this.myAvatar) || (tAvt == this.myAvatar.target)) || ((!(tLeaf.targets == null)) && (!(tLeaf.targets[this.rootClass.sfc.myUserId] == null)))) || (resObj.cmd == "aura--")))
                                {
                                    if (!((this.rootClass.litePreference.data.bAuras) && (this.rootClass.litePreference.data.dOptions["disAuraText"])))
                                    {
                                        (actionDamage = new auraDisplay());
                                        (actionDamage.t.ti.text = (("*" + aura.nam) + " fades*"));
                                        (actionDamage.t.ti.textColor = 0x999999);
                                        tMC.addChild(actionDamage);
                                        (actionDamage.x = ((tMC.mcChar.scaleX < 0) ? 35 : (-(actionDamage.t.ti.textWidth) - 35)));
                                        (actionDamage.y = (tMC.pname.y + 25));
                                    };
                                };
                                if (aura.potionType != null)
                                {
                                    if (aura.potionType.toLowerCase() == "tonic")
                                    {
                                        (tAvt.objData.Tonic = false);
                                    };
                                    if (aura.potionType.toLowerCase() == "elixir")
                                    {
                                        (tAvt.objData.Elixir = false);
                                    };
                                };
                                if (aura.nam == "Safeguard")
                                {
                                    if (tAvt == this.myAvatar)
                                    {
                                        (this.rootClass.ui.mcPortrait.HP.strIntHP.text = String(tAvt.dataLeaf.intHP));
                                    };
                                    if (tAvt == this.myAvatar.target)
                                    {
                                        (this.rootClass.ui.mcPortraitTarget.HP.strIntHP.text = String(tAvt.dataLeaf.intHP));
                                    };
                                    (tAvt.dataLeaf.intSG = 0);
                                };
                                if (aura.s != null)
                                {
                                    switch (aura.s)
                                    {
                                        case "s":
                                            if (tMC.mcChar.currentLabel == "Fall")
                                            {
                                                if (this.isStatusGone("s", tLeaf))
                                                {
                                                    tMC.mcChar.gotoAndPlay("Getup");
                                                };
                                            };
                                            break;
                                    };
                                };
                                sCatR = this.auraCatOf(aura);
                                if (sCatR != "")
                                {
                                    (isOK = true);
                                    for each (_local_7 in tLeaf.auras)
                                    {
                                        existingAura = _local_7;
                                        _local_7;
                                        try
                                        {
                                            if (this.auraCatOf(existingAura) == sCatR)
                                            {
                                                (isOK = false);
                                                if (((aura.catTinted == true) && (!(existingAura.catTinted == true))))
                                                {
                                                    (existingAura.catTinted = true);
                                                    (aura.catTinted = false);
                                                };
                                            };
                                        }
                                        catch(e:Error)
                                        {
                                            trace(("[Combat] ERR applyAuras: " + e.message));
                                        };
                                    };
                                    if (isOK)
                                    {
                                        switch (sCatR)
                                        {
                                            case "paralyze":
                                            case "stone":
                                                if (aura.catTinted == true)
                                                {
                                                    tMC.modulateColor(this.statusStoneCT, "-");
                                                    tMC.mcChar.play();
                                                };
                                                break;
                                            case "clean":
                                                (tFilters = tMC.mcChar.filters);
                                                filterIndex = 0;
                                                while (filterIndex < tFilters.length)
                                                {
                                                    (tFilter = tFilters[filterIndex]);
                                                    if (((tFilter is GlowFilter) && (GlowFilter(tFilter).color == 0xFFFFFF)))
                                                    {
                                                        tFilters.splice(filterIndex, 1);
                                                        filterIndex--;
                                                    };
                                                    filterIndex = (filterIndex + 1);
                                                };
                                                (tMC.mcChar.filters = tFilters);
                                                break;
                                        };
                                    };
                                };
                                if (aura.nam == "Skill Locked")
                                {
                                    ai = 0;
                                    while (ai < this.actions.active.length)
                                    {
                                        (actObj = this.actions.active[ai]);
                                        if (actObj)
                                        {
                                            if (actObj.nam == aura.val)
                                            {
                                                (icon1 = this.rootClass.ui.mcInterface.actBar.getChildByName(("i" + (ai + 1))));
                                                (icon1.actObj.skillLock = false);
                                                (icon1.cnt.alpha = 1);
                                            };
                                        };
                                        ai++;
                                    };
                                };
                                if (aura.animOff != null)
                                {
                                    tMC.mcChar.gotoAndPlay(aura.animOff);
                                };
                                if (aura.msgOff != null)
                                {
                                    if (aura.msgOff.charAt(0) == "@")
                                    {
                                        if (tAvt == this.myAvatar)
                                        {
                                            this.rootClass.addUpdate(aura.msgOff.substr(1));
                                        };
                                    }
                                    else
                                    {
                                        this.rootClass.addUpdate(aura.msgOff);
                                    };
                                };
                            };
                            i = (i + 1);
                        };
                        return;
                    case "aura*":
                        (actionDamage = new auraDisplay());
                        (actionDamage.t.ti.text = "* IMMUNE *");
                        tMC.addChild(actionDamage);
                        (actionDamage.x = ((tMC.mcChar.scaleX < 0) ? 35 : (-(actionDamage.t.ti.textWidth) - 35)));
                        (actionDamage.y = ((tMC.pname.y + 25) + ((actionDamage.height + 3) * i)));
                        return;
                };
            };
        }

        private function auraDataOnly(resObj:Object, tLeaf:Object, cLeaf:Object=null):void
        {
            var i:int;
            var j:int;
            var aura:Object;
            var dateObj:Date;
            var rem:Array;
            if (((tLeaf == null) || (resObj == null)))
            {
                return;
            };
            try
            {
                if (tLeaf.auras == null)
                {
                    (tLeaf.auras = []);
                };
                if (tLeaf.passives == null)
                {
                    (tLeaf.passives = []);
                };
                dateObj = new Date();
                switch (resObj.cmd)
                {
                    case "aura+":
                    case "aura++":
                        if (resObj.auras == null)
                        {
                            return;
                        };
                        i = 0;
                        while (i < resObj.auras.length)
                        {
                            (aura = resObj.auras[i]);
                            (aura.passive = false);
                            if (cLeaf != null)
                            {
                                (aura.casterType = ((cLeaf.MonID != null) ? "m" : "p"));
                                (aura.casterId = ((cLeaf.MonID != null) ? cLeaf.MonMapID : cLeaf.entID));
                            }
                            else
                            {
                                (aura.casterType = null);
                                (aura.casterId = null);
                            };
                            if (aura.t != null)
                            {
                                (aura.ts = dateObj.getTime());
                            };
                            if (aura.isNew)
                            {
                                tLeaf.auras.push(aura);
                            }
                            else
                            {
                                this.updateAuraData(cLeaf, aura, tLeaf);
                            };
                            i = (i + 1);
                        };
                        break;
                    case "aura+p":
                        if (resObj.auras == null)
                        {
                            return;
                        };
                        i = 0;
                        while (i < resObj.auras.length)
                        {
                            (aura = resObj.auras[i]);
                            (aura.passive = true);
                            if (cLeaf != null)
                            {
                                (aura.casterType = ((cLeaf.MonID != null) ? "m" : "p"));
                                (aura.casterId = ((cLeaf.MonID != null) ? cLeaf.MonMapID : cLeaf.entID));
                            }
                            else
                            {
                                (aura.casterType = null);
                                (aura.casterId = null);
                            };
                            tLeaf.passives.push(aura);
                            i = (i + 1);
                        };
                        break;
                    case "aura-":
                    case "aura--":
                        rem = ((resObj.auras != null) ? resObj.auras : ((resObj.aura != null) ? [resObj.aura] : []));
                        i = 0;
                        while (i < rem.length)
                        {
                            j = 0;
                            while (j < tLeaf.auras.length)
                            {
                                if (((!(tLeaf.auras[j] == null)) && (tLeaf.auras[j].nam == rem[i].nam)))
                                {
                                    tLeaf.auras.splice(j, 1);
                                    break;
                                };
                                j = (j + 1);
                            };
                            j = 0;
                            while (j < tLeaf.passives.length)
                            {
                                if (((!(tLeaf.passives[j] == null)) && (tLeaf.passives[j].nam == rem[i].nam)))
                                {
                                    tLeaf.passives.splice(j, 1);
                                    break;
                                };
                                j = (j + 1);
                            };
                            i = (i + 1);
                        };
                        break;
                };
            }
            catch(eDO:Error)
            {
                trace(("[Combat] ERR auraDataOnly: " + eDO.message));
            };
        }

        public function updateAuraData(_arg_1:Object, _arg_2:Object, _arg_3:Object):void
        {
            var _local_4:String;
            var _local_5:*;
            var _local_6:Object;
            _local_4 = (((!(_arg_1 == null)) && (!(_arg_1.MonID == null))) ? "m" : "p");
            _local_5 = ((_arg_1 != null) ? ((_arg_1.MonID != null) ? _arg_1.MonMapID : _arg_1.entID) : null);
            for each (var _local_9:* in _arg_3.auras)
            {
                _local_6 = _local_9;
                _local_9;
                if ((((_local_6.nam == _arg_2.nam) && (_local_6.casterType == _local_4)) && (_local_6.casterId == _local_5)))
                {
                    (_local_6.dur = _arg_2.dur);
                    (_local_6.val = _arg_2.val);
                };
            };
        }

        public function hudAuraSync(_arg_1:Object):void
        {
            var _local_2:String;
            var _local_3:Boolean;
            var _local_4:Boolean;
            var _local_5:Array;
            var _local_6:Array;
            var _local_7:Object;
            var _local_8:Object;
            var _local_9:int;
            var _local_10:Object;
            var _local_11:Object;
            var _local_12:Number;
            if (((_arg_1 == null) || (_arg_1.tInf == null)))
            {
                return;
            };
            _local_2 = String(_arg_1.cmd);
            _local_3 = ((_local_2 == "aura+") || (_local_2 == "aura++"));
            _local_4 = (_local_2 == "aura=");
            if (((((!(_local_3)) && (!(_local_4))) && (!(_local_2 == "aura-"))) && (!(_local_2 == "aura--"))))
            {
                return;
            };
            _local_5 = ((_arg_1.auras != null) ? _arg_1.auras : ((_arg_1.aura != null) ? [_arg_1.aura] : null));
            if (_local_5 == null)
            {
                return;
            };
            _local_6 = String(_arg_1.tInf).split(":");
            _local_7 = ((_local_6[0] == "m") ? this.monTree[int(_local_6[1])] : this.getUoLeafById(int(_local_6[1])));
            if (_local_7 == null)
            {
                return;
            };
            if ((((_local_6[0] == "m") && (!(_local_7.intState == null))) && (int(_local_7.intState) == 0)))
            {
                return;
            };
            _local_8 = _local_7.hudAuras;
            if (_local_8 == null)
            {
                (_local_8 = (_local_7.hudAuras = {}));
            };
            (_local_7.hudAurasV = (int(_local_7.hudAurasV) + 1));
            _local_9 = getTimer();
            for each (var _local_15:* in _local_5)
            {
                _local_10 = _local_15;
                _local_15;
                if (!((_local_10 == null) || (_local_10.nam == null)))
                {
                    _local_11 = _local_8[_local_10.nam];
                    if (_local_4)
                    {
                        if (((!(_local_11 == null)) && (!(_local_10.stk == null))))
                        {
                            (_local_11.n = Math.max(1, int(_local_10.stk)));
                        };
                    }
                    else
                    {
                        if (!_local_3)
                        {
                            if (_local_11 == null) continue;
                            if (((!(_local_10.stk == null)) && (int(_local_10.stk) > 0)))
                            {
                                (_local_11.n = int(_local_10.stk));
                                if (((!(_local_10.dur == null)) && (_local_11.end > 0)))
                                {
                                    (_local_11.end = (_local_9 + (Number(_local_10.dur) * 1000)));
                                    if (_local_11.dur < Number(_local_10.dur))
                                    {
                                        (_local_11.dur = Number(_local_10.dur));
                                    };
                                };
                            }
                            else
                            {
                                delete _local_8[_local_10.nam];
                            };
                        }
                        else
                        {
                            if (_local_10.desc != null)
                            {
                                (this.auraDescs[_local_10.nam] = _local_10.desc);
                            };
                            if (_local_11 == null)
                            {
                                (_local_11 = (_local_8[_local_10.nam] = {"seq":++this.hudAuraSeq}));
                            };
                            (_local_11.n = ((_local_10.stk != null) ? int(_local_10.stk) : 1));
                            if (_local_10.icon != null)
                            {
                                (_local_11.icon = String(_local_10.icon));
                            };
                            (_local_11.persist = (_local_10.persist == true));
                            _local_12 = Number(_local_10.dur);
                            if (((_local_10.t == "s") && (_local_12 > 0)))
                            {
                                (_local_11.dur = (((!(_local_10.isNew)) && (_local_11.dur > _local_12)) ? _local_11.dur : _local_12));
                                (_local_11.end = (_local_9 + (_local_12 * 1000)));
                            }
                            else
                            {
                                (_local_11.dur = 0);
                                (_local_11.end = 0);
                            };
                        };
                    };
                };
            };
        }

        public function hudAuraSeed(_arg_1:Object, _arg_2:Array):void
        {
            var _local_3:Object;
            var _local_4:int;
            var _local_5:Array;
            var _local_6:Number;
            var _local_7:Number;
            if (_arg_1 == null)
            {
                return;
            };
            _local_3 = (_arg_1.hudAuras = {});
            (_arg_1.hudAurasV = (int(_arg_1.hudAurasV) + 1));
            if (_arg_2 == null)
            {
                return;
            };
            _local_4 = getTimer();
            for each (var _local_10:* in _arg_2)
            {
                _local_5 = _local_10;
                _local_10;
                if (!(((_local_5 == null) || (_local_5.length < 5)) || (_local_5[0] == null)))
                {
                    _local_6 = Number(_local_5[2]);
                    _local_7 = Number(_local_5[5]);
                    (_local_3[_local_5[0]] = {
                        "seq":++this.hudAuraSeq,
                        "n":Math.max(1, int(_local_5[3])),
                        "icon":String(_local_5[1]),
                        "persist":(int(_local_5[4]) == 1),
                        "dur":((_local_6 > 0) ? ((_local_7 > _local_6) ? _local_7 : _local_6) : 0),
                        "end":((_local_6 > 0) ? (_local_4 + (_local_6 * 1000)) : 0)
                    });
                };
            };
        }

        public function hudAuraSnap(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_3:String;
            if ((((_arg_1 == null) || (_arg_1.unm == null)) || (!(_arg_1.au is Array))))
            {
                return;
            };
            _local_2 = this.uoTree[String(_arg_1.unm).toLowerCase()];
            if (_local_2 == null)
            {
                return;
            };
            if (_arg_1.auDesc != null)
            {
                for (var _local_6:* in _arg_1.auDesc)
                {
                    _local_3 = _local_6;
                    _local_6;
                    (this.auraDescs[_local_3] = _arg_1.auDesc[_local_3]);
                };
            };
            this.hudAuraSeed(_local_2, (_arg_1.au as Array));
        }

        public function hudAuraClear(_arg_1:Object, _arg_2:Boolean):void
        {
            var _local_3:Object;
            var _local_4:Array;
            var _local_5:String;
            if (((_arg_1 == null) || (_arg_1.hudAuras == null)))
            {
                return;
            };
            _local_3 = _arg_1.hudAuras;
            _local_4 = [];
            for (var _local_8:* in _local_3)
            {
                _local_5 = _local_8;
                _local_8;
                if (((!(_arg_2)) || (!(_local_3[_local_5].persist == true))))
                {
                    _local_4.push(_local_5);
                };
            };
            for each (_local_8 in _local_4)
            {
                _local_5 = _local_8;
                _local_8;
                delete _local_3[_local_5];
            };
            (_arg_1.hudAurasV = (int(_arg_1.hudAurasV) + 1));
        }

        public function handleAuraEvent(cmd:String, resObj:Object):void
        {
            var ntp:Array;
            var ncl:Object;
            var ncp:Array;
            var cLeaf:Object;
            var tLeaf:Object;
            var cAvt:Avatar;
            var tAvt:Avatar;
            var cTyp:String;
            var cID:int;
            var tTyp:String;
            var tID:int;
            var forceAura:Boolean;
            var cInfParts3:Array;
            var tInfParts2:Array;
            this.hudAuraSync(resObj);
            if (!this.rootClass.sfcSocial)
            {
                try
                {
                    if (resObj.tInf != null)
                    {
                        ntp = resObj.tInf.split(":");
                        ncl = null;
                        if (resObj.cInf != null)
                        {
                            ncp = resObj.cInf.split(":");
                            (ncl = ((String(ncp[0]) == "m") ? this.monTree[int(ncp[1])] : this.getUoLeafById(int(ncp[1]))));
                        };
                        this.auraDataOnly(resObj, ((String(ntp[0]) == "m") ? this.monTree[int(ntp[1])] : this.getUoLeafById(int(ntp[1]))), ncl);
                    };
                }
                catch(eNS:Error)
                {
                };
                return;
            };
            if (this.rootClass.sfcSocial)
            {
                forceAura = false;
                if (((cmd.indexOf("++") > -1) || (cmd.indexOf("--") > -1)))
                {
                    (forceAura = true);
                };
                (cAvt = null);
                (tAvt = null);
                if (resObj.cInf != null)
                {
                    cInfParts3 = resObj.cInf.split(":");
                    (cTyp = String(cInfParts3[0]));
                    (cID = int(cInfParts3[1]));
                    switch (cTyp)
                    {
                        case "p":
                            (cAvt = this.getAvatarByUserID(cID));
                            (cLeaf = this.getUoLeafById(cID));
                            break;
                        case "m":
                            (cAvt = this.getMonster(cID));
                            (cLeaf = this.monTree[cID]);
                            break;
                    };
                };
                if (resObj.tInf != null)
                {
                    tInfParts2 = resObj.tInf.split(":");
                    (tTyp = String(tInfParts2[0]));
                    (tID = int(tInfParts2[1]));
                    switch (tTyp)
                    {
                        case "p":
                            try
                            {
                                (tAvt = this.getAvatarByUserID(tID));
                                (tLeaf = this.getUoLeafById(tID));
                                if (((forceAura) || (tLeaf.strFrame == this.strFrame)))
                                {
                                    if ((((this.rootClass.sfcSocial) && (!(tAvt == null))) && (!(tAvt.pMC == null))))
                                    {
                                        this.showAuraChange(resObj, tAvt, tLeaf);
                                    }
                                    else
                                    {
                                        this.auraDataOnly(resObj, tLeaf, cLeaf);
                                    };
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Combat] ERR handleAuraEvent player: " + e.message));
                            };
                            return;
                        case "m":
                            try
                            {
                                (tAvt = this.getMonster(tID));
                                (tLeaf = this.monTree[tID]);
                                if (((forceAura) || ((cLeaf == null) || ((!(cLeaf.targets[tID] == null)) && (tLeaf.strFrame == this.strFrame)))))
                                {
                                    if ((((this.rootClass.sfcSocial) && (!(tAvt == null))) && (!(tAvt.pMC == null))))
                                    {
                                        this.showAuraChange(resObj, tAvt, tLeaf);
                                    }
                                    else
                                    {
                                        this.auraDataOnly(resObj, tLeaf, cLeaf);
                                    };
                                };
                            }
                            catch(e:Error)
                            {
                                trace(("[Combat] ERR handleAuraEvent monster: " + e.message));
                            };
                            return;
                    };
                };
            };
        }

        public function removeAura(_arg_1:Object, _arg_2:Object, _arg_3:MovieClip):Boolean
        {
            var _local_4:Boolean;
            var _local_5:int;
            if (this.rootClass.sfcSocial)
            {
                _local_4 = false;
                _local_5 = 0;
                _local_5 = 0;
                while (_local_5 < _arg_2.auras.length)
                {
                    if (_arg_2.auras[_local_5].nam == _arg_1.nam)
                    {
                        if (((!(_arg_3 == null)) && (!(_arg_2.auras[_local_5].fx == null))))
                        {
                            this.removeAuraFX(_arg_3, _arg_2.auras[_local_5].fx, "fade");
                        };
                        if (_arg_2.auras[_local_5].catTinted == true)
                        {
                            (_arg_1.catTinted = true);
                        };
                        _arg_2.auras.splice(_local_5, 1);
                        (_local_5 = _arg_2.auras.length);
                        (_local_4 = true);
                    };
                    _local_5++;
                };
                _local_5 = 0;
                while (_local_5 < _arg_2.passives.length)
                {
                    if (_arg_2.passives[_local_5].nam == _arg_1.nam)
                    {
                        _arg_2.passives.splice(_local_5, 1);
                        (_local_5 = _arg_2.passives.length);
                        (_local_4 = false);
                    };
                    _local_5++;
                };
                return (_local_4);
            };
            return (false);
        }

        public function addAuraFX(tMC:MovieClip, fxName:String):void
        {
            var c:Class;
            var fx:MovieClip;
            try
            {
                if (tMC.fx.getChildByName(fxName) == null)
                {
                    c = this.getClass(fxName);
                    fx = MovieClip(tMC.fx.addChild(new (c)()));
                    (fx.name = fxName);
                    (fx.y = -30);
                };
            }
            catch(e:Error)
            {
                trace(((("[Combat] ERR addAuraFX: " + fxName) + " ") + e.message));
            };
        }

        public function removeAuraFX(tMC:MovieClip, fxName:String, fxLabel:String=null):void
        {
            var i:int;
            var fx:MovieClip;
            i = 0;
            i = 0;
            while (i < tMC.fx.numChildren)
            {
                (fx = MovieClip(tMC.fx.getChildAt(i)));
                if (((fxName == "all") || (fx.name == fxName)))
                {
                    if (fxLabel != null)
                    {
                        try
                        {
                            MovieClip(fx.getChildByName("inner")).gotoAndPlay(fxLabel);
                        }
                        catch(fxe:Error)
                        {
                            trace(((("[Combat] ERR removeAuraFX: " + fxName) + " ") + fxe.message));
                        };
                    }
                    else
                    {
                        MovieClip(tMC.fx.removeChildAt(i)).stop();
                        i--;
                    };
                };
                i = (i + 1);
            };
        }

        public function isStatusGone(_arg_1:String, _arg_2:Object):Boolean
        {
            var _local_3:*;
            _local_3 = 0;
            while (_local_3 < _arg_2.auras.length)
            {
                if (((!(_arg_2.auras[_local_3].s == null)) && (_arg_2.auras[_local_3].s == _arg_1)))
                {
                    return (false);
                };
                _local_3++;
            };
            return (true);
        }

        public function isMoveOK(tLeaf:Object):Boolean
        {
            var isOK:Boolean;
            var aura:Object;
            var sCatM:String;
            isOK = true;
            aura = {};
            if (tLeaf.auras != null)
            {
                for each (var _local_5:* in tLeaf.auras)
                {
                    aura = _local_5;
                    _local_5;
                    try
                    {
                        (sCatM = this.auraCatOf(aura));
                        if ((((((sCatM == "stun") || (sCatM == "stone")) || (sCatM == "paralyze")) || (sCatM == "disable")) || (sCatM == "disabled")))
                        {
                            (isOK = false);
                        };
                    }
                    catch(e:Error)
                    {
                        trace(("[Combat] ERR isMoveOK: " + e.message));
                    };
                };
                return (isOK);
            };
            return (false);
        }

        public function wound(_arg_1:*, _arg_2:*):*
        {
            var _local_3:MovieClip;
            var _local_4:MovieClip;
            if (this.rootClass.litePreference.data.bDisDmgStrobe)
            {
                return;
            };
            if (_arg_2 == "damage")
            {
                _local_3 = (_arg_1.getChildByName("flickermc") as MovieClip);
                if (_local_3 != null)
                {
                    _local_3.removeEventListener(Event.ENTER_FRAME, this.flickerFrame);
                    if (_local_3.whiteApplied)
                    {
                        _arg_1.modulateColor(this.avtWCT, "-");
                    };
                    _arg_1.removeChild(_local_3);
                };
                _local_4 = new MovieClip();
                (_local_4.name = "flickermc");
                (_local_4.maxF = 3);
                (_local_4.curF = 0);
                (_local_4.whiteApplied = false);
                _local_4.addEventListener(Event.ENTER_FRAME, this.flickerFrame, false, 0, true);
                _arg_1.addChild(_local_4);
            };
        }

        public function flickerFrame(_arg_1:Event):*
        {
            var _local_2:*;
            _local_2 = MovieClip(_arg_1.currentTarget);
            if (((!(_local_2.parent == null)) && (!(_local_2.parent.stage == null))))
            {
                if (_local_2.curF == 0)
                {
                    _local_2.parent.modulateColor(this.avtWCT, "+");
                    (_local_2.whiteApplied = true);
                };
                if (_local_2.curF == 1)
                {
                    _local_2.parent.modulateColor(this.avtWCT, "-");
                    (_local_2.whiteApplied = false);
                };
                if (_local_2.curF == 2)
                {
                    _local_2.parent.modulateColor(this.avtWCT, "+");
                    (_local_2.whiteApplied = true);
                };
                if (_local_2.curF >= _local_2.maxF)
                {
                    _local_2.parent.modulateColor(this.avtWCT, "-");
                    (_local_2.whiteApplied = false);
                    _local_2.removeEventListener(Event.ENTER_FRAME, this.flickerFrame);
                    _local_2.parent.removeChild(_local_2);
                };
                _local_2.curF++;
            }
            else
            {
                _local_2.removeEventListener(Event.ENTER_FRAME, this.flickerFrame);
            };
        }

        public function unlockActionsExcept(_arg_1:*):*
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            _local_2 = [];
            _local_3 = 0;
            _local_3 = 0;
            while (_local_3 < this.actions.active.length)
            {
                _local_5 = this.actions.active[_local_3];
                if (_local_5)
                {
                    if ((((!(_local_5.ref == _arg_1.ref)) && (_local_5.lock == true)) && (_local_5.ts < _arg_1.ts)))
                    {
                        _local_6 = 0;
                        while (_local_6 < this.actionMap.length)
                        {
                            if (this.actionMap[_local_6] == _local_5.ref)
                            {
                                _local_2.push(("i" + (_local_6 + 1)));
                            };
                            _local_6++;
                        };
                    };
                };
                _local_3++;
            };
            _local_4 = 0;
            while (_local_4 < _local_2.length)
            {
                _local_7 = this.rootClass.ui.mcInterface.actBar.getChildByName(_local_2[_local_4]);
                if (_local_7.actObj != null)
                {
                    (_local_7.actObj.lock = false);
                };
                _local_4++;
            };
        }

        public function unlockActions():*
        {
            var _local_1:*;
            var _local_2:*;
            _local_1 = 0;
            while (_local_1 < this.actions.active.length)
            {
                _local_2 = this.actions.active[_local_1];
                if (_local_2)
                {
                    (_local_2.lock = false);
                };
                _local_1++;
            };
        }

        public function updateActBar():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:*;
            if ((((!(this.myAvatar == null)) && (!(this.myAvatar.dataLeaf == null))) && (!(this.myAvatar.dataLeaf.sta == null))))
            {
                _local_1 = 0;
                while (_local_1 < this.rootClass.ui.mcInterface.actBar.numChildren)
                {
                    _local_2 = this.rootClass.ui.mcInterface.actBar.getChildAt(_local_1);
                    if ((("actObj" in _local_2) && (!(_local_2.actObj == null))))
                    {
                        _local_3 = _local_2.actObj.skillLock;
                        (_local_3 = ((_local_3 == null) ? false : _local_3));
                        if (((this.myAvatar.dataLeaf.intMP >= Math.round((_local_2.actObj.mp * this.myAvatar.dataLeaf.sta["$cmc"]))) && (!(_local_3))))
                        {
                            if (_local_2.cnt.alpha < 1)
                            {
                                (_local_2.cnt.alpha = 1);
                            };
                        }
                        else
                        {
                            if (_local_2.cnt.alpha == 1)
                            {
                                (_local_2.cnt.alpha = 0.4);
                            };
                        };
                    };
                    _local_1++;
                };
            };
        }

        public function getActIcons(_arg_1:Object):Array
        {
            var _local_2:Array;
            var _local_3:MovieClip;
            var _local_4:*;
            _local_2 = [];
            _local_4 = 0;
            while (_local_4 < this.actionMap.length)
            {
                if (this.actionMap[_local_4] == _arg_1.ref)
                {
                    (_local_3 = (this.rootClass.ui.mcInterface.actBar.getChildByName(("i" + (_local_4 + 1))) as MovieClip));
                    if (_local_3 != null)
                    {
                        _local_2.push(_local_3);
                    };
                };
                _local_4++;
            };
            return (_local_2);
        }

        public function pulseActionIcon(_arg_1:Object):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:MovieClip;
            _local_2 = this.getActIcons(_arg_1);
            _local_3 = 0;
            while (_local_3 < _local_2.length)
            {
                _local_4 = _local_2[_local_3];
                if (((((!(_local_4 == null)) && ("bg" in _local_4)) && (!(_local_4.bg == null))) && (!(_local_4.bg.currentLabel == "pulse"))))
                {
                    _local_4.bg.gotoAndPlay("pulse");
                };
                _local_3++;
            };
        }

        public function stopPulseActionIcon(_arg_1:Object):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:MovieClip;
            _local_2 = this.getActIcons(_arg_1);
            _local_3 = 0;
            while (_local_3 < _local_2.length)
            {
                _local_4 = _local_2[_local_3];
                if ((((!(_local_4 == null)) && ("bg" in _local_4)) && (!(_local_4.bg == null))))
                {
                    _local_4.bg.gotoAndStop(1);
                };
                _local_3++;
            };
        }

        public function globalCoolDownExcept(exemptAction:Object):void
        {
            var now:Number;
            var actIcon:MovieClip;
            var actionObj:Object;
            var cd:* = undefined;
            now = new Date().getTime();
            for each (var _local_5:* in this.actions.active)
            {
                actionObj = _local_5;
                _local_5;
                if (actionObj)
                {
                    (actIcon = this.getActIcons(actionObj)[0]);
                    if (actIcon != null)
                    {
                        try
                        {
                            cd = Math.round((actionObj.cd * (1 - Math.min(Math.max(this.myAvatar.dataLeaf.sta.$tha, -1), 0.5))));
                            if ((((!(actionObj == exemptAction)) && (this.isNotAuto(actionObj))) && (((!("icon2" in actIcon)) || (actIcon.icon2 == null)) || (((actionObj.ts + cd) > now) && (((actionObj.ts + cd) - now) < this.GCD)))))
                            {
                                this.coolDownAct(actionObj, (this.GCD + 300), now);
                            };
                        }
                        catch(e:Error)
                        {
                            trace(("[Combat] ERR globalCoolDownExcept: " + e.message));
                        };
                    };
                };
            };
            (this.GCDTS = now);
        }

        public function checkCooldown(_arg_1:Object):*
        {
            var _local_2:Array;
            var _local_3:MovieClip;
            var _local_4:int;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            _local_2 = this.getActIcons(_arg_1);
            _local_4 = 0;
            while (_local_4 < _local_2.length)
            {
                (_local_3 = _local_2[_local_4]);
                if (_local_3.icon2 != null)
                {
                    _local_3.icon2.bitmapData.dispose();
                    this.rootClass.ui.mcInterface.actBar.removeChild(_local_3.icon2);
                    _local_5 = new BitmapData(50, 50, true, 0);
                    _local_5.draw(_local_3, null, this.iconCT);
                    _local_6 = new Bitmap(_local_5);
                    _local_7 = this.rootClass.ui.mcInterface.actBar.addChild(_local_6);
                    (_local_3.icon2 = _local_7);
                };
                _local_4++;
            };
        }

        public function coolDownAct(_arg_1:Object, _arg_2:int=-1, _arg_3:Number=-1):*
        {
            var _local_4:Array;
            var _local_5:MovieClip;
            var _local_6:int;
            var _local_7:*;
            var _local_8:MovieClip;
            var _local_9:*;
            var _local_10:*;
            var _local_11:int;
            var _local_12:DisplayObject;
            _local_4 = this.getActIcons(_arg_1);
            _local_6 = 0;
            while (_local_6 < _local_4.length)
            {
                (_local_5 = _local_4[_local_6]);
                _local_7 = null;
                _local_8 = null;
                if (_local_5.icon2 == null)
                {
                    _local_9 = new BitmapData(50, 50, true, 0);
                    _local_9.draw(_local_5, null, this.iconCT);
                    _local_10 = new Bitmap(_local_9);
                    (_local_7 = this.rootClass.ui.mcInterface.actBar.addChild(_local_10));
                    (_local_5.icon2 = _local_7);
                    if (_arg_2 == -1)
                    {
                        _local_12 = this.rootClass.ui.mcInterface.actBar.addChild(new iconFlare());
                        (_local_7.transform = (_local_12.transform = _local_5.transform));
                        (_local_5.ts = _arg_1.ts);
                        (_local_5.tsg = getTimer());
                        (_local_5.cd = _arg_1.cd);
                    }
                    else
                    {
                        (_local_7.transform = _local_5.transform);
                        (_local_5.ts = _arg_3);
                        (_local_5.tsg = getTimer());
                        (_local_5.cd = _arg_2);
                    };
                    (_local_8 = (this.rootClass.ui.mcInterface.actBar.addChild(new ActMask()) as MovieClip));
                    (_local_8.scaleX = 0.33);
                    (_local_8.scaleY = 0.33);
                    (_local_8.x = int(((_local_7.x + (_local_7.width / 2)) - (_local_8.width / 2))));
                    (_local_8.y = int(((_local_7.y + (_local_7.height / 2)) - (_local_8.height / 2))));
                    _local_11 = 0;
                    while (_local_11 < 4)
                    {
                        (_local_8[(("e" + _local_11) + "oy")] = _local_8[("e" + _local_11)].y);
                        _local_11++;
                    };
                    (_local_7.mask = _local_8);
                }
                else
                {
                    (_local_7 = _local_5.icon2);
                    (_local_8 = _local_7.mask);
                    if (_arg_2 == -1)
                    {
                        (_local_5.ts = _arg_1.ts);
                        (_local_5.tsg = getTimer());
                        (_local_5.cd = _arg_1.cd);
                    }
                    else
                    {
                        (_local_5.ts = _arg_3);
                        (_local_5.tsg = getTimer());
                        (_local_5.cd = _arg_2);
                    };
                };
                if (((_arg_2 == -1) && (this.rootClass.litePreference.data.bSkillCD)))
                {
                    switch (_arg_1.ref)
                    {
                        case "aa":
                            (_local_5.ref = "txtCD0");
                            break;
                        case "i1":
                            (_local_5.ref = "txtCD5");
                            break;
                        default:
                            (_local_5.ref = ("txtCD" + _arg_1.ref.slice(1)));
                    };
                    this.rootClass.ui.mcInterface.actBar.setChildIndex(this.rootClass.ui.mcInterface.actBar.getChildByName(_local_5.ref), (this.rootClass.ui.mcInterface.actBar.numChildren - 1));
                    (this.rootClass.ui.mcInterface.actBar.getChildByName(_local_5.ref).text = String(Number((_local_5.cd / 1000)).toFixed(1)));
                    (this.rootClass.ui.mcInterface.actBar.getChildByName(_local_5.ref).visible = true);
                };
                _local_8.e0.stop();
                _local_8.e1.stop();
                _local_8.e2.stop();
                _local_8.e3.stop();
                _local_5.removeEventListener(Event.ENTER_FRAME, this.countDownAct);
                _local_5.addEventListener(Event.ENTER_FRAME, this.countDownAct, false, 0, true);
                _local_6++;
            };
        }

        public function countDownAct(_arg_1:Event):void
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:int;
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:*;
            var _local_8:*;
            var _local_9:int;
            var _local_10:String;
            var _local_11:Array;
            var _local_12:*;
            var _local_13:*;
            _local_2 = MovieClip(_arg_1.target);
            _local_3 = _local_2.icon2;
            if (((_local_3 == null) || (_local_3.mask == null)))
            {
                _local_2.removeEventListener(Event.ENTER_FRAME, this.countDownAct);
                return;
            };
            _local_4 = getTimer();
            if ((((!(this.myAvatar == null)) && (!(this.myAvatar.dataLeaf == null))) && (!(this.myAvatar.dataLeaf.sta == null))))
            {
                (_local_5 = Math.round((_local_2.cd * (1 - Math.min(Math.max(this.myAvatar.dataLeaf.sta.$tha, -1), 0.5)))));
            }
            else
            {
                (_local_5 = _local_2.cd);
            };
            _local_6 = ((_local_4 - _local_2.tsg) / _local_5);
            _local_7 = Math.floor((_local_6 * 4));
            _local_8 = (int(((_local_6 * 360) % 90)) + 1);
            if (!_local_2.actObj.lock)
            {
                if (_local_6 < 0.99)
                {
                    if (((!(_local_2.cdMask == _local_3.mask)) || (!(_local_2.cdRef == _local_2.ref))))
                    {
                        (_local_2.cdMask = _local_3.mask);
                        (_local_2.cdRef = _local_2.ref);
                        (_local_2.cdSeg = [_local_3.mask.e0, _local_3.mask.e1, _local_3.mask.e2, _local_3.mask.e3]);
                        (_local_2.cdOy = [_local_3.mask.e0oy, _local_3.mask.e1oy, _local_3.mask.e2oy, _local_3.mask.e3oy]);
                        (_local_2.cdLbl = ((_local_2.ref) ? this.rootClass.ui.mcInterface.actBar.getChildByName(_local_2.ref) : null));
                        (_local_2.cdStep = -1);
                        (_local_2.cdTxt = null);
                    };
                    if (_local_2.cdLbl != null)
                    {
                        _local_10 = String(Number((Number((1 - _local_6)) * (_local_5 / 1000))).toFixed(1));
                        if (_local_10 != _local_2.cdTxt)
                        {
                            (_local_2.cdTxt = _local_10);
                            (_local_2.cdLbl.text = _local_10);
                        };
                    };
                    _local_9 = ((_local_7 * 100) + _local_8);
                    if (_local_9 != _local_2.cdStep)
                    {
                        (_local_2.cdStep = _local_9);
                        _local_11 = _local_2.cdSeg;
                        _local_12 = 0;
                        while (_local_12 < 4)
                        {
                            if (_local_12 < _local_7)
                            {
                                (_local_11[_local_12].y = -300);
                            }
                            else
                            {
                                (_local_11[_local_12].y = _local_2.cdOy[_local_12]);
                                if (_local_12 > _local_7)
                                {
                                    _local_11[_local_12].gotoAndStop(0);
                                };
                            };
                            _local_12++;
                        };
                        MovieClip(_local_11[_local_7]).gotoAndStop(_local_8);
                    };
                }
                else
                {
                    if (_local_2.ref)
                    {
                        (this.rootClass.ui.mcInterface.actBar.getChildByName(_local_2.ref).visible = false);
                    };
                    _local_13 = _local_3.mask;
                    (_local_3.mask = null);
                    _local_3.parent.removeChild(_local_13);
                    _local_2.removeEventListener(Event.ENTER_FRAME, this.countDownAct);
                    _local_3.parent.removeChild(_local_3);
                    _local_3.bitmapData.dispose();
                    (_local_2.icon2 = null);
                };
            };
        }

        public function healByIcon(_arg_1:Avatar):void
        {
            var _local_2:Object;
            _local_2 = this.getFirstHeal();
            if (_local_2 != null)
            {
                this.setTarget(_arg_1);
                this.testAction(_local_2);
            };
        }

        public function getFirstHeal():Object
        {
            var i:* = undefined;
            try
            {
                i = 0;
                while (i < this.actions.active.length)
                {
                    if (((((!(this.actions.active[i] == null)) && (!(this.actions.active[i].damage == null))) && (this.actions.active[i].damage < 0)) && (this.actions.active[i].isOK)))
                    {
                        return (this.actions.active[i]);
                    };
                    i++;
                };
            }
            catch(e:Error)
            {
                trace(("[Combat] ERR getFirstHeal: " + e.message));
            };
            return (null);
        }

        public function AATest(_arg_1:Event):*
        {
        }

        public function connTest(_arg_1:Event):*
        {
        }

        internal function checkSP(_arg_1:int, _arg_2:Object):Boolean
        {
            var _local_3:*;
            _local_3 = 0;
            while (_local_3 < _arg_2.auras.length)
            {
                if (_arg_2.auras[_local_3].nam == "Spirit Power")
                {
                    if (_arg_1 <= _arg_2.auras[_local_3].val)
                    {
                        return (true);
                    };
                    return (false);
                };
                _local_3++;
            };
            return (false);
        }

        public function acceptQuest(_arg_1:int):void
        {
            if (this.questTree[_arg_1] == null)
            {
                this.getQuests([_arg_1]);
            };
            if (this.questTree[_arg_1].status == null)
            {
                (this.questTree[_arg_1].status = "p");
                this.rootClass.ui.mcQTracker.updateQuest();
            };
            if (!this.rootClass.ui.mcQTracker.visible)
            {
                this.rootClass.ui.mcQTracker.toggle();
            };
            this.rootClass.sfc.sendXtMessage("zm", "acceptQuest", [_arg_1], "str", this.curRoom);
        }

        public function tryQuestComplete(_arg_1:int, _arg_2:int=-1, _arg_3:Boolean=false, _arg_4:int=1):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "tryQuestComplete", [_arg_1, _arg_2, _arg_3, _arg_4, "wvz"], "str", this.curRoom);
        }

        public function getMapItem(_arg_1:int):void
        {
            if (this.pendBusy(("getMapItem:" + _arg_1)))
            {
                return;
            };
            if (this.coolDown("getMapItem"))
            {
                this.rootClass.sfc.sendXtMessage("zm", "getMapItem", [_arg_1], "str", this.curRoom);
                this.pendSet(("getMapItem:" + _arg_1));
            };
        }

        public function isQuestInProgress(_arg_1:int):Boolean
        {
            return ((!(this.questTree[_arg_1] == null)) && (!(this.questTree[_arg_1].status == null)));
        }

        public function getQuests(_arg_1:Array):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "getQuests", _arg_1, "str", this.curRoom);
        }

        public function getQuest(_arg_1:int):void
        {
        }

        public function showQuestList(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_8:*;
            var _local_9:String;
            if (!this.rootClass.isGreedyModalInStack())
            {
                this.rootClass.clearPopupsQ();
                _local_4 = this.rootClass.attachOnModalStack("QFrameMC");
                _local_5 = _arg_2.split(",");
                _local_6 = _arg_3.split(",");
                (_local_4.sIDs = _local_5);
                (_local_4.tIDs = _local_6);
                (_local_4.world = this);
                (_local_4.rootClass = this.rootClass);
                (_local_4.qMode = _arg_1);
                _local_7 = [];
                _local_8 = 0;
                while (_local_8 < _local_5.length)
                {
                    _local_9 = _local_5[_local_8];
                    if (this.questTree[_local_9] == null)
                    {
                        _local_7.push(_local_9);
                    }
                    else
                    {
                        if (this.questTree[_local_9].strDynamic != null)
                        {
                            (this.questTree[_local_9] = null);
                            delete this.questTree[_local_9];
                            _local_7.push(_local_9);
                        };
                    };
                    _local_8++;
                };
                if (((_local_7.length > 0) && (!(_arg_2 == ""))))
                {
                    this.getQuests(_local_7);
                }
                else
                {
                    _local_4.open();
                };
            };
        }

        public function getApop(_arg_1:String):void
        {
            var _local_2:Object;
            var _local_3:*;
            var _local_4:Object;
            var _local_5:uint;
            var _local_6:Array;
            var _local_7:uint;
            if (int(_arg_1) < 1)
            {
                return;
            };
            if (this.rootClass.curID != _arg_1)
            {
                (this.rootClass.curID = _arg_1);
                this.rootClass.sfc.sendXtMessage("zm", "getApop", [_arg_1], "str", this.curRoom);
                return;
            };
            _local_2 = this.rootClass.apopTree[_arg_1];
            _local_3 = [];
            _local_5 = 0;
            for (;_local_5 < _local_2.arrScenes.length;_local_5++)
            {
                (_local_4 = _local_2.arrScenes[_local_5]);
                if (_local_4.qID == null)
                {
                    if (_local_4.arrQuests != null)
                    {
                        _local_6 = String(_local_4.arrQuests).split(",");
                        _local_7 = 0;
                        while (_local_7 < _local_6.length)
                        {
                            if (this.questTree[_local_6[_local_7]] == null)
                            {
                                _local_3.push(_local_6[_local_7]);
                                (this.rootClass.quests = true);
                            }
                            else
                            {
                                if (this.questTree[_local_6[_local_7]].strDynamic != null)
                                {
                                    (this.questTree[_local_6[_local_7]] = null);
                                    delete this.questTree[_local_6[_local_7]];
                                    _local_3.push(_local_6[_local_7]);
                                    (this.rootClass.quests = true);
                                };
                            };
                            _local_7++;
                        };
                        continue;
                    };
                }
                else
                {
                    if (this.questTree[_local_4.qID] == null)
                    {
                        _local_3.push(_local_4.qID);
                        (this.rootClass.quests = true);
                    }
                    else
                    {
                        if (this.questTree[_local_4.qID].strDynamic != null)
                        {
                            (this.questTree[_local_4.qID] = null);
                            delete this.questTree[_local_4.qID];
                            _local_3.push(_local_4.qID);
                            (this.rootClass.quests = true);
                        };
                    };
                };
            };
            if (_local_3.length > 0)
            {
                (this.rootClass.quests = true);
                this.rootClass.sfc.sendXtMessage("zm", "getQuests2", _local_3, "str", this.curRoom);
            }
            else
            {
                (this.rootClass.quests = false);
                this.rootClass.createApop();
            };
        }

        public function showQuests(_arg_1:String, _arg_2:String):void
        {
            this.showQuestList(_arg_2, _arg_1, _arg_1);
        }

        public function showQuestLink(_arg_1:Object):void
        {
            var _local_2:String;
            var _local_3:String;
            var _local_4:String;
            _local_2 = "$({";
            _local_3 = "})$";
            _local_4 = "";
            if (_arg_1.unm.toLowerCase() != this.rootClass.sfc.myUserName)
            {
                (_local_4 = (_local_4 + ((_arg_1.unm + " issues a Call to Arms for ") + _local_2)));
                (_local_4 = (_local_4 + ["quest", _arg_1.quest.sName, _arg_1.quest.QuestID, _arg_1.quest.iLvl, _arg_1.unm].toString()));
                (_local_4 = (_local_4 + (_local_3 + "!")));
            }
            else
            {
                (_local_4 = (_local_4 + (("You issue a Call to Arms for " + _arg_1.quest.sName) + "!")));
            };
            this.rootClass.chatF.pushMsg("event", _local_4, "SERVER", "", 0);
        }

        public function getActiveQuests():String
        {
            var _local_1:String;
            var _local_2:*;
            var _local_3:*;
            _local_1 = "";
            for (var _local_6:* in this.questTree)
            {
                _local_2 = _local_6;
                _local_6;
                _local_3 = this.questTree[_local_2];
                if (_local_3.status != null)
                {
                    ((_local_1.length) ? _local_1 = (_local_1 + ("," + _local_2)) : _local_1 = (_local_1 + _local_2));
                };
            };
            return (_local_1);
        }

        public function checkAllQuestStatus(_arg_1:*=null):*
        {
            var _local_2:Array;
            var _local_3:String;
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:int;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            _local_2 = [];
            if (_arg_1 != null)
            {
                (_local_2 = [String(_arg_1)]);
            }
            else
            {
                for (var _local_13:* in this.questTree)
                {
                    _local_3 = _local_13;
                    _local_13;
                    _local_2.push(_local_3);
                };
            };
            for each (_local_13 in _local_2)
            {
                _local_3 = _local_13;
                _local_13;
                _local_4 = this.questTree[_local_3];
                _local_5 = {};
                if (_local_4.status != null)
                {
                    if (((!(_local_4.turnin == null)) && (_local_4.turnin.length > 0)))
                    {
                        (_local_5.sItems = true);
                        _local_7 = 0;
                        while (_local_7 < _local_4.turnin.length)
                        {
                            _local_8 = _local_4.turnin[_local_7].ItemID;
                            _local_9 = _local_4.turnin[_local_7].iQty;
                            if (((this.invTree[_local_8] == null) || (this.invTree[_local_8].iQty < _local_9)))
                            {
                                (_local_5.sItems = false);
                                break;
                            };
                            _local_7++;
                        };
                    };
                    if (_local_4.iTime != null)
                    {
                        (_local_5.iTime = false);
                        if (_local_4.ts != null)
                        {
                            _local_10 = new Date();
                            if ((_local_10.getTime() - _local_4.ts) <= _local_4.iTime)
                            {
                                (_local_5.iTime = true);
                            };
                        };
                    };
                    (_local_4.status = "c");
                    for (var _local_15:* in _local_5)
                    {
                        _local_6 = _local_15;
                        _local_15;
                        if (_local_5[_local_6] == false)
                        {
                            (_local_4.status = "p");
                        };
                    };
                };
            };
            this.rootClass.ui.mcQTracker.updateQuest();
        }

        public function updateQuestProgress(_arg_1:String, _arg_2:Object):void
        {
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            var _local_6:int;
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            for (var _local_12:* in this.questTree)
            {
                _local_3 = _local_12;
                _local_12;
                _local_4 = this.questTree[_local_3];
                _local_5 = {};
                if (_local_4.status != null)
                {
                    if (this.rootClass.litePreference.data.bQuestNotif)
                    {
                        if ((((_arg_1 == "item") && (!(_local_4.turnin == null))) && (_local_4.turnin.length > 0)))
                        {
                            (_local_5.sItems = true);
                            _local_6 = 0;
                            while (_local_6 < _local_4.turnin.length)
                            {
                                _local_7 = _local_4.turnin[_local_6].ItemID;
                                _local_8 = _local_4.turnin[_local_6].iQty;
                                if ((((_arg_2.ItemID == _local_7) && (!(this.invTree[_local_7] == null))) && (this.invTree[_local_7].iQty > _local_8)))
                                {
                                    _local_9 = this.invTree[_local_7];
                                    this.rootClass.ui.mcQTracker.updateQuest();
                                    this.rootClass.addUpdate(((((((_local_4.sName + ": ") + _local_9.sName) + " ") + this.invTree[_local_7].iQty) + "/") + _local_8));
                                };
                                _local_6++;
                            };
                        };
                    };
                };
                if (((!(_local_4.status == null)) && (_local_4.status == "p")))
                {
                    if ((((_arg_1 == "item") && (!(_local_4.turnin == null))) && (_local_4.turnin.length > 0)))
                    {
                        (_local_5.sItems = true);
                        _local_6 = 0;
                        while (_local_6 < _local_4.turnin.length)
                        {
                            (_local_7 = _local_4.turnin[_local_6].ItemID);
                            (_local_8 = _local_4.turnin[_local_6].iQty);
                            if ((((_arg_2.ItemID == _local_7) && (!(this.invTree[_local_7] == null))) && (this.invTree[_local_7].iQty <= _local_8)))
                            {
                                (_local_9 = this.invTree[_local_7]);
                                this.rootClass.addUpdate(((((((_local_4.sName + ": ") + _local_9.sName) + " ") + this.invTree[_local_7].iQty) + "/") + _local_8));
                            };
                            _local_6++;
                        };
                    };
                    this.checkAllQuestStatus(_local_3);
                    if (_local_4.status == "c")
                    {
                        this.rootClass.addUpdate((_local_4.sName + " complete!"));
                        this.rootClass.mixer.playSound("Good");
                    };
                };
            };
        }

        public function canTurnInQuest(_arg_1:int):Boolean
        {
            var _local_2:*;
            var _local_3:int;
            var _local_4:*;
            var _local_5:*;
            _local_2 = this.questTree[_arg_1];
            if (((!(_local_2.turnin == null)) && (_local_2.turnin.length > 0)))
            {
                _local_3 = 0;
                while (_local_3 < _local_2.turnin.length)
                {
                    _local_4 = _local_2.turnin[_local_3].ItemID;
                    _local_5 = _local_2.turnin[_local_3].iQty;
                    if (((this.invTree[_local_4] == null) || (this.invTree[_local_4].iQty < _local_5)))
                    {
                        return (false);
                    };
                    if (this.myAvatar.isItemEquipped(_local_4))
                    {
                        this.rootClass.MsgBox.notify("Cannot turn in equipped item(s)!");
                        return (false);
                    };
                    _local_3++;
                };
            };
            return (true);
        }

        public function maximumQuestTurnIns(_arg_1:int):int
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:int;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            _local_2 = -1;
            _local_3 = this.questTree[_arg_1];
            if (((!(_local_3.turnin == null)) && (_local_3.turnin.length > 0)))
            {
                _local_4 = 0;
                while (_local_4 < _local_3.turnin.length)
                {
                    _local_5 = _local_3.turnin[_local_4].ItemID;
                    _local_6 = _local_3.turnin[_local_4].iQty;
                    if (((this.invTree[_local_5] == null) || (this.invTree[_local_5].iQty < _local_6)))
                    {
                        return (0);
                    };
                    if (this.myAvatar.isItemEquipped(_local_5))
                    {
                        this.rootClass.MsgBox.notify("Cannot turn in equipped item(s)!");
                        return (0);
                    };
                    _local_7 = Math.floor((this.invTree[_local_5].iQty / _local_6));
                    if (((_local_2 == -1) || (_local_2 > _local_7)))
                    {
                        (_local_2 = _local_7);
                    };
                    _local_4++;
                };
            };
            (_local_2 = Math.min(_local_2, 250));
            return (_local_2);
        }

        public function abandonQuest(_arg_1:int):void
        {
            (this.questTree[_arg_1].status = null);
            this.rootClass.ui.mcQTracker.updateQuest();
        }

        public function completeQuest(_arg_1:int):void
        {
            if (this.questTree[_arg_1] != null)
            {
                (this.questTree[_arg_1].status = null);
                this.rootClass.ui.mcQTracker.updateQuest();
            };
        }

        public function toggleQuestLog():void
        {
            var _local_1:*;
            _local_1 = this.rootClass.getInstanceFromModalStack("QFrameMC");
            if (_local_1 == null)
            {
                if (this.rootClass.litePreference.data.bQuestLog)
                {
                    this.showQuests(this.getActiveQuests(), "q");
                }
                else
                {
                    this.showQuests("", "l");
                };
            }
            else
            {
                _local_1.open();
            };
        }

        public function isPartyMember(_arg_1:String):Boolean
        {
            var _local_2:int;
            (_arg_1 = _arg_1.toLowerCase());
            if (_arg_1 != this.rootClass.sfc.myUserName)
            {
                _local_2 = 0;
                while (_local_2 < this.partyMembers.length)
                {
                    if (this.partyMembers[_local_2].toLowerCase() == _arg_1)
                    {
                        return (true);
                    };
                    _local_2++;
                };
            };
            return (false);
        }

        public function doPartyAccept(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "gp", ["pa", _arg_1.pid], "str", 1);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "gp", ["pd", _arg_1.pid], "str", 1);
            };
        }

        public function doCTAAccept(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "gp", ["ctaa", _arg_1.unm], "str", 1);
                this.showQuests(_arg_1.QuestID, "q");
            };
        }

        public function doCTAClick(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:ModalMC;
            var _local_4:Object;
            _local_2 = (_arg_1.currentTarget as MovieClip);
            (_local_3 = new ModalMC());
            (_local_4 = {});
            (_local_4.strBody = (("Would you like to join the next avabilable party for " + _local_2.sName) + "?"));
            (_local_4.callback = this.doCTAAccept);
            (_local_4.params = {
                "QuestID":_local_2.QuestID,
                "unm":_local_2.unm
            });
            (_local_4.btns = "dual");
            this.rootClass.ui.ModalStack.addChild(_local_3);
            _local_3.init(_local_4);
        }

        public function addPartyMember(_arg_1:String):*
        {
            this.partyMembers.push(_arg_1.toLowerCase());
            this.updatePartyFrame();
        }

        public function removePartyMember(_arg_1:String):*
        {
            var _local_2:*;
            if (_arg_1.toLowerCase() != this.rootClass.sfc.myUserName.toLowerCase())
            {
                _local_2 = this.partyMembers.indexOf(_arg_1.toLowerCase());
                if (_local_2 > -1)
                {
                    this.partyMembers.splice(_local_2, 1);
                };
            }
            else
            {
                (this.partyID = -1);
                (this.partyOwner = "");
                (this.partyMembers = new Vector.<String>());
            };
            this.updatePartyFrame();
        }

        public function updatePartyFrame(_arg_1:Object=null):*
        {
            var _local_2:MovieClip;
            var _local_3:int;
            var _local_4:int;
            var _local_5:MovieClip;
            var _local_6:int;
            var _local_7:Object;
            var _local_8:Array;
            var _local_9:Boolean;
            var _local_10:Boolean;
            var _local_11:int;
            var _local_12:String;
            var _local_13:*;
            var _local_14:*;
            _local_2 = null;
            _local_3 = 0;
            _local_4 = 0;
            _local_5 = null;
            _local_6 = 0;
            _local_7 = null;
            _local_8 = [];
            _local_9 = true;
            _local_10 = false;
            if ((((!(_arg_1 == null)) && (!(_arg_1.range == null))) && (_arg_1.range == false)))
            {
                (_local_9 = false);
            };
            if (_arg_1 != null)
            {
                (_local_8 = [_arg_1.unm.toLowerCase()]);
            }
            else
            {
                (_local_10 = true);
                _local_11 = 0;
                while (_local_11 < this.partyMembers.length)
                {
                    _local_8.push(this.partyMembers[_local_11]);
                    _local_11++;
                };
            };
            if (_local_8.length > 0)
            {
                _local_12 = "";
                if (_arg_1 == null)
                {
                    _local_13 = [];
                    (_local_6 = 0);
                    _local_6 = 0;
                    while (_local_6 < this.rootClass.ui.mcPartyFrame.numChildren)
                    {
                        _local_13.push(MovieClip(this.rootClass.ui.mcPartyFrame.getChildAt(_local_6)));
                        _local_6++;
                    };
                    (_local_6 = 0);
                    _local_6 = 0;
                    while (_local_6 < _local_13.length)
                    {
                        (_local_2 = _local_13[_local_6]);
                        _local_14 = _local_2.strName.text;
                        if (this.partyMembers.indexOf(_local_14) == -1)
                        {
                            _local_2.removeEventListener(MouseEvent.CLICK, this.onPartyPanelClick);
                            this.rootClass.ui.mcPartyFrame.removeChild(_local_2);
                        };
                        _local_6++;
                    };
                };
                _local_6 = 0;
                while (_local_6 < _local_8.length)
                {
                    (_local_12 = _local_8[_local_6]);
                    (_local_2 = this.getPartyPanelByName(_local_12));
                    (_local_7 = this.uoTree[_local_12.toLowerCase()]);
                    if (_local_7 == null)
                    {
                        (_local_2.HP.visible = false);
                        (_local_2.MP.visible = false);
                        (_local_2.txtRange.visible = true);
                    }
                    else
                    {
                        if (_local_9)
                        {
                            (_local_3 = _local_7.intHP);
                            (_local_4 = _local_7.intHPMax);
                            (_local_5 = _local_2.HP);
                            if (_local_3 >= 0)
                            {
                                (_local_5.strIntHP.text = String(_local_7.intHP));
                            }
                            else
                            {
                                (_local_5.strIntHP.text = "X");
                            };
                            if (_local_3 < 0)
                            {
                                (_local_3 = 0);
                            };
                            (_local_5.intHPbar.x = -(_local_5.intHPbar.width * (1 - ((_local_4 > 0) ? (_local_3 / _local_4) : 0))));
                            (_local_3 = _local_7.intMP);
                            (_local_4 = _local_7.intMPMax);
                            (_local_5 = _local_2.MP);
                            if (_local_3 >= 0)
                            {
                                (_local_5.strIntMP.text = String(_local_7.intMP));
                            }
                            else
                            {
                                (_local_5.strIntMP.text = "X");
                            };
                            if (_local_3 < 0)
                            {
                                (_local_3 = 0);
                            };
                            (_local_5.intMPbar.x = -(_local_5.intMPbar.width * (1 - ((_local_4 > 0) ? (_local_3 / _local_4) : 0))));
                            (_local_2.HP.visible = true);
                            (_local_2.MP.visible = true);
                            (_local_2.txtRange.visible = false);
                        }
                        else
                        {
                            (_local_2.HP.visible = false);
                            (_local_2.MP.visible = false);
                            (_local_2.txtRange.visible = true);
                        };
                    };
                    if (_local_10)
                    {
                        (_local_2.y = int(((_local_2.height + 2) * _local_6)));
                    };
                    (_local_2.partyLead.visible = (_local_12.toLowerCase() == this.partyOwner.toLowerCase()));
                    _local_6++;
                };
            }
            else
            {
                (_local_6 = 0);
                while (((this.rootClass.ui.mcPartyFrame.numChildren > 0) && (_local_6 < 10)))
                {
                    (_local_2 = MovieClip(this.rootClass.ui.mcPartyFrame.getChildAt(0)));
                    _local_2.removeEventListener(MouseEvent.CLICK, this.onPartyPanelClick);
                    this.rootClass.ui.mcPartyFrame.removeChildAt(0);
                    _local_6++;
                };
            };
            (this.rootClass.ui.mcPortrait.partyLead.visible = (this.partyOwner.toLowerCase() == this.rootClass.sfc.myUserName));
            if (this.rootClass.partyDrag != null)
            {
                this.rootClass.partyDrag.clamp();
                this.rootClass.partyDrag.refresh();
            };
        }

        public function createPartyPanel(_arg_1:Object):MovieClip
        {
            var _local_3:*;
            var _local_2:* = (this.rootClass.ui.mcPartyFrame.numChildren + 1);
            _local_3 = MovieClip(this.rootClass.ui.mcPartyFrame.addChild(new PartyPanel()));
            (_local_3.strName.text = _arg_1.unm);
            (_local_3.HP.visible = false);
            (_local_3.MP.visible = false);
            (_local_3.txtRange.visible = false);
            _local_3.addEventListener(MouseEvent.CLICK, this.onPartyPanelClick, false, 0, true);
            (_local_3.buttonMode = true);
            return (_local_3);
        }

        public function getPartyPanelByName(_arg_1:String):MovieClip
        {
            var _local_2:*;
            var _local_3:MovieClip;
            var _local_4:int;
            _local_2 = this.rootClass.ui.mcPartyFrame.numChildren;
            _local_3 = null;
            _local_4 = 0;
            while (_local_4 < _local_2)
            {
                (_local_3 = MovieClip(this.rootClass.ui.mcPartyFrame.getChildAt(_local_4)));
                if (_local_3.strName.text == _arg_1.toLowerCase())
                {
                    return (_local_3);
                };
                _local_4++;
            };
            return (this.createPartyPanel({"unm":_arg_1.toLowerCase()}));
        }

        public function onPartyPanelClick(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:Avatar;
            _local_2 = MovieClip(_arg_1.currentTarget);
            _local_3 = {};
            (_local_3.strUsername = _local_2.strName.text);
            if (_arg_1.shiftKey)
            {
                _local_4 = this.getAvatarByUserName(_local_3.strUsername.toLowerCase());
                if (((((!(_local_4 == null)) && (!(_local_4.pMC == null))) && (!(_local_4.dataLeaf == null))) && (_local_4.dataLeaf.strFrame == this.myAvatar.dataLeaf.strFrame)))
                {
                    this.setTarget(_local_4);
                };
            }
            else
            {
                this.rootClass.ui.cMenu.fOpenWith("party", _local_3);
            };
        }

        public function partyInvite(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["pi", _arg_1], "str", 1);
        }

        public function partyKick(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["pk", _arg_1], "str", 1);
        }

        public function partyLeave():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["pl"], "str", 1);
        }

        public function partySummon(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["ps", _arg_1], "str", 1);
        }

        public function acceptPartySummon(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "gp", ["psa"], "str", 1);
                if (_arg_1.strF == null)
                {
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["goto", _arg_1.unm], "str", 1);
                }
                else
                {
                    this.moveToCell(_arg_1.strF, _arg_1.strP);
                };
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "gp", ["psd", _arg_1.unm], "str", 1);
            };
        }

        public function partyUpdate(_arg_1:String, _arg_2:String):void
        {
        }

        public function partyPromote(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["pp", _arg_1], "str", 1);
        }

        public function partyDisband():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "gp", ["pc"], "str", 1);
        }

        public function isPartyFull():Boolean
        {
            return (this.partyMembers.length >= 4);
        }

        public function _SafeStr_1(_arg_1:*):*
        {
            var _local_2:*;
            var _local_3:*;
            (_arg_1 = _arg_1.toLowerCase());
            _local_2 = this.uoTree[this.rootClass.sfc.myUserName];
            _local_3 = this.uoTree[String(_arg_1).toLowerCase()];
            if (((_local_2.intState == 1) && ((_local_2.pvpTeam == null) || (_local_2.pvpTeam == -1))))
            {
                if (((!(_local_3 == null)) && (!(_local_2.uoName == _local_3.uoName))))
                {
                    if ((("nogoto" in this.map) && (this.map.nogoto)))
                    {
                        this.rootClass.chatF.pushMsg("warning", "/goto can't target players within this map.", "SERVER", "", 0);
                        return;
                    };
                    if (_local_2.strFrame != _local_3.strFrame)
                    {
                        this.moveToCell(_local_3.strFrame, _local_3.strPad);
                    };
                }
                else
                {
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["goto", _arg_1], "str", 1);
                };
            };
        }

        public function pull(_arg_1:*):*
        {
            (_arg_1 = _arg_1.toLowerCase());
            this.rootClass.sfc.sendXtMessage("zm", "cmd", ["pull", _arg_1], "str", 1);
        }

        public function requestFriend(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "requestFriend", [_arg_1], "str", 1);
        }

        public function addFriend(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "addFriend", [_arg_1.unm], "str", 1);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "declineFriend", [_arg_1.unm], "str", 1);
            };
        }

        public function deleteFriend(_arg_1:int, _arg_2:*):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "deleteFriend", [_arg_1, _arg_2], "str", 1);
        }

        public function guildInvite(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "guild", ["gi", _arg_1], "str", 1);
        }

        public function guildRemove(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "guild", ["gr", _arg_1.userName], "str", 1);
            };
        }

        public function guildPromote(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "guild", ["gp", _arg_1], "str", 1);
        }

        public function guildDemote(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "guild", ["gd", _arg_1], "str", 1);
        }

        public function doGuildAccept(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "guild", ["ga", _arg_1.guildID, _arg_1.owner], "str", 1);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "guild", ["gdi", _arg_1.guildID, _arg_1.owner], "str", 1);
            };
        }

        public function setGuildMOTD(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "guild", ["motd", _arg_1], "str", 1);
        }

        public function createGuild(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "guild", ["gc", _arg_1.guildName], "str", 1);
            };
        }

        public function addMemSlots(_arg_1:int):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "guild", ["slots", _arg_1], "str", 1);
        }

        public function renameGuild(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "guild", ["rename", _arg_1.guildName], "str", 1);
            };
        }

        public function requestPVPQueue(_arg_1:String, _arg_2:int=-1):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "PVPQr", [_arg_1, _arg_2], "str", this.rootClass.world.curRoom);
        }

        public function handlePVPQueue(_arg_1:Object):void
        {
            var _local_2:MovieClip;
            if (_arg_1.bitSuccess == 1)
            {
                (this.PVPQueue.warzone = _arg_1.warzone);
                (this.PVPQueue.ts = new Date().getTime());
                (this.PVPQueue.avgWait = _arg_1.avgWait);
                this.rootClass.showMCPVPQueue();
            }
            else
            {
                (this.PVPQueue.warzone = "");
                (this.PVPQueue.ts = -1);
                (this.PVPQueue.avgWait = -1);
                this.rootClass.hideMCPVPQueue();
            };
            _local_2 = this.rootClass.ui.mcPopup;
            if (((_local_2.currentLabel == "PVPPanel") && (!(_local_2.mcPVPPanel == null))))
            {
                _local_2.mcPVPPanel.updateBody();
            };
            this.rootClass.closeModalByStrBody("A new Warzone battle has started!");
        }

        public function updatePVPAvgWait(_arg_1:int):void
        {
            (this.PVPQueue.avgWait = _arg_1);
        }

        public function duelExpire():*
        {
            this.rootClass.closeModalByStrBody("has challenged you to a duel.");
        }

        public function receivePVPInvite(_arg_1:Object):*
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            _local_2 = new ModalMC();
            _local_3 = {};
            _local_4 = this.getWarzoneByWarzoneName(_arg_1.warzone);
            (_local_3.strBody = (("A new Warzone battle has started!  Will you join " + _local_4.nam) + "?"));
            (_local_3.greedy = true);
            (_local_3.params = {});
            (_local_3.callback = this.replyToPVPInvite);
            this.rootClass.ui.ModalStack.addChild(_local_2);
            this.rootClass.ui.mcPopup.onClose();
            this.rootClass.hideMCPVPQueue();
            _local_2.init(_local_3);
        }

        public function replyToPVPInvite(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.sendPVPInviteAccept();
            }
            else
            {
                this.sendPVPInviteDecline();
            };
        }

        public function sendPVPInviteAccept():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "PVPIr", ["1"], "str", this.rootClass.world.curRoom);
        }

        public function sendPVPInviteDecline():void
        {
            this.rootClass.sfc.sendXtMessage("zm", "PVPIr", ["0"], "str", this.rootClass.world.curRoom);
        }

        public function sendDuelInvite(_arg_1:String):void
        {
            this.rootClass.sfc.sendXtMessage("zm", "duel", [_arg_1], "str", 1);
        }

        public function doDuelAccept(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.sfc.sendXtMessage("zm", "da", [_arg_1.unm], "str", 1);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "dd", [_arg_1.unm], "str", 1);
            };
        }

        public function getWarzoneByName(_arg_1:String):*
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.PVPMaps.length)
            {
                if (this.PVPMaps[_local_2].nam == _arg_1)
                {
                    return (this.PVPMaps[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getWarzoneByWarzoneName(_arg_1:String):*
        {
            var _local_2:int;
            _local_2 = 0;
            while (_local_2 < this.PVPMaps.length)
            {
                if (this.PVPMaps[_local_2].warzone == _arg_1)
                {
                    return (this.PVPMaps[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function setPVPFactionData(_arg_1:Array):void
        {
            if (_arg_1 != null)
            {
                (this.PVPFactions = _arg_1);
            }
            else
            {
                (this.PVPFactions = []);
            };
        }

        public function attachMovieFront(_arg_1:*):MovieClip
        {
            var _local_2:MovieClip;
            var _local_3:Class;
            var _local_4:*;
            var _local_5:*;
            if (((_arg_1 == null) || (!(this.ldr_map.contentLoaderInfo.applicationDomain.hasDefinition(_arg_1)))))
            {
                trace(((("[Load] ERR missing linkage " + _arg_1) + " map ") + this.strMapName));
                return (null);
            };
            _local_3 = (this.ldr_map.contentLoaderInfo.applicationDomain.getDefinition(_arg_1) as Class);
            _local_4 = true;
            if (this.FG.numChildren)
            {
                (_local_2 = MovieClip(this.FG.getChildAt(0)));
                _local_5 = (_local_2.constructor as Class);
                if (_local_5 == _local_3)
                {
                    (_local_4 = false);
                };
            };
            if (_local_4)
            {
                this.removeMovieFront();
                (_local_2 = MovieClip(this.FG.addChild(new (_local_3)())));
                (this.FG.mouseChildren = true);
            };
            if (_local_2 != null)
            {
                (this.frontFile = ((this.strMapName + ":") + _arg_1));
            };
            return (_local_2);
        }

        public function attachMovieFrontMenu(_arg_1:*):MovieClip
        {
            var _local_2:MovieClip;
            var _local_3:Class;
            var _local_4:*;
            var _local_5:*;
            _local_3 = (this.getClass(_arg_1) as Class);
            _local_4 = true;
            if (this.FG.numChildren)
            {
                (_local_2 = MovieClip(this.FG.getChildAt(0)));
                _local_5 = (_local_2.constructor as Class);
                if (_local_5 == _local_3)
                {
                    (_local_4 = false);
                };
            };
            if (_local_4)
            {
                this.removeMovieFront();
                (_local_2 = MovieClip(this.FG.addChild(new (_local_3)())));
                (this.FG.mouseChildren = true);
            };
            if (_local_2 != null)
            {
                (this.frontFile = ("menu:" + _arg_1));
            };
            return (_local_2);
        }

        public function removeMovieFront():*
        {
            var _local_1:int;
            _local_1 = 0;
            while (((this.FG.numChildren > 0) && (_local_1 < 100)))
            {
                _local_1++;
                this.FG.removeChildAt(0);
            };
            if ((getTimer() - this.mfLoadTS) >= 50)
            {
                this.rootClass.ldrMC.closeHistory(this.FG);
            };
            (this.rootClass.stage.focus = null);
            (this.frontFile = null);
        }

        public function getMovieFront():*
        {
            if (((this.FG.numChildren > 0) && (!(this.FG.getChildAt(0) == null))))
            {
                return (this.FG.getChildAt(0));
            };
            return (null);
        }

        public function isMovieFront(_arg_1:String):Boolean
        {
            var _local_2:MovieClip;
            var _local_3:Class;
            var _local_4:*;
            var _local_5:*;
            if (((_arg_1 == null) || (!(this.ldr_map.contentLoaderInfo.applicationDomain.hasDefinition(_arg_1)))))
            {
                return (false);
            };
            _local_3 = (this.ldr_map.contentLoaderInfo.applicationDomain.getDefinition(_arg_1) as Class);
            _local_4 = false;
            if (this.FG.numChildren)
            {
                (_local_2 = MovieClip(this.FG.getChildAt(0)));
                _local_5 = (_local_2.constructor as Class);
                if (_local_5 == _local_3)
                {
                    (_local_4 = true);
                };
            };
            return (_local_4);
        }

        public function loadMovieFront(_arg_1:String, _arg_2:String="Game Files"):void
        {
            this.removeMovieFront();
            (this.frontFile = _arg_1);
            this.rootClass.ldrMC.loadFile(this.FG, _arg_1, _arg_2);
            (this.mfLoadTS = getTimer());
        }

        public function showPreL():*
        {
            if (((this.preLMC == null) || (!(MovieClip(this).contains(this.preLMC)))))
            {
                (this.preLMC = new PreL());
                addChild(this.preLMC);
                (this.preLMC.x = ((960 / 2) - (this.preLMC.width / 2)));
                (this.preLMC.y = ((550 / 2) - (this.preLMC.height / 2)));
            };
        }

        private function mobileActive():Boolean
        {
            if (!this.mobileClsLooked)
            {
                (this.mobileClsLooked = true);
                try
                {
                    (this.mobileCls = getDefinitionByName("liteAssets.mobile.Mobile"));
                }
                catch(eMob:Error)
                {
                };
            };
            return ((!(this.mobileCls == null)) && (this.mobileCls.active == true));
        }

        public function toggleFPS():void
        {
            (this.rootClass.ui.mcFPS.visible = (!(this.rootClass.ui.mcFPS.visible)));
        }

        private function calculateFPS():void
        {
            var _local_1:Number;
            var _local_2:int;
            var _local_3:int;
            var _local_4:*;
            var _local_5:Boolean;
            var _local_6:int;
            var _local_7:Number;
            var _local_8:int;
            var _local_9:Number;
            try
            {
                if (this.fpsTS != 0)
                {
                    _local_1 = getTimer();
                    _local_2 = (_local_1 - this.fpsTS);
                    _local_3 = 0;
                    if (this.ticklist.length == this.TICK_MAX)
                    {
                        (_local_3 = this.ticklist.shift());
                    };
                    this.ticklist.push(_local_2);
                    (this.ticksum = ((this.ticksum + _local_2) - _local_3));
                    _local_4 = (1000 / (this.ticksum / this.ticklist.length));
                    if (++this.crowdTicks >= 48)
                    {
                        (this.crowdTicks = 0);
                        this.rootClass.crowdSample(_local_4);
                    };
                    if (this.rootClass.ui.mcFPS.visible)
                    {
                        (this.rootClass.ui.mcFPS.txtFPS.text = _local_4.toPrecision(4));
                    };
                    if ((((this.rootClass.userPreference.data.quality == "AUTO") && (this.ticklist.length == this.TICK_MAX)) && ((++this.fpsQualityCounter % 24) == 0)))
                    {
                        _local_5 = this.mobileActive();
                        _local_6 = this.arrQuality.indexOf(this.rootClass.stage.quality.toLowerCase());
                        if ((((_local_5) && (!(_local_6 == 0))) && (!(_local_6 == 1))))
                        {
                            (_local_6 = 1);
                            (this.rootClass.stage.quality = StageQuality.MEDIUM);
                        };
                        this.fpsArrayQuality.push(_local_4);
                        if (this.fpsArrayQuality.length == 5)
                        {
                            _local_7 = 0;
                            _local_8 = 0;
                            while (_local_8 < this.fpsArrayQuality.length)
                            {
                                (_local_7 = (_local_7 + this.fpsArrayQuality[_local_8]));
                                _local_8++;
                            };
                            _local_9 = (_local_7 / this.fpsArrayQuality.length);
                            if (_local_5)
                            {
                                (this.fpsMobileUp = ((_local_9 >= 23) ? (this.fpsMobileUp + 1) : 0));
                                if (((_local_6 == 1) && (_local_9 < 20)))
                                {
                                    (this.rootClass.stage.quality = StageQuality.LOW);
                                    (this.fpsMobileUp = 0);
                                }
                                else
                                {
                                    if (((_local_6 == 0) && (this.fpsMobileUp >= 2)))
                                    {
                                        (this.rootClass.stage.quality = StageQuality.MEDIUM);
                                        (this.fpsMobileUp = 0);
                                    };
                                };
                            }
                            else
                            {
                                (this.fpsMobileUp = 0);
                                if (((_local_9 < 12) && (_local_6 > 0)))
                                {
                                    (this.rootClass.stage.quality = this.arrQuality[(_local_6 - 1)]);
                                };
                                if ((((_local_9 >= 12) && (_local_6 >= 0)) && (_local_6 < 2)))
                                {
                                    (this.rootClass.stage.quality = this.arrQuality[(_local_6 + 1)]);
                                };
                            };
                            (this.fpsArrayQuality.length = 0);
                        };
                    };
                };
                (this.fpsTS = getTimer());
            }
            catch(e)
            {
            };
        }

        public function markZSortDirty():void
        {
            (this._zSortDirty = true);
        }

        public function onZmanagerEnterFrame(_arg_1:Event):*
        {
            var _local_2:MovieClip;
            var _local_3:int;
            var _local_4:Number;
            var _local_5:Number;
            var _local_6:int;
            var _local_7:int;
            var _local_8:int;
            var _local_9:uint;
            var _local_10:Boolean;
            var _local_11:int;
            var _local_12:DisplayObject;
            var _local_13:MovieClip;
            var _local_14:*;
            var _local_15:*;
            var _local_16:Number;
            this.calculateFPS();
            this._zSortFrameCount++;
            if (((!(this._zSortDirty)) && (this._zSortFrameCount < Z_SORT_INTERVAL)))
            {
                return;
            };
            (this._zSortFrameCount = 0);
            (this._zSortDirty = false);
            ZSortItemPool.releaseAll(this.zSortArr);
            (this.zSortArr.length = 0);
            _local_3 = this.CHARS.numChildren;
            _local_4 = ((_local_3 > 0) ? this.CHARS.getChildAt(0).y : 0);
            _local_6 = 1;
            while (_local_6 < _local_3)
            {
                (_local_5 = this.CHARS.getChildAt(_local_6).y);
                if (_local_5 < _local_4) break;
                (_local_4 = _local_5);
                _local_6++;
            };
            if (_local_6 < _local_3)
            {
                _local_6 = 0;
                while (_local_6 < _local_3)
                {
                    (_local_2 = MovieClip(this.CHARS.getChildAt(_local_6)));
                    this.zSortArr.push(ZSortItemPool.getItem(_local_2, _local_2.y));
                    _local_6++;
                };
                this.zSortArr.sort(zSortCompare);
                _local_11 = 0;
                while (_local_11 < this.zSortArr.length)
                {
                    (_local_2 = this.zSortArr[_local_11].mc);
                    if (this.CHARS.getChildAt(_local_11) != _local_2)
                    {
                        this.CHARS.swapChildrenAt(this.CHARS.getChildIndex(_local_2), _local_11);
                    };
                    _local_11++;
                };
            };
            _local_7 = getTimer();
            _local_8 = (this.CHARS.numChildren - 1);
            while (_local_8 >= 0)
            {
                _local_12 = this.CHARS.getChildAt(_local_8);
                if (((_local_12.hasOwnProperty("fxDeadline")) && (_local_7 > MovieClip(_local_12).fxDeadline)))
                {
                    try
                    {
                        this.CHARS.removeChildAt(_local_8);
                        MovieClip(_local_12).stop();
                        this.rootClass.recursiveStopSafe(MovieClip(_local_12));
                    }
                    catch(eFX:Error)
                    {
                    };
                }
                else
                {
                    if (((_local_12.hasOwnProperty("isSpell")) && (MovieClip(_local_12).isSpell)))
                    {
                        _local_13 = MovieClip(_local_12);
                        if ((((((_local_13.hasOwnProperty("_disposed")) && (_local_13._disposed)) || (_local_13.tMC == null)) || (_local_13.tMC.parent == null)) || (_local_13.currentFrame == _local_13.totalFrames)))
                        {
                            _local_13.killSpell();
                        };
                    };
                };
                _local_8--;
            };
            if (((this.strMapName == "trickortreat") && (this.strFrame == "Enter")))
            {
                if (this.CHARS.getChildByName("mcPlayerNPCTrickOrTreat"))
                {
                    this.CHARS.setChildIndex(this.CHARS.getChildByName("mcPlayerNPCTrickOrTreat"), (this.CHARS.numChildren - 1));
                }
                else
                {
                    try
                    {
                        _local_14 = this.getMonsters(1)[0].pMC;
                        if (_local_14)
                        {
                            this.CHARS.setChildIndex(_local_14, (this.CHARS.numChildren - 1));
                        };
                    }
                    catch(e)
                    {
                    };
                };
            }
            else
            {
                if (((this.strMapName == "caroling") && (this.strFrame == "Enter")))
                {
                    if (this.CHARS.getChildByName("mcPlayerNPCCaroling"))
                    {
                        this.CHARS.setChildIndex(this.CHARS.getChildByName("mcPlayerNPCCaroling"), (this.CHARS.numChildren - 1));
                    }
                    else
                    {
                        try
                        {
                            _local_15 = this.getMonsters(1)[0].pMC;
                            if (_local_15)
                            {
                                this.CHARS.setChildIndex(_local_15, (this.CHARS.numChildren - 1));
                            };
                        }
                        catch(e)
                        {
                        };
                    };
                };
            };
            if (this.EFAO.xpc++ > this.EFAO.xpn)
            {
                (this.EFAO.xpc = 0);
                try
                {
                    if (this.rootClass.stage == null)
                    {
                        this.killTimers();
                        this.killListeners();
                        return;
                    };
                    _local_16 = new Date().getTime();
                    if (((!(this.rootClass.stage == null)) && (!(this.myAvatar.objData.iBoostXP == null))))
                    {
                        if ((this.rootClass.ui.mcPortrait.iconBoostXP.boostTS + (this.rootClass.ui.mcPortrait.iconBoostXP.iBoostXP * 1000)) < (_local_16 + 1000))
                        {
                            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", ["-", "xpboost"], "str", -1);
                        };
                    };
                    if (((!(this.rootClass.stage == null)) && (!(this.myAvatar.objData.iBoostG == null))))
                    {
                        if ((this.rootClass.ui.mcPortrait.iconBoostG.boostTS + (this.rootClass.ui.mcPortrait.iconBoostG.iBoostG * 1000)) < (_local_16 + 1000))
                        {
                            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", ["-", "gboost"], "str", -1);
                        };
                    };
                    if (((!(this.rootClass.stage == null)) && (!(this.myAvatar.objData.iBoostRep == null))))
                    {
                        if ((this.rootClass.ui.mcPortrait.iconBoostRep.boostTS + (this.rootClass.ui.mcPortrait.iconBoostRep.iBoostRep * 1000)) < (_local_16 + 1000))
                        {
                            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", ["-", "repboost"], "str", -1);
                        };
                    };
                    if (((!(this.rootClass.stage == null)) && (!(this.myAvatar.objData.iBoostCP == null))))
                    {
                        if ((this.rootClass.ui.mcPortrait.iconBoostCP.boostTS + (this.rootClass.ui.mcPortrait.iconBoostCP.iBoostCP * 1000)) < (_local_16 + 1000))
                        {
                            this.rootClass.sfc.sendXtMessage("zm", "serverUseItem", ["-", "cpboost"], "str", -1);
                        };
                    };
                }
                catch(e:Error)
                {
                };
            };
            if (!this.combatDisplayTime)
            {
                (this.combatDisplayTime = getTimer());
            };
            _local_9 = getTimer();
            _local_10 = false;
            if ((_local_9 - this.combatDisplayTime) >= 250)
            {
                if (this.actionResults.length > 0)
                {
                    this.showActionImpact(this.actionResults.shift());
                    (_local_10 = true);
                };
                if (this.actionResultsAura.length > 0)
                {
                    this.showAuraImpact(this.actionResultsAura.shift());
                    (_local_10 = true);
                };
                if (this.actionResultsMon.length > 0)
                {
                    this.showActionImpact(this.actionResultsMon.shift());
                    (_local_10 = true);
                };
                if (_local_10)
                {
                    (this.combatDisplayTime = getTimer());
                };
            };
        }

        public function iaTrigger(_arg_1:MovieClip):*
        {
            var _local_2:*;
            var _local_3:int;
            if (this.coolDown("doIA"))
            {
                _local_2 = [];
                _local_2.push(_arg_1.iaType);
                _local_2.push(_arg_1.name);
                if (("iaPathMC" in _arg_1))
                {
                    _local_2.push(this.myAvatar.dataLeaf.strFrame);
                }
                else
                {
                    _local_2.push(_arg_1.iaFrame);
                };
                if (("iaStr" in _arg_1))
                {
                    _local_2.push(_arg_1.iaStr);
                };
                if (("iaPathMC" in _arg_1))
                {
                    _local_2.push(_arg_1.iaPathMC);
                };
                _local_3 = 0;
                while (_local_3 < _local_2.length)
                {
                    _local_3++;
                };
                this.rootClass.sfc.sendXtMessage("zm", "ia", _local_2, "str", 1);
            };
        }

        public function actCastRequest(_arg_1:Object):void
        {
            var _local_2:Array;
            var _local_3:Array;
            var _local_4:Object;
            _local_2 = ["castr"];
            _local_3 = [];
            switch (_arg_1.typ)
            {
                case "sia":
                    if (this.coolDown("doIA"))
                    {
                        _local_4 = {};
                        (_local_4.typ = "sia");
                        (_local_4.callback = this.actCastTrigger);
                        (_local_4.args = _arg_1);
                        (_local_4.dur = Number(_arg_1.sAccessCD));
                        (_local_4.txt = _arg_1.sMsg);
                        this.rootClass.ui.mcCastBar.fOpenWith(_local_4);
                        _local_3.push(1);
                        _local_3.push(_arg_1.ID);
                    };
                    break;
            };
            if (_local_3.length > 0)
            {
                this.rootClass.sfc.sendXtMessage("zm", _local_2, _local_3, "str", 1);
            };
        }

        public function actCastTrigger(_arg_1:Object):void
        {
            switch (_arg_1.typ)
            {
                case "sia":
                    this.siaTrigger(_arg_1);
                    return;
            };
        }

        public function siaTrigger(_arg_1:Object):void
        {
            this.rootClass.sfc.sendXtMessage("zm", ["castt"], [], "str", 1);
        }

        public function uoTreeLeaf(_arg_1:*):Object
        {
            if (this.uoTree[_arg_1.toLowerCase()] == null)
            {
                (this.uoTree[_arg_1.toLowerCase()] = {});
            };
            return (this.uoTree[_arg_1.toLowerCase()]);
        }

        public function myLeaf():Object
        {
            return (this.uoTreeLeaf(this.rootClass.sfc.myUserName));
        }

        public function uoTreeLeafSet(_arg_1:*, _arg_2:Object):*
        {
            var _local_3:*;
            var _local_5:*;
            var _local_6:*;
            if (this.uoTree[_arg_1.toLowerCase()] == null)
            {
                (this.uoTree[_arg_1.toLowerCase()] = {});
            };
            _local_3 = this.uoTree[_arg_1.toLowerCase()];
            var _local_4:* = [];
            for (var _local_9:* in _arg_2)
            {
                _local_5 = _local_9;
                _local_9;
                (_local_3[_local_5] = _arg_2[_local_5]);
                _local_6 = this.getAvatarByUserName(_arg_1);
                if (((!(_local_6 == null)) && (!(_local_6.objData == null))))
                {
                    (_local_6.objData[_local_5] = _arg_2[_local_5]);
                };
            };
        }

        public function manageAreaUser(_arg_1:String, _arg_2:String):void
        {
            var _local_3:int;
            (_arg_1 = _arg_1.toLowerCase());
            if (_arg_2 == "+")
            {
                if (this.areaUsers.indexOf(_arg_1) == -1)
                {
                    this.areaUsers.push(_arg_1);
                };
            }
            else
            {
                _local_3 = this.areaUsers.indexOf(_arg_1);
                if (_local_3 > -1)
                {
                    this.areaUsers.splice(_local_3, 1);
                };
            };
            this.rootClass.updateAreaName();
        }

        public function updateAreaUserCount():void
        {
        }

        public function setAllCloakVisibility():void
        {
            var _local_1:Array;
            var _local_2:Avatar;
            _local_1 = this.getUsersByCell(this.myAvatar.dataLeaf.strFrame);
            for each (var _local_5:* in _local_1)
            {
                _local_2 = _local_5;
                _local_5;
                _local_2.pMC.setCloakVisibility(_local_2.dataLeaf.showCloak);
            };
        }

        public function queueDungeon(_arg_1:String):void
        {
            if (this.coolDown("dungeonQueue"))
            {
                this.rootClass.sfc.sendXtMessage("zm", "dungeonQueue", [_arg_1], "str", this.curRoom);
            };
        }

        public function rejoinDungeon():void
        {
            if (this.coolDown("dungeonRejoin"))
            {
                this.rootClass.sfc.sendXtMessage("zm", "dungeonRejoin", [], "str", this.curRoom);
            };
        }

        public function pendBusy(_arg_1:String):Boolean
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:int;
            var _local_5:Boolean;
            _local_2 = this.pend[_arg_1];
            if (_local_2 == null)
            {
                return (false);
            };
            _local_3 = this.rootClass.sfc;
            _local_4 = getTimer();
            _local_5 = ((_local_2.t > _local_3.resumedAt) || ((_local_4 - _local_3.resumedAt) > 3000));
            if ((((!(_local_3.resuming)) && (_local_5)) && ((_local_3.taken(_local_2.n)) || ((_local_4 - _local_2.t) > 15000))))
            {
                delete this.pend[_arg_1];
                return (false);
            };
            this.rootClass.chatF.pushMsg("warning", "Please wait, your last request is still being processed.", "SERVER", "", 0);
            return (true);
        }

        public function pendSet(_arg_1:String):void
        {
            (this.pend[_arg_1] = {
                "t":getTimer(),
                "n":this.rootClass.sfc.sentCount
            });
        }

        private function pendKeep(_arg_1:Object):Boolean
        {
            var _local_2:*;
            _local_2 = this.rootClass.sfc;
            return (((_local_2.resuming) || ((getTimer() - _local_2.resumedAt) <= 3000)) && (!(_local_2.taken(_arg_1.n))));
        }

        public function pendDone(_arg_1:String):void
        {
            var _local_2:Array;
            var _local_3:String;
            _local_2 = [];
            for (var _local_6:* in this.pend)
            {
                _local_3 = _local_6;
                _local_6;
                if ((((_local_3 == _arg_1) || (_local_3.indexOf((_arg_1 + ":")) == 0)) && (!(this.pendKeep(this.pend[_local_3])))))
                {
                    _local_2.push(_local_3);
                };
            };
            for each (_local_6 in _local_2)
            {
                _local_3 = _local_6;
                _local_6;
                delete this.pend[_local_3];
            };
        }

        public function pendClearAll():void
        {
            var _local_1:Array;
            var _local_2:String;
            _local_1 = [];
            for (var _local_5:* in this.pend)
            {
                _local_2 = _local_5;
                _local_5;
                if (!this.pendKeep(this.pend[_local_2]))
                {
                    _local_1.push(_local_2);
                };
            };
            for each (_local_5 in _local_1)
            {
                _local_2 = _local_5;
                _local_5;
                delete this.pend[_local_2];
            };
        }

        public function coolDown(_arg_1:String):Boolean
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            _local_2 = this.lock[_arg_1];
            _local_3 = new Date();
            _local_4 = _local_3.getTime();
            _local_5 = (_local_4 - _local_2.ts);
            if (_local_5 < _local_2.cd)
            {
                this.rootClass.chatF.pushMsg("warning", "Action taken too quickly, try again in a moment.", "SERVER", "", 0);
                return (false);
            };
            (_local_2.ts = _local_4);
            return (true);
        }

        public function copyAvatarMC(mcChar:MovieClip):void
        {
            var copier:AvatarMCCopier;
            copier = new AvatarMCCopier(this);
            try
            {
                copier.copyTo(mcChar);
            }
            catch(e:Error)
            {
                rootClass.debugMessage(("copyAvatarMC failed: " + e.message));
                copier.forceComplete();
            };
        }

        public function doLoadPet(_arg_1:Avatar):Boolean
        {
            if (((!(this.rootClass.uoPref.bPet)) && (_arg_1 == this.myAvatar)))
            {
                return (false);
            };
            if (((!(_arg_1 == this.myAvatar)) && (this.hideOtherPets)))
            {
                return (false);
            };
            return (true);
        }

        public function get Scale():Number
        {
            return (this.SCALE);
        }

        public function get bankinfo():BankController
        {
            return (this.bankController);
        }


    }
}//package 

// _SafeStr_1 = "goto" (String#5678)


