// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameInvAQ

package 
{
    import flash.geom.Matrix;
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import liteAssets.mobile.TouchScroll;
    import flash.geom.Rectangle;
    import flash.display.Stage;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.display.DisplayObject;
    import flash.text.TextFormat;
    import flash.display.Graphics;
    import flash.display.BitmapData;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.FocusEvent;
    import flash.events.TimerEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class LPFFrameInvAQ extends LPFFrame 
    {

        public static const ROW_H:int = 30;
        public static const LIST_W:int = 398;
        private static const POOL_MAX:int = 16;
        private static const TAB_ALL:int = 0;
        private static const TAB_ITEMS:int = 1;
        private static const TAB_CLASS:int = 2;
        private static const TAB_MISC:int = 3;
        private static const TAB_HOUSE:int = 4;
        private static const LIST_Y:int = 100;
        private static const LIST_H:int = 336;
        private static const TAB_Y:int = 70;
        private static const TAB_H:int = 24;
        private static const TAB_PAD:int = 3;
        private static const UNKNOWN_RANK:int = 10000;
        private static const SORT_ORDER:Array = ["Note", "Resource", "Item", "Quest Item", "ServerUse", "Enhancement", "Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand", "Class", "Armor", "Helm", "Cape", "Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring", "Pet"];
        private static const EMPTY:Array = [];
        private static const INV_SUBFILTERS:Array = [{
            "label":"Show All",
            "icon":"iipack",
            "k":"*"
        }, {
            "label":"Show only equipped",
            "icon":"iCheck",
            "k":"eq"
        }, {
            "label":"Show only weapons",
            "icon":"iwsword",
            "k":"Weapon"
        }, {
            "label":"Show only armor",
            "icon":"iwarmor",
            "k":"ar"
        }, {
            "label":"Show only helms",
            "icon":"iihelm",
            "k":"he"
        }, {
            "label":"Show only capes",
            "icon":"iicape",
            "k":"ba"
        }, {
            "label":"Show only pets",
            "icon":"iipet",
            "k":"pe"
        }, {
            "label":"Show only accessories",
            "icon":"iin1",
            "k":"am"
        }, {
            "label":"Show only items",
            "icon":"iibag",
            "k":"it"
        }, {
            "label":"Show only potions & elixirs",
            "icon":"ich1",
            "k":"pots"
        }, {
            "label":"Show only favorites",
            "icon":"favstar",
            "k":"fav"
        }];
        private static const HOUSE_SUBFILTERS:Array = [{
            "label":"Show All",
            "icon":"iipack",
            "k":"*"
        }, {
            "label":"Show only equipped",
            "icon":"iCheck",
            "k":"eq"
        }, {
            "label":"Show only houses",
            "icon":"ihhouse",
            "k":"House"
        }, {
            "label":"Show only walls",
            "icon":"ihwall",
            "k":"Wall Item"
        }, {
            "label":"Show only floors",
            "icon":"ihfloor",
            "k":"Floor Item"
        }];
        private static const INV_FILTER_MAP:Object = {
            "Weapon":["Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand"],
            "ar":["Class", "Armor"],
            "he":["Helm"],
            "ba":["Cape"],
            "pe":["Pet"],
            "am":["Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring"],
            "it":["Note", "Resource", "Item", "Quest Item", "ServerUse"],
            "pots":["Item"]
        };
        private static var sortRank:Object = null;
        private static var lastTab:int = 0;
        private static var mtx:Matrix = new Matrix();
        private static var goldIconClass:Class = null;
        private static var goldIconClassChecked:Boolean = false;
        private static var coinsIconClass:Class = null;
        private static var coinsIconClassChecked:Boolean = false;
        private static const ROW_FILL_MTX:Matrix = new Matrix();

        private var rootClass:MovieClip;
        private var closed:Boolean = false;
        private var tabDefs:Array;
        private var tabIdx:int = 0;
        private var subIdx:int = 0;
        private var tabCounts:Array = [0, 0, 0, 0, 0, 0];
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var view:Array = [];
        private var selItem:Object;
        private var scrollY:int = 0;
        private var touchScroll:TouchScroll;
        private var tabTouch:TouchScroll;
        private var listX:int = 50;
        private var listW:int = 252;
        private var rowW:int = 242;
        private var activeRows:Object = {};
        private var rowPool:Array = [];
        private var tmpKeys:Array = [];
        private var scrollRectR:Rectangle = new Rectangle();
        private var thumbH:int = 0;
        private var dragOff:Number = 0;
        private var dragStage:Stage;
        private var searchBox:Sprite;
        private var tfSearch:TextField;
        private var tfPlaceholder:TextField;
        private var btnQ:Sprite;
        private var btnE:Sprite;
        private var tabClip:Sprite;
        private var tabSprites:Array = [];
        private var tabLabels:Array = [];
        private var tabW:Array = [];
        private var tabTotalW:int = 0;
        private var tabScroll:int = 0;
        private var stripW:int = 0;
        private var subStrip:Sprite;
        private var subSets:Array = [];
        private var subBtns:Array = [];
        private var subEnabled:Array = [];
        private var listArea:Sprite;
        private var listBg:Shape;
        private var listBorder:Shape;
        private var listHolder:Sprite;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var tfEmpty:TextField;
        private var goldPill:Sprite;
        private var acPill:Sprite;
        private var goldIcon:DisplayObject;
        private var coinsIcon:DisplayObject;
        private var goldCR:Rectangle;
        private var coinsCR:Rectangle;
        private var tfGold:TextField;
        private var tfCoins:TextField;
        private var btnPlus:Sprite;
        private var tfSlots:TextField;
        private var fmtTabName:TextFormat;
        private var fmtTabNameSel:TextFormat;
        private var fmtTabCountSel:TextFormat;
        private var fmtWhiteB12:TextFormat;
        private var fmtGoldB12:TextFormat;
        private var fmtSlotNum:TextFormat;
        private var fmtSlotRed:TextFormat;
        private var fmtSlotLabel:TextFormat;
        private var wheelStage:Stage;

        public function LPFFrameInvAQ():void
        {
        }

        private static function getGoldIconClass():Class
        {
            if (!goldIconClassChecked)
            {
                goldIconClassChecked = true;
                try
                {
                    goldIconClass = (getDefinitionByName("LPFIconGold") as Class);
                }
                catch(e:Error)
                {
                    goldIconClass = null;
                };
            };
            return (goldIconClass);
        }

        private static function getCoinsIconClass():Class
        {
            if (!coinsIconClassChecked)
            {
                coinsIconClassChecked = true;
                try
                {
                    coinsIconClass = (getDefinitionByName("LPFIconCoins") as Class);
                }
                catch(e:Error)
                {
                    coinsIconClass = null;
                };
            };
            return (coinsIconClass);
        }

        private static function rrect(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:uint, _arg_8:uint):void
        {
            _arg_1.lineStyle(1, _arg_8, 1, true);
            _arg_1.beginFill(_arg_7);
            _arg_1.drawRoundRect(_arg_2, _arg_3, _arg_4, _arg_5, (_arg_6 * 2), (_arg_6 * 2));
            _arg_1.endFill();
        }

        private static function rrectRow(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:uint):void
        {
            ROW_FILL_MTX.createGradientBox(_arg_4, _arg_5, (Math.PI / 2), _arg_2, _arg_3);
            _arg_1.lineStyle(1, _arg_7, 1, true);
            _arg_1.beginGradientFill(GradientType.LINEAR, [0x1B1B1B, 986895], [1, 1], [0, 0xFF], ROW_FILL_MTX);
            _arg_1.drawRoundRect(_arg_2, _arg_3, _arg_4, _arg_5, (_arg_6 * 2), (_arg_6 * 2));
            _arg_1.endFill();
        }

        private static function itemMatchesFilter(_arg_1:Object, _arg_2:String):Boolean
        {
            var _local_5:String;
            var _local_3:Array = (INV_FILTER_MAP[_arg_2] as Array);
            var _local_4:Boolean = (((!(_local_3 == null)) && (_local_3.indexOf(_arg_1.sType) > -1)) || ((_arg_1.sType == "Enhancement") && (String(_arg_1.sES).indexOf(_arg_2) > -1)));
            if (!_local_4)
            {
                return (false);
            };
            if ((((_arg_2 == "it") && (_arg_1.sType == "Item")) && (InvCat.isBag(_arg_1))))
            {
                return (false);
            };
            if (_arg_2 == "pots")
            {
                _local_5 = ((_arg_1.sLink != null) ? String(_arg_1.sLink).toLowerCase() : "");
                return ((((_local_5 == "potion") || (_local_5 == "elixir")) || (_local_5 == "tonic")) || (_local_5 == "scroll"));
            };
            return (true);
        }

        private static function subFilterMatches(_arg_1:Object, _arg_2:Object, _arg_3:Boolean):Boolean
        {
            if (((_arg_1 == null) || (_arg_1.k == "*")))
            {
                return (true);
            };
            if (_arg_1.k == "eq")
            {
                return ((_arg_2.bEquip == 1) || (_arg_2.bWear == 1));
            };
            if (_arg_1.k == "fav")
            {
                return (FavStore.has(_arg_2.ItemID));
            };
            if (_arg_3)
            {
                return (_arg_2.sType == _arg_1.k);
            };
            return (itemMatchesFilter(_arg_2, String(_arg_1.k)));
        }

        private static function compareItems(_arg_1:Object, _arg_2:Object):int
        {
            var _local_7:String;
            var _local_8:String;
            var _local_3:* = sortRank[_arg_1.sType];
            var _local_4:* = sortRank[_arg_2.sType];
            var _local_5:int = ((_local_3 == null) ? UNKNOWN_RANK : int(_local_3));
            var _local_6:int = ((_local_4 == null) ? UNKNOWN_RANK : int(_local_4));
            if (_local_5 != _local_6)
            {
                return ((_local_5 < _local_6) ? -1 : 1);
            };
            if (_local_5 == UNKNOWN_RANK)
            {
                _local_7 = String(_arg_1.sType);
                _local_8 = String(_arg_2.sType);
                if (_local_7 != _local_8)
                {
                    return ((_local_7 < _local_8) ? -1 : 1);
                };
            };
            _local_7 = String(_arg_1.sName);
            _local_8 = String(_arg_2.sName);
            if (_local_7 != _local_8)
            {
                return ((_local_7 < _local_8) ? -1 : 1);
            };
            var _local_9:int = int(_arg_1.iLvl);
            var _local_10:int = int(_arg_2.iLvl);
            if (_local_9 != _local_10)
            {
                return ((_local_9 > _local_10) ? -1 : 1);
            };
            var _local_11:int = int(_arg_1.ItemID);
            var _local_12:int = int(_arg_2.ItemID);
            if (_local_11 != _local_12)
            {
                return ((_local_11 < _local_12) ? -1 : 1);
            };
            return (0);
        }


        override public function fOpen(_arg_1:Object):void
        {
            eventTypes = ["refreshItems", "refreshInv", "listItemASel", "refreshCoins", "refreshSlots"];
            super.fOpen(_arg_1);
            if (((!(stage == null)) && (stage.numChildren > 0)))
            {
                this.rootClass = MovieClip(stage.getChildAt(0));
            };
            if (this.rootClass == null)
            {
                this.rootClass = (getLayout().rootClass as MovieClip);
            };
            if (this.rootClass == null)
            {
                return;
            };
            this.buildFormats();
            this.buildTabDefs();
            this.tabIdx = ((lastTab < this.tabDefs.length) ? lastTab : 0);
            this.buildSearch();
            this.buildTabs();
            this.subStrip = new Sprite();
            this.subStrip.x = 14;
            this.subStrip.y = LIST_Y;
            addChild(this.subStrip);
            this.buildList();
            this.buildFooter();
            this.showSubStrip();
            this.layoutList();
            this.drawPills();
            FavStore.addListener(this.onFavChanged);
            this.rebuild();
        }

        private function onFavChanged():void
        {
            if (((!(this.closed)) && (!(this.rootClass == null))))
            {
                this.rebuild();
            };
        }

        override public function fClose():void
        {
            var _local_1:String;
            if (this.closed)
            {
                return;
            };
            this.closed = true;
            FavStore.removeListener(this.onFavChanged);
            if (this.searchTimer != null)
            {
                this.searchTimer.stop();
                this.searchTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer);
                this.searchTimer = null;
            };
            this.removeDragListeners();
            if (this.touchScroll != null)
            {
                this.touchScroll.detach();
                this.touchScroll = null;
            };
            if (this.tabTouch != null)
            {
                this.tabTouch.detach();
                this.tabTouch = null;
            };
            this.unhookStageInput();
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
            if ((((!(stage == null)) && (!(this.tfSearch == null))) && (stage.focus == this.tfSearch)))
            {
                stage.focus = null;
            };
            for (_local_1 in this.activeRows)
            {
                this.destroyRow(this.activeRows[_local_1]);
            };
            this.activeRows = {};
            while (this.rowPool.length > 0)
            {
                this.destroyRow(this.rowPool.pop());
            };
            if ((((!(this.rootClass == null)) && (!(this.rootClass.ui == null))) && (!(this.rootClass.ui.ToolTip == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
            this.rootClass = null;
            super.fClose();
        }

        override public function notify(_arg_1:Object):void
        {
            var _local_2:Object;
            if (((this.closed) || (this.rootClass == null)))
            {
                return;
            };
            switch (String(_arg_1.eventType))
            {
                case "refreshItems":
                    if ((((!(_arg_1.fData == null)) && (_arg_1.fData.iSel == null)) && (_arg_1.fData.eSel == null)))
                    {
                        this.selItem = null;
                    };
                    this.rebuild();
                    return;
                case "refreshInv":
                    this.rebuild();
                    return;
                case "listItemASel":
                    _local_2 = ((_arg_1.fData != null) ? (((_arg_1.fData.oSel) || (_arg_1.fData.iSel)) || (_arg_1.fData.eSel)) : null);
                    if (_local_2 != null)
                    {
                        this.selItem = _local_2;
                    };
                    this.refreshActiveRows();
                    return;
                case "refreshCoins":
                    this.drawPills();
                    return;
                case "refreshSlots":
                    this.drawSlots();
                    return;
            };
        }

        private function buildFormats():void
        {
            this.fmtTabName = MailArt.fmt(11, 0xBBBBBB, false);
            this.fmtTabNameSel = MailArt.fmt(11, 0xFFFFFF, true);
            this.fmtTabCountSel = MailArt.fmt(11, 0xE0B300, true);
            this.fmtWhiteB12 = MailArt.fmt(12, 0xFFFFFF, true, false);
            this.fmtGoldB12 = MailArt.fmt(12, 0xE0B300, true, false);
            this.fmtSlotNum = MailArt.fmt(12, 0xFFFFFF, true);
            this.fmtSlotRed = MailArt.fmt(12, 16729156, true);
            this.fmtSlotLabel = MailArt.fmt(12, 0x999999, false);
        }

        private function buildTabDefs():void
        {
            this.tabDefs = [{
                "label":"All",
                "filters":INV_SUBFILTERS
            }, {
                "label":"Items",
                "filters":INV_SUBFILTERS
            }, {
                "label":"Class",
                "filters":INV_SUBFILTERS
            }, {
                "label":"Misc",
                "filters":INV_SUBFILTERS
            }, {
                "label":"House",
                "filters":HOUSE_SUBFILTERS
            }];
        }

        private function buildSearch():void
        {
            var _local_1:int = (w - 28);
            this.searchBox = new Sprite();
            this.searchBox.x = 14;
            this.searchBox.y = 40;
            var _local_2:Graphics = this.searchBox.graphics;
            rrect(_local_2, 0, 0, _local_1, 24, 6, 855309, 0x3A3A3A);
            var _local_3:Number = (_local_1 - 14);
            var _local_4:Number = 11;
            _local_2.lineStyle(2, 0x999999, 1, true);
            _local_2.drawCircle(_local_3, _local_4, 5);
            _local_2.moveTo((_local_3 + 3.5), (_local_4 + 3.5));
            _local_2.lineTo((_local_3 + 6.5), (_local_4 + 6.5));
            this.tfSearch = new TextField();
            this.tfSearch.embedFonts = MailArt.embedded();
            if (this.tfSearch.embedFonts)
            {
                this.tfSearch.antiAliasType = AntiAliasType.ADVANCED;
            };
            this.tfSearch.type = TextFieldType.INPUT;
            this.tfSearch.selectable = true;
            this.tfSearch.mouseEnabled = true;
            this.tfSearch.multiline = false;
            this.tfSearch.wordWrap = false;
            this.tfSearch.maxChars = 40;
            this.tfSearch.restrict = null;
            this.tfSearch.defaultTextFormat = MailArt.fmt(12, 0xFFFFFF);
            this.tfSearch.text = "Wg";
            var _local_5:Number = (this.tfSearch.textHeight + 4);
            this.tfSearch.text = "";
            this.tfSearch.width = ((_local_1 - 8) - 26);
            this.tfSearch.height = _local_5;
            this.tfSearch.x = 8;
            this.tfSearch.y = Math.round(((24 - _local_5) / 2));
            this.tfPlaceholder = LPFElementInvAQRow.makeTF(12, 0x777777);
            this.tfPlaceholder.text = "Item Name";
            this.tfPlaceholder.x = 8;
            this.tfPlaceholder.y = this.tfSearch.y;
            this.searchBox.addChild(this.tfSearch);
            this.searchBox.addChild(this.tfPlaceholder);
            addChild(this.searchBox);
            this.tfSearch.addEventListener(Event.CHANGE, this.onSearchChange, false, 0, true);
            this.tfSearch.addEventListener(KeyboardEvent.KEY_DOWN, this.onSearchKey, false, 0, true);
            this.tfSearch.addEventListener(KeyboardEvent.KEY_UP, this.onSearchKey, false, 0, true);
            this.tfSearch.addEventListener(FocusEvent.FOCUS_IN, this.onSearchFocusIn, false, 0, true);
            this.tfSearch.addEventListener(FocusEvent.FOCUS_OUT, this.onSearchFocusOut, false, 0, true);
            SearchAssist.attach(this.rootClass, this.searchBox, this.tfSearch, this.tfPlaceholder, _local_1, 24, 855309);
            this.searchTimer = new Timer(150, 1);
            this.searchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer);
        }

        private function makeKeyBtn(_arg_1:String):Sprite
        {
            var _local_2:Sprite = new Sprite();
            rrect(_local_2.graphics, 0, 0, 20, 22, 4, 0x2A2A2A, 0x555555);
            var _local_3:TextField = LPFElementInvAQRow.makeTF(11, 0xFFFFFF, true);
            _local_3.text = _arg_1;
            _local_3.x = Math.round(((20 - _local_3.width) / 2));
            _local_3.y = Math.round(((22 - _local_3.height) / 2));
            _local_2.addChild(_local_3);
            _local_2.buttonMode = true;
            _local_2.mouseChildren = false;
            return (_local_2);
        }

        private function buildTabs():void
        {
            var _local_1:int;
            var _local_2:Sprite;
            var _local_3:TextField;
            this.btnQ = this.makeKeyBtn("Q");
            this.btnQ.x = 14;
            this.btnQ.y = (TAB_Y + 1);
            this.btnE = this.makeKeyBtn("E");
            this.btnE.x = (w - 34);
            this.btnE.y = (TAB_Y + 1);
            this.stripW = ((w - 38) - 38);
            this.tabClip = new Sprite();
            this.tabClip.x = 38;
            this.tabClip.y = TAB_Y;
            _local_1 = 0;
            while (_local_1 < this.tabDefs.length)
            {
                _local_2 = new Sprite();
                _local_2.name = String(_local_1);
                _local_2.buttonMode = true;
                _local_2.mouseChildren = false;
                _local_3 = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
                _local_2.addChild(_local_3);
                this.tabClip.addChild(_local_2);
                this.tabSprites.push(_local_2);
                this.tabLabels.push(_local_3);
                this.tabW.push(0);
                _local_2.addEventListener(MouseEvent.CLICK, this.onTabClick, false, 0, true);
                _local_1++;
            };
            this.tabClip.scrollRect = this.tabRect();
            addChild(this.tabClip);
            this.tabTouch = TouchScroll.attach(this.tabClip, this.tabTouchGetPos, this.tabTouchSetPos, this.tabTouchGetMax, true);
            addChild(this.btnQ);
            addChild(this.btnE);
            this.btnQ.addEventListener(MouseEvent.CLICK, this.onQClick, false, 0, true);
            this.btnE.addEventListener(MouseEvent.CLICK, this.onEClick, false, 0, true);
        }

        private function buildList():void
        {
            this.listArea = new Sprite();
            this.listArea.y = LIST_Y;
            this.listBg = new Shape();
            this.listBorder = new Shape();
            this.listHolder = new Sprite();
            this.sbTrack = new Sprite();
            this.sbThumb = new Sprite();
            this.sbTrack.addChild(this.sbThumb);
            this.tfEmpty = LPFElementInvAQRow.makeTF(12, 0x777777);
            this.tfEmpty.visible = false;
            this.listArea.addChild(this.listBg);
            this.listArea.addChild(this.listHolder);
            this.listArea.addChild(this.listBorder);
            this.listArea.addChild(this.sbTrack);
            this.listArea.addChild(this.tfEmpty);
            addChild(this.listArea);
            if (stage != null)
            {
                this.hookStageInput();
            }
            else
            {
                addEventListener(Event.ADDED_TO_STAGE, this.onAddedHook, false, 0, true);
            };
            this.touchScroll = TouchScroll.attach(this.listHolder, this.touchGetPos, this.touchSetPos, this.touchGetMax);
            this.sbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
        }

        private function buildFooter():void
        {
            var g:Graphics;
            var tf:TextField;
            this.goldPill = new Sprite();
            this.goldPill.x = 14;
            this.goldPill.y = 440;
            rrectRow(this.goldPill.graphics, 0, 0, this.halfPillW, 26, 13, 0x3A3A3A);
            var goldIconCls:Class = getGoldIconClass();
            if (goldIconCls != null)
            {
                try
                {
                    this.goldIcon = (new (goldIconCls)() as DisplayObject);
                }
                catch(e:Error)
                {
                    goldIcon = null;
                };
                if (this.goldIcon != null)
                {
                    this.goldCR = this.fitByContent(this.goldIcon, 20);
                    this.goldPill.addChild(this.goldIcon);
                };
            };
            this.tfGold = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.goldPill.addChild(this.tfGold);
            addChild(this.goldPill);
            this.acPill = new Sprite();
            this.acPill.x = (20 + this.halfPillW);
            this.acPill.y = 440;
            rrectRow(this.acPill.graphics, 0, 0, this.halfPillW, 26, 13, 0x3A3A3A);
            var coinsIconCls:Class = getCoinsIconClass();
            if (coinsIconCls != null)
            {
                try
                {
                    this.coinsIcon = (new (coinsIconCls)() as DisplayObject);
                }
                catch(e:Error)
                {
                    coinsIcon = null;
                };
                if (this.coinsIcon != null)
                {
                    this.coinsCR = this.fitByContent(this.coinsIcon, 16);
                    this.acPill.addChild(this.coinsIcon);
                };
            };
            this.tfCoins = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.acPill.addChild(this.tfCoins);
            addChild(this.acPill);
            this.btnPlus = new Sprite();
            g = this.btnPlus.graphics;
            g.lineStyle(1, 0xBBBBBB, 1, true);
            g.beginFill(0x2A2A2A);
            g.drawCircle(10, 10, 10);
            g.endFill();
            tf = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            tf.text = "+";
            tf.x = Math.round(((20 - tf.width) / 2));
            tf.y = Math.round(((20 - tf.height) / 2));
            this.btnPlus.addChild(tf);
            this.btnPlus.buttonMode = true;
            this.btnPlus.mouseChildren = false;
            this.btnPlus.addEventListener(MouseEvent.CLICK, this.onPlusClick, false, 0, true);
            addChild(this.btnPlus);
            this.tfSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfSlots);
        }

        private function getObjData():Object
        {
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return (null);
            };
            return (this.rootClass.world.myAvatar.objData);
        }

        private function drawPills():void
        {
            var _local_1:Object = this.getObjData();
            if (_local_1 == null)
            {
                return;
            };
            LPFElementInvAQRow.setRuns(this.tfGold, this.rootClass.strNumWithCommas(int(_local_1.intGold)), this.fmtWhiteB12, "g", this.fmtGoldB12);
            this.positionPillContent(this.goldIcon, this.goldCR, this.tfGold, this.halfPillW);
            this.tfCoins.text = this.rootClass.strNumWithCommas(int(_local_1.intCoins));
            this.positionPillContent(this.coinsIcon, this.coinsCR, this.tfCoins, this.halfPillW);
        }

        private function fitByContent(_arg_1:DisplayObject, _arg_2:Number):Rectangle
        {
            var _local_6:BitmapData;
            var _local_7:Rectangle;
            var _local_3:Rectangle = _arg_1.getBounds(_arg_1);
            var _local_4:Rectangle = _local_3.clone();
            if (((((_local_3.width >= 1) && (_local_3.height >= 1)) && (_local_3.width < 2000)) && (_local_3.height < 2000)))
            {
                _local_6 = new BitmapData((Math.ceil(_local_3.width) + 2), (Math.ceil(_local_3.height) + 2), true, 0);
                try
                {
                    _local_6.draw(_arg_1, new Matrix(1, 0, 0, 1, (1 - _local_3.x), (1 - _local_3.y)));
                    _local_6.threshold(_local_6, _local_6.rect, new Point(0, 0), "<", 0x80000000, 0, 0xFF000000, true);
                    _local_7 = _local_6.getColorBoundsRect(0xFF000000, 0, false);
                    if (((_local_7.width > 0) && (_local_7.height > 0)))
                    {
                        _local_4 = new Rectangle(((_local_7.x + _local_3.x) - 1), ((_local_7.y + _local_3.y) - 1), _local_7.width, _local_7.height);
                    };
                }
                catch(e:Error)
                {
                };
                _local_6.dispose();
            };
            var _local_5:Number = ((_local_4.height > 0) ? (_arg_2 / _local_4.height) : 1);
            if ((_local_4.width * _local_5) > (_arg_2 * 1.6))
            {
                _local_5 = ((_arg_2 * 1.6) / _local_4.width);
            };
            _arg_1.scaleX = (_arg_1.scaleY = _local_5);
            return (_local_4);
        }

        private function get halfPillW():int
        {
            return (int(((w - 34) / 2)));
        }

        private function positionPillContent(_arg_1:DisplayObject, _arg_2:Rectangle, _arg_3:TextField, _arg_4:int):void
        {
            var _local_5:Number = 6;
            var _local_6:Number = (((!(_arg_1 == null)) && (!(_arg_2 == null))) ? (_arg_2.width * _arg_1.scaleX) : 0);
            _arg_3.scaleX = (_arg_3.scaleY = 1);
            var _local_7:Number = (((_arg_4 - 16) - _local_6) - ((_arg_1 != null) ? _local_5 : 0));
            if (((_arg_3.width > _local_7) && (_arg_3.width > 0)))
            {
                _arg_3.scaleX = (_arg_3.scaleY = Math.max(0.7, (_local_7 / _arg_3.width)));
            };
            var _local_8:Number = ((_local_6 + ((_arg_1 != null) ? _local_5 : 0)) + _arg_3.width);
            var _local_9:Number = Math.round(((_arg_4 - _local_8) / 2));
            if (_arg_1 != null)
            {
                _arg_1.x = Math.round((_local_9 - (_arg_2.x * _arg_1.scaleX)));
                _arg_1.y = Math.round((13 - ((_arg_2.y + (_arg_2.height / 2)) * _arg_1.scaleY)));
                _arg_3.x = Math.round(((_local_9 + _local_6) + _local_5));
            }
            else
            {
                _arg_3.x = _local_9;
            };
            _arg_3.y = Math.round(((26 - _arg_3.height) / 2));
        }

        private function drawSlots():void
        {
            var _local_2:int;
            var _local_5:String;
            var _local_12:Number;
            var _local_13:Number;
            var _local_1:Object = this.getObjData();
            var _local_3:int;
            var _local_4:Boolean = true;
            switch (this.tabIdx)
            {
                case TAB_ALL:
                case TAB_ITEMS:
                    _local_2 = this.tabCounts[TAB_ITEMS];
                    _local_3 = ((_local_1 != null) ? int(_local_1.iBagSlots) : 0);
                    _local_5 = " Item spaces";
                    break;
                case TAB_MISC:
                    _local_2 = this.tabCounts[TAB_MISC];
                    _local_3 = ((_local_1 != null) ? int(_local_1.iBagSlots) : 0);
                    _local_5 = " Misc spaces";
                    break;
                case TAB_CLASS:
                    _local_2 = this.tabCounts[TAB_CLASS];
                    _local_4 = false;
                    _local_5 = " Classes";
                    break;
                default:
                    _local_2 = this.tabCounts[TAB_HOUSE];
                    _local_3 = ((_local_1 != null) ? int(_local_1.iHouseSlots) : 0);
                    _local_5 = " House spaces";
            };
            var _local_6:String = ((_local_4) ? ((_local_2 + " / ") + _local_3) : String(_local_2));
            LPFElementInvAQRow.setRuns(this.tfSlots, _local_6, (((_local_4) && (_local_2 >= _local_3)) ? this.fmtSlotRed : this.fmtSlotNum), _local_5, this.fmtSlotLabel);
            var _local_7:Boolean = ((this.tabIdx == TAB_ALL) || (this.tabIdx == TAB_ITEMS));
            this.btnPlus.visible = _local_7;
            var _local_8:Number = (this.goldPill.y + 26);
            var _local_9:Number = (h - 6);
            var _local_10:Number = Math.round(((_local_8 + _local_9) / 2));
            var _local_11:Number = 8;
            if (_local_7)
            {
                _local_12 = ((20 + _local_11) + this.tfSlots.width);
                _local_13 = Math.round(((w - _local_12) / 2));
                this.btnPlus.x = _local_13;
                this.btnPlus.y = (_local_10 - 10);
                this.tfSlots.x = ((_local_13 + 20) + _local_11);
            }
            else
            {
                this.tfSlots.x = Math.round(((w - this.tfSlots.width) / 2));
            };
            this.tfSlots.y = Math.round((_local_10 - (this.tfSlots.height / 2)));
        }

        private function drawTabs():void
        {
            var _local_2:int;
            var _local_3:Sprite;
            var _local_4:TextField;
            var _local_5:Boolean;
            var _local_6:int;
            var _local_7:Graphics;
            var _local_1:int;
            _local_2 = 0;
            while (_local_2 < this.tabSprites.length)
            {
                _local_3 = this.tabSprites[_local_2];
                _local_4 = this.tabLabels[_local_2];
                _local_5 = (_local_2 == this.tabIdx);
                LPFElementInvAQRow.setRuns(_local_4, this.tabDefs[_local_2].label, ((_local_5) ? this.fmtTabNameSel : this.fmtTabName), ((" (" + this.tabCounts[_local_2]) + ")"), ((_local_5) ? this.fmtTabCountSel : this.fmtTabName));
                _local_6 = (int(_local_4.textWidth) + 16);
                _local_7 = _local_3.graphics;
                _local_7.clear();
                mtx.createGradientBox(_local_6, TAB_H, (Math.PI / 2), 0, 0);
                _local_7.beginGradientFill(GradientType.LINEAR, ((_local_5) ? [7030051, 3021836] : [0x1B1B1B, 986895]), [1, 1], [0, 0xFF], mtx);
                _local_7.moveTo(0, TAB_H);
                _local_7.lineTo(0, 5);
                _local_7.curveTo(0, 0, 5, 0);
                _local_7.lineTo((_local_6 - 5), 0);
                _local_7.curveTo(_local_6, 0, _local_6, 5);
                _local_7.lineTo(_local_6, TAB_H);
                _local_7.lineTo(0, TAB_H);
                _local_7.endFill();
                _local_7.lineStyle(1, ((_local_5) ? 13145646 : 0x444444), 1, true);
                _local_7.moveTo(0.5, TAB_H);
                _local_7.lineTo(0.5, 5);
                _local_7.curveTo(0.5, 0.5, 5, 0.5);
                _local_7.lineTo((_local_6 - 5), 0.5);
                _local_7.curveTo((_local_6 - 0.5), 0.5, (_local_6 - 0.5), 5);
                _local_7.lineTo((_local_6 - 0.5), TAB_H);
                _local_4.x = Math.round(((_local_6 - _local_4.width) / 2));
                _local_4.y = Math.round(((TAB_H - _local_4.height) / 2));
                _local_3.x = _local_1;
                if (Mobile.active)
                {
                    TouchTargets.pad(_local_3, (_local_6 + 2), Mobile.touchPx(9), new Rectangle((_local_1 - 1), -(TAB_PAD), (_local_6 + 2), (TAB_H + (TAB_PAD * 2))));
                }
                else
                {
                    TouchTargets.unpad(_local_3);
                };
                this.tabW[_local_2] = _local_6;
                _local_1 = (_local_1 + (_local_6 + 3));
                _local_2++;
            };
            this.tabTotalW = (_local_1 - 3);
            this.ensureTabVisible();
        }

        private function ensureTabVisible():void
        {
            var _local_3:int;
            var _local_1:int = int(this.tabSprites[this.tabIdx].x);
            var _local_2:int = this.tabW[this.tabIdx];
            if (_local_1 < this.tabScroll)
            {
                this.tabScroll = _local_1;
            };
            if ((_local_1 + _local_2) > (this.tabScroll + this.stripW))
            {
                _local_3 = 0;
                while (_local_3 <= this.tabIdx)
                {
                    if (int(this.tabSprites[_local_3].x) >= ((_local_1 + _local_2) - this.stripW))
                    {
                        this.tabScroll = int(this.tabSprites[_local_3].x);
                        break;
                    };
                    _local_3++;
                };
            };
            if (((this.tabTotalW <= this.stripW) || (this.tabScroll < 0)))
            {
                this.tabScroll = 0;
            };
            this.tabClip.scrollRect = this.tabRect();
        }

        private function tabRect():Rectangle
        {
            var _local_1:int = ((Mobile.active) ? TAB_PAD : 0);
            return (new Rectangle(this.tabScroll, -(_local_1), this.stripW, (TAB_H + (_local_1 * 2))));
        }

        private function tabTouchGetPos():Number
        {
            return (this.tabScroll);
        }

        private function tabTouchSetPos(_arg_1:Number):void
        {
            this.tabScroll = int(_arg_1);
            this.tabClip.scrollRect = this.tabRect();
        }

        private function tabTouchGetMax():Number
        {
            return (Math.max(0, (this.tabTotalW - this.stripW)));
        }

        private function selectTab(_arg_1:int):void
        {
            this.tabIdx = (lastTab = _arg_1);
            this.subIdx = 0;
            this.scrollY = 0;
            this.showSubStrip();
            this.layoutList();
            this.rebuild();
        }

        private function onTabClick(_arg_1:MouseEvent):void
        {
            this.selectTab(int(DisplayObject(_arg_1.currentTarget).name));
        }

        private function hookStageInput():void
        {
            if (((!(this.wheelStage == null)) || (stage == null)))
            {
                return;
            };
            this.wheelStage = stage;
            this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
            this.wheelStage.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true, 100, true);
            this.wheelStage.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false, 100, true);
            this.wheelStage.addEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, true, 100, true);
            this.wheelStage.addEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, false, 100, true);
        }

        private function unhookStageInput():void
        {
            if (this.wheelStage == null)
            {
                return;
            };
            this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
            this.wheelStage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true);
            this.wheelStage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false);
            this.wheelStage.removeEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, true);
            this.wheelStage.removeEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, false);
            this.wheelStage = null;
        }

        private function onStageWheel(_arg_1:MouseEvent):void
        {
            if (((((this.closed) || (this.wheelStage == null)) || (this.listArea == null)) || (!(visible))))
            {
                return;
            };
            if (this.listArea.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                this.onWheel(_arg_1);
            };
        }

        private function onAddedHook(_arg_1:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
            this.hookStageInput();
        }

        private function isTypingFocus():Boolean
        {
            var _local_1:Object = ((this.wheelStage != null) ? this.wheelStage.focus : null);
            return ((_local_1 is TextField) && (TextField(_local_1).type == TextFieldType.INPUT));
        }

        private function onStageKey(_arg_1:KeyboardEvent):void
        {
            if ((((this.closed) || (!(visible))) || (this.isTypingFocus())))
            {
                return;
            };
            if (_arg_1.keyCode == 81)
            {
                _arg_1.stopImmediatePropagation();
                this.selectTab((((this.tabIdx + this.tabDefs.length) - 1) % this.tabDefs.length));
            }
            else
            {
                if (_arg_1.keyCode == 69)
                {
                    _arg_1.stopImmediatePropagation();
                    this.selectTab(((this.tabIdx + 1) % this.tabDefs.length));
                };
            };
        }

        private function onStageKeyUp(_arg_1:KeyboardEvent):void
        {
            if ((((this.closed) || (!(visible))) || (this.isTypingFocus())))
            {
                return;
            };
            if (((_arg_1.keyCode == 81) || (_arg_1.keyCode == 69)))
            {
                _arg_1.stopImmediatePropagation();
            };
        }

        private function onQClick(_arg_1:MouseEvent):void
        {
            this.selectTab((((this.tabIdx + this.tabDefs.length) - 1) % this.tabDefs.length));
        }

        private function onEClick(_arg_1:MouseEvent):void
        {
            this.selectTab(((this.tabIdx + 1) % this.tabDefs.length));
        }

        private function showSubStrip():void
        {
            var _local_1:int;
            _local_1 = 0;
            while (_local_1 < this.subSets.length)
            {
                if (this.subSets[_local_1] != null)
                {
                    Sprite(this.subSets[_local_1]).visible = false;
                };
                _local_1++;
            };
            this.subStrip.visible = true;
            if (this.subSets[this.tabIdx] == null)
            {
                this.buildSubSet(this.tabIdx);
            };
            Sprite(this.subSets[this.tabIdx]).visible = true;
        }

        private function buildSubSet(_arg_1:int):void
        {
            var _local_6:int;
            var _local_7:Sprite;
            var _local_2:Sprite = new Sprite();
            var _local_3:Array = [];
            var _local_4:Array = this.tabDefs[_arg_1].filters;
            var _local_5:int = this.subPitch(_local_4);
            _local_6 = 0;
            while (_local_6 < _local_4.length)
            {
                _local_7 = new Sprite();
                _local_7.name = String(_local_6);
                _local_7.y = (_local_6 * _local_5);
                _local_7.buttonMode = true;
                _local_7.mouseChildren = false;
                this.addSubIcon(_local_7, _local_4[_local_6].icon, (this.subSize(_local_4) / 2));
                _local_7.addEventListener(MouseEvent.CLICK, this.onSubClick, false, 0, true);
                _local_7.addEventListener(MouseEvent.ROLL_OVER, this.onSubOver, false, 0, true);
                _local_7.addEventListener(MouseEvent.ROLL_OUT, this.onSubOut, false, 0, true);
                _local_2.addChild(_local_7);
                _local_3.push(_local_7);
                _local_6++;
            };
            this.subStrip.addChild(_local_2);
            this.subSets[_arg_1] = _local_2;
            this.subBtns[_arg_1] = _local_3;
        }

        private function subPitch(_arg_1:Array):int
        {
            return ((_arg_1.length > 10) ? 30 : 33);
        }

        private function subSize(_arg_1:Array):int
        {
            return ((_arg_1.length > 10) ? 28 : 30);
        }

        private function addSubIcon(b:Sprite, link:String, mid:Number):void
        {
            var star:Shape;
            var d:DisplayObject;
            var bw:Number;
            var bh:Number;
            var th:Number;
            var s:Number;
            if (link == "favstar")
            {
                star = FavStore.starShape(18);
                b.addChild(star);
                LPFElementInvAQRow.centerAt(star, mid, mid);
                return;
            };
            var c:Class = this.rootClass.world.getClass(link);
            if (c == null)
            {
                return;
            };
            try
            {
                d = (new (c)() as DisplayObject);
                if (d == null)
                {
                    return;
                };
                b.addChild(d);
                bw = d.width;
                bh = d.height;
                if (bh > 0)
                {
                    th = ((link == "iCheck") ? 16 : 20);
                    s = (th / bh);
                    if ((bw * s) > 26)
                    {
                        s = (26 / bw);
                    };
                    d.scaleX = (d.scaleY = s);
                };
                LPFElementInvAQRow.centerAt(d, mid, mid);
            }
            catch(e:Error)
            {
                while (b.numChildren > 0)
                {
                    b.removeChildAt(0);
                };
            };
        }

        private function drawSubStates():void
        {
            var _local_4:int;
            var _local_5:Graphics;
            var _local_6:Boolean;
            var _local_7:Boolean;
            var _local_8:Sprite;
            var _local_9:DisplayObject;
            var _local_1:Array = this.subBtns[this.tabIdx];
            if (_local_1 == null)
            {
                return;
            };
            var _local_2:int = this.subPitch(this.tabDefs[this.tabIdx].filters);
            var _local_3:int = this.subSize(this.tabDefs[this.tabIdx].filters);
            _local_4 = 0;
            while (_local_4 < _local_1.length)
            {
                _local_8 = _local_1[_local_4];
                _local_6 = (_local_4 == this.subIdx);
                _local_7 = ((_local_4 < this.subEnabled.length) ? this.subEnabled[_local_4] : true);
                _local_5 = _local_8.graphics;
                _local_5.clear();
                if (_local_6)
                {
                    rrect(_local_5, 0, 0, _local_3, _local_3, 5, 4862488, 13145646);
                }
                else
                {
                    rrectRow(_local_5, 0, 0, _local_3, _local_3, 5, 0x3A3A3A);
                };
                _local_8.buttonMode = _local_7;
                if (Mobile.active)
                {
                    TouchTargets.pad(_local_8, 40, _local_2, new Rectangle(-6, ((_local_4 * _local_2) - 1), 40, _local_2));
                }
                else
                {
                    TouchTargets.unpad(_local_8);
                };
                _local_9 = ((_local_8.numChildren > 0) ? DisplayObject(_local_8.getChildAt(0)) : null);
                if (_local_9 != null)
                {
                    _local_9.alpha = ((_local_7) ? 1 : 0.3);
                };
                _local_4++;
            };
        }

        private function onSubClick(_arg_1:MouseEvent):void
        {
            var _local_2:int = int(DisplayObject(_arg_1.currentTarget).name);
            if (_local_2 == this.subIdx)
            {
                return;
            };
            if (((_local_2 < this.subEnabled.length) && (!(this.subEnabled[_local_2]))))
            {
                return;
            };
            this.subIdx = _local_2;
            this.scrollY = 0;
            this.rebuild();
        }

        private function onSubOver(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.tabDefs[this.tabIdx].filters[int(DisplayObject(_arg_1.currentTarget).name)];
            if (((!(_local_2 == null)) && (!(this.rootClass == null))))
            {
                this.rootClass.ui.ToolTip.openWith({"str":_local_2.label});
            };
        }

        private function onSubOut(_arg_1:MouseEvent):void
        {
            if (this.rootClass != null)
            {
                this.rootClass.ui.ToolTip.close();
            };
        }

        private function layoutList():void
        {
            this.listX = 50;
            this.listW = ((w - 14) - this.listX);
            this.rowW = (this.listW - 10);
            this.listArea.x = this.listX;
            var _local_1:Graphics = this.listBg.graphics;
            _local_1.clear();
            _local_1.beginFill(657930);
            _local_1.drawRoundRect(0, 0, this.listW, LIST_H, 8, 8);
            _local_1.endFill();
            _local_1 = this.listBorder.graphics;
            _local_1.clear();
            _local_1.lineStyle(1, 0x2A2A2A, 1, true);
            _local_1.drawRoundRect(0, 0, this.listW, LIST_H, 8, 8);
            this.sbTrack.x = (this.listW - 10);
            this.sbTrack.y = 2;
            _local_1 = this.sbTrack.graphics;
            _local_1.clear();
            _local_1.beginFill(0x1A1A1A);
            _local_1.drawRoundRect(0, 0, 8, (LIST_H - 4), 8, 8);
            _local_1.endFill();
        }

        private function markSubEnabled(_arg_1:Array, _arg_2:Array, _arg_3:Object, _arg_4:Boolean):void
        {
            var _local_5:int;
            _local_5 = 1;
            while (_local_5 < _arg_1.length)
            {
                if (((!(_arg_2[_local_5])) && (subFilterMatches(_arg_1[_local_5], _arg_3, _arg_4))))
                {
                    _arg_2[_local_5] = true;
                };
                _local_5++;
            };
        }

        private function poolContains(_arg_1:int, _arg_2:Boolean, _arg_3:Boolean, _arg_4:Boolean, _arg_5:Object):Boolean
        {
            switch (_arg_1)
            {
                case TAB_ALL:
                    return (true);
                case TAB_ITEMS:
                    return (_arg_4);
                case TAB_MISC:
                    return (_arg_3);
                case TAB_CLASS:
                    return (_arg_2);
                default:
                    return (false);
            };
        }

        private function rebuild():void
        {
            var _local_7:int;
            var _local_8:Object;
            var _local_9:Boolean;
            var _local_10:Boolean;
            var _local_11:Boolean;
            var _local_12:Boolean;
            var _local_20:int;
            var _local_21:Array;
            var _local_22:int;
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return;
            };
            if (sortRank == null)
            {
                sortRank = {};
                _local_20 = 0;
                while (_local_20 < SORT_ORDER.length)
                {
                    sortRank[SORT_ORDER[_local_20]] = _local_20;
                    _local_20++;
                };
            };
            var _local_1:Object = this.rootClass.world.myAvatar;
            var _local_2:Array = ((_local_1.items != null) ? _local_1.items : EMPTY);
            var _local_3:Array = ((_local_1.houseitems != null) ? _local_1.houseitems : EMPTY);
            var _local_4:Array = this.tabDefs[this.tabIdx].filters;
            var _local_5:* = (this.tabIdx == TAB_HOUSE);
            var _local_6:int = _local_4.length;
            var _local_13:int;
            var _local_14:int;
            var _local_15:int;
            var _local_16:Boolean;
            this.subEnabled = [];
            _local_7 = 0;
            while (_local_7 < _local_6)
            {
                this.subEnabled.push((_local_7 == 0));
                _local_7++;
            };
            for each (_local_8 in _local_2)
            {
                if (_local_8 != null)
                {
                    if (_local_8 === this.selItem)
                    {
                        _local_16 = true;
                    };
                    _local_9 = InvCat.isClass(_local_8);
                    _local_10 = ((!(_local_9)) && (InvCat.isMisc(_local_8)));
                    _local_11 = (((!(_local_9)) && (!(_local_10))) && (!(InvCat.isHouse(_local_8))));
                    if (_local_9)
                    {
                        _local_15++;
                    }
                    else
                    {
                        if (_local_10)
                        {
                            _local_14++;
                        }
                        else
                        {
                            if (_local_11)
                            {
                                _local_13++;
                            };
                        };
                    };
                    if (this.poolContains(this.tabIdx, _local_9, _local_10, _local_11, _local_8))
                    {
                        this.markSubEnabled(_local_4, this.subEnabled, _local_8, false);
                    };
                };
            };
            for each (_local_8 in _local_3)
            {
                if (_local_8 != null)
                {
                    if (_local_8 === this.selItem)
                    {
                        _local_16 = true;
                    };
                    if (((this.tabIdx == TAB_ALL) || (this.tabIdx == TAB_HOUSE)))
                    {
                        this.markSubEnabled(_local_4, this.subEnabled, _local_8, _local_5);
                    };
                };
            };
            if (!_local_16)
            {
                this.selItem = null;
            };
            this.tabCounts[TAB_ALL] = (_local_2.length + _local_3.length);
            this.tabCounts[TAB_ITEMS] = _local_13;
            this.tabCounts[TAB_MISC] = _local_14;
            this.tabCounts[TAB_CLASS] = _local_15;
            this.tabCounts[TAB_HOUSE] = _local_3.length;
            if ((((_local_6 > 0) && (this.subIdx < _local_6)) && (!(this.subEnabled[this.subIdx]))))
            {
                this.subIdx = 0;
            };
            var _local_17:Object = ((_local_6 > 0) ? _local_4[this.subIdx] : null);
            var _local_18:String = this.searchQ.toLowerCase();
            var _local_19:* = (_local_18.length > 0);
            this.view = [];
            for each (_local_8 in _local_2)
            {
                if (_local_8 != null)
                {
                    _local_9 = InvCat.isClass(_local_8);
                    _local_10 = ((!(_local_9)) && (InvCat.isMisc(_local_8)));
                    _local_11 = (((!(_local_9)) && (!(_local_10))) && (!(InvCat.isHouse(_local_8))));
                    _local_12 = this.poolContains(this.tabIdx, _local_9, _local_10, _local_11, _local_8);
                    if ((((_local_12) && (subFilterMatches(_local_17, _local_8, false))) && ((!(_local_19)) || (String(_local_8.sName).toLowerCase().indexOf(_local_18) > -1))))
                    {
                        this.view.push(_local_8);
                    };
                };
            };
            for each (_local_8 in _local_3)
            {
                if (_local_8 != null)
                {
                    if (((((this.tabIdx == TAB_ALL) || (this.tabIdx == TAB_HOUSE)) && (subFilterMatches(_local_17, _local_8, _local_5))) && ((!(_local_19)) || (String(_local_8.sName).toLowerCase().indexOf(_local_18) > -1))))
                    {
                        this.view.push(_local_8);
                    };
                };
            };
            this.view.sort(compareItems);
            if (FavStore.count > 0)
            {
                _local_21 = [];
                _local_22 = 0;
                for each (_local_8 in this.view)
                {
                    if (FavStore.has(_local_8.ItemID))
                    {
                        var _local_25:* = _local_22++;
                        this.view[_local_25] = _local_8;
                    }
                    else
                    {
                        _local_21.push(_local_8);
                    };
                };
                for each (_local_8 in _local_21)
                {
                    _local_25 = _local_22++;
                    this.view[_local_25] = _local_8;
                };
            };
            this.drawTabs();
            this.drawSlots();
            this.drawSubStates();
            this.updateEmpty();
            this.layoutRows(true);
        }

        private function updateEmpty():void
        {
            if (this.view.length == 0)
            {
                this.tfEmpty.text = ((this.searchQ.length > 0) ? (('No results for "' + this.searchQ) + '"') : "No items");
                this.tfEmpty.x = Math.round(((this.listW - this.tfEmpty.width) / 2));
                this.tfEmpty.y = Math.round(((LIST_H - this.tfEmpty.height) / 2));
                this.tfEmpty.visible = true;
            }
            else
            {
                this.tfEmpty.visible = false;
            };
        }

        private function isEquipped(_arg_1:Object):Boolean
        {
            return ((!(_arg_1 == null)) && ((_arg_1.bEquip == 1) || (_arg_1.bWear == 1)));
        }

        private function acquireRow():LPFElementInvAQRow
        {
            if (this.rowPool.length > 0)
            {
                return (this.rowPool.pop());
            };
            var _local_1:LPFElementInvAQRow = new LPFElementInvAQRow();
            _local_1.addEventListener(MouseEvent.CLICK, this.onRowClick, false, 0, true);
            _local_1.addEventListener(MouseEvent.ROLL_OVER, this.onRowOver, false, 0, true);
            _local_1.addEventListener(MouseEvent.ROLL_OUT, this.onRowOut, false, 0, true);
            return (_local_1);
        }

        private function releaseRow(_arg_1:LPFElementInvAQRow):void
        {
            _arg_1.setHover(false);
            if (_arg_1.parent != null)
            {
                _arg_1.parent.removeChild(_arg_1);
            };
            if (this.rowPool.length < POOL_MAX)
            {
                this.rowPool.push(_arg_1);
            }
            else
            {
                this.destroyRow(_arg_1);
            };
        }

        private function destroyRow(_arg_1:LPFElementInvAQRow):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            _arg_1.removeEventListener(MouseEvent.CLICK, this.onRowClick);
            _arg_1.removeEventListener(MouseEvent.ROLL_OVER, this.onRowOver);
            _arg_1.removeEventListener(MouseEvent.ROLL_OUT, this.onRowOut);
            _arg_1.destroy();
        }

        private function layoutRows(_arg_1:Boolean=false):void
        {
            var _local_7:String;
            var _local_8:int;
            var _local_9:LPFElementInvAQRow;
            var _local_10:Object;
            var _local_2:int = this.view.length;
            var _local_3:int = (((_local_2 * ROW_H) > LIST_H) ? (this.listW - 12) : (this.listW - 2));
            if (_local_3 != this.rowW)
            {
                this.rowW = _local_3;
                _arg_1 = true;
            };
            var _local_4:int = ((_local_2 * ROW_H) - LIST_H);
            if (_local_4 < 0)
            {
                _local_4 = 0;
            };
            if (this.scrollY > _local_4)
            {
                this.scrollY = _local_4;
            };
            if (this.scrollY < 0)
            {
                this.scrollY = 0;
            };
            this.scrollRectR.x = 0;
            this.scrollRectR.y = this.scrollY;
            this.scrollRectR.width = this.rowW;
            this.scrollRectR.height = LIST_H;
            this.listHolder.scrollRect = this.scrollRectR;
            var _local_5:int = int(int((this.scrollY / ROW_H)));
            var _local_6:int = int(int((((this.scrollY + LIST_H) - 1) / ROW_H)));
            if (_local_6 > (_local_2 - 1))
            {
                _local_6 = (_local_2 - 1);
            };
            this.tmpKeys.length = 0;
            for (_local_7 in this.activeRows)
            {
                _local_8 = int(_local_7);
                if (((_local_8 < _local_5) || (_local_8 > _local_6)))
                {
                    this.tmpKeys.push(_local_8);
                };
            };
            for each (_local_8 in this.tmpKeys)
            {
                this.releaseRow(this.activeRows[_local_8]);
                delete this.activeRows[_local_8];
            };
            _local_8 = _local_5;
            while (_local_8 <= _local_6)
            {
                _local_10 = this.view[_local_8];
                _local_9 = this.activeRows[_local_8];
                if (_local_9 == null)
                {
                    _local_9 = this.acquireRow();
                    this.activeRows[_local_8] = _local_9;
                    _local_9.rowW = this.rowW;
                    _local_9.bind(_local_10, this.rootClass, (_local_10 === this.selItem), this.isEquipped(_local_10));
                    _local_9.y = (_local_8 * ROW_H);
                    this.listHolder.addChild(_local_9);
                }
                else
                {
                    if (_arg_1)
                    {
                        _local_9.rowW = this.rowW;
                        _local_9.bind(_local_10, this.rootClass, (_local_10 === this.selItem), this.isEquipped(_local_10));
                    };
                };
                _local_8++;
            };
            this.updateScrollbar();
        }

        private function refreshActiveRows():void
        {
            var _local_1:String;
            var _local_2:LPFElementInvAQRow;
            for (_local_1 in this.activeRows)
            {
                _local_2 = this.activeRows[_local_1];
                _local_2.bind(_local_2.item, this.rootClass, (_local_2.item === this.selItem), this.isEquipped(_local_2.item));
            };
        }

        private function updateScrollbar():void
        {
            var _local_4:Graphics;
            var _local_5:Matrix;
            var _local_1:int = (this.view.length * ROW_H);
            if (_local_1 <= LIST_H)
            {
                this.sbTrack.visible = false;
                return;
            };
            this.sbTrack.visible = true;
            var _local_2:int = (LIST_H - 4);
            var _local_3:int = int(int(((LIST_H * LIST_H) / _local_1)));
            if (_local_3 < 24)
            {
                _local_3 = 24;
            };
            if (_local_3 > _local_2)
            {
                _local_3 = _local_2;
            };
            if (_local_3 != this.thumbH)
            {
                this.thumbH = _local_3;
                _local_4 = this.sbThumb.graphics;
                _local_5 = new Matrix();
                _local_5.createGradientBox(8, this.thumbH, 0, 0, 0);
                _local_4.clear();
                _local_4.lineStyle(1, 13145646, 1, true);
                _local_4.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_5);
                _local_4.drawRoundRect(0, 0, 8, this.thumbH, 8, 8);
                _local_4.endFill();
            };
            this.sbThumb.y = int((((_local_2 - this.thumbH) * this.scrollY) / (_local_1 - LIST_H)));
        }

        private function touchGetPos():Number
        {
            return (this.scrollY);
        }

        private function touchSetPos(_arg_1:Number):void
        {
            this.scrollY = int(_arg_1);
            this.layoutRows();
        }

        private function touchGetMax():Number
        {
            return (Math.max(0, ((this.view.length * ROW_H) - LIST_H)));
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            if ((this.view.length * ROW_H) <= LIST_H)
            {
                return;
            };
            this.scrollY = (this.scrollY - (_arg_1.delta * (ROW_H / 3)));
            this.layoutRows();
        }

        private function onTrackDown(_arg_1:MouseEvent):void
        {
            if (_arg_1.target == this.sbThumb)
            {
                this.removeDragListeners();
                this.dragOff = (this.sbTrack.mouseY - this.sbThumb.y);
                this.dragStage = stage;
                if (this.dragStage != null)
                {
                    this.dragStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
                    this.dragStage.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
                };
            }
            else
            {
                this.scrollY = (this.scrollY + ((this.sbTrack.mouseY < this.sbThumb.y) ? -(LIST_H) : LIST_H));
                this.layoutRows();
            };
        }

        private function onDragMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = ((LIST_H - 4) - this.thumbH);
            var _local_3:int = ((this.view.length * ROW_H) - LIST_H);
            if (((_local_2 <= 0) || (_local_3 <= 0)))
            {
                return;
            };
            var _local_4:Number = (this.sbTrack.mouseY - this.dragOff);
            if (_local_4 < 0)
            {
                _local_4 = 0;
            }
            else
            {
                if (_local_4 > _local_2)
                {
                    _local_4 = _local_2;
                };
            };
            this.scrollY = int(((_local_4 / _local_2) * _local_3));
            this.layoutRows();
            _arg_1.updateAfterEvent();
        }

        private function onDragUp(_arg_1:MouseEvent):void
        {
            this.removeDragListeners();
        }

        private function removeDragListeners():void
        {
            if (this.dragStage != null)
            {
                this.dragStage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
                this.dragStage.removeEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
                this.dragStage = null;
            };
        }

        private function onRowClick(_arg_1:MouseEvent):void
        {
            var _local_2:LPFElementInvAQRow = (_arg_1.currentTarget as LPFElementInvAQRow);
            if ((((_local_2 == null) || (_local_2.item == null)) || (this.rootClass == null)))
            {
                return;
            };
            if (this.rootClass.isGreedyModalInStack())
            {
                return;
            };
            var _local_3:Object = _local_2.item;
            this.selItem = _local_3;
            update({
                "eventType":"listItemASel",
                "fData":_local_3
            });
        }

        private function onRowOver(_arg_1:MouseEvent):void
        {
            var _local_2:LPFElementInvAQRow = (_arg_1.currentTarget as LPFElementInvAQRow);
            if (_local_2 != null)
            {
                _local_2.setHover(true);
            };
        }

        private function onRowOut(_arg_1:MouseEvent):void
        {
            var _local_2:LPFElementInvAQRow = (_arg_1.currentTarget as LPFElementInvAQRow);
            if (_local_2 != null)
            {
                _local_2.setHover(false);
            };
        }

        private function updatePlaceholder():void
        {
            if (((this.searchFocused) && ((stage == null) || (!(stage.focus == this.tfSearch)))))
            {
                this.searchFocused = false;
            };
            this.tfPlaceholder.visible = ((this.tfSearch.length == 0) && (!(this.searchFocused)));
        }

        private function onSearchChange(_arg_1:Event):void
        {
            if (this.closed)
            {
                return;
            };
            MailArt.cover(this.tfSearch);
            this.updatePlaceholder();
            this.searchTimer.reset();
            this.searchTimer.start();
        }

        private function onSearchKey(_arg_1:KeyboardEvent):void
        {
            _arg_1.stopPropagation();
            if (this.closed)
            {
                return;
            };
            if (((_arg_1.type == KeyboardEvent.KEY_DOWN) && (_arg_1.keyCode == Keyboard.ENTER)))
            {
                this.searchTimer.reset();
                this.applySearch();
            };
        }

        private function onSearchFocusIn(_arg_1:FocusEvent):void
        {
            this.searchFocused = true;
            this.updatePlaceholder();
        }

        private function onSearchFocusOut(_arg_1:FocusEvent):void
        {
            this.searchFocused = false;
            this.updatePlaceholder();
        }

        private function onSearchTimer(_arg_1:TimerEvent):void
        {
            if (this.closed)
            {
                return;
            };
            this.applySearch();
        }

        private function applySearch():void
        {
            var _local_1:String = this.tfSearch.text;
            if (_local_1 == this.searchQ)
            {
                return;
            };
            this.searchQ = _local_1;
            this.scrollY = 0;
            this.rebuild();
        }

        private function onPlusClick(_arg_1:MouseEvent):void
        {
            update({"eventType":"buyBagSlots"});
        }


    }
}//package 

