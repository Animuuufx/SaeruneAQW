// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameShopAQ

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
    import flash.events.MouseEvent;
    import flash.display.BitmapData;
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

    public class LPFFrameShopAQ extends LPFFrame 
    {

        private static const POOL_MAX:int = 16;
        private static const LIST_Y:int = 100;
        private static const TAB_Y:int = 70;
        private static const TAB_H:int = 24;
        private static const UNKNOWN_RANK:int = 10000;
        private static const EMPTY:Array = [];
        private static const SORT_ORDER:Array = ["Note", "Resource", "Item", "Quest Item", "ServerUse", "Enhancement", "Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand", "Class", "Armor", "Helm", "Cape", "Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring", "Pet"];
        private static const FILTER_MAP:Object = {
            "Weapon":["Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand"],
            "cl":["Class"],
            "ar":["Armor"],
            "he":["Helm"],
            "ba":["Cape"],
            "pe":["Pet"],
            "am":["Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring"],
            "it":["Note", "Resource", "Item", "Quest Item", "ServerUse"],
            "enh":["Enhancement"],
            "houseitems":["House", "Wall Item", "Floor Item"],
            "pots":["Item"]
        };
        private static var sortRank:Object = null;
        private static var mtx:Matrix = new Matrix();
        private static var goldIconClass:Class = null;
        private static var goldIconClassChecked:Boolean = false;
        private static var coinsIconClass:Class = null;
        private static var coinsIconClassChecked:Boolean = false;
        private static const ROW_FILL_MTX:Matrix = new Matrix();

        private var listH:int = 324;
        private var pillY:int = 432;
        private var rootClass:MovieClip;
        private var closed:Boolean = false;
        private var mode:String = "shopBuy";
        private var filterDefs:Array;
        private var subIdx:int = 0;
        private var subEnabled:Array = [];
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var view:Array = [];
        private var selItem:Object;
        private var scrollY:int = 0;
        private var touchScroll:TouchScroll;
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
        private var tabBuy:Sprite;
        private var tabSell:Sprite;
        private var tfBuy:TextField;
        private var tfSell:TextField;
        private var subStrip:Sprite;
        private var subBtns:Array = [];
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
        private var tfItemSlots:TextField;
        private var tfMiscSlots:TextField;
        private var tfSlotSep:TextField;
        private var fmtTabName:TextFormat;
        private var fmtTabNameSel:TextFormat;
        private var fmtWhiteB12:TextFormat;
        private var fmtGoldB12:TextFormat;
        private var fmtSlotNum:TextFormat;
        private var fmtSlotRed:TextFormat;
        private var fmtSlotLabel:TextFormat;
        private var wheelStage:Stage;

        public function LPFFrameShopAQ():void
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
            if (_arg_2 == "*")
            {
                return (true);
            };
            var _local_3:Array = (FILTER_MAP[_arg_2] as Array);
            var _local_4:Boolean = ((((!(_local_3 == null)) && (_local_3.indexOf(_arg_1.sType) > -1)) || ((_arg_1.sType == "Enhancement") && (String(_arg_1.sES).indexOf(_arg_2) > -1))) || ((_local_3 == null) && (_arg_1.sType == _arg_2)));
            if (!_local_4)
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

        private static function compareItems(_arg_1:Object, _arg_2:Object):int
        {
            var _local_11:String;
            var _local_12:String;
            var _local_3:Number = Number(_arg_1.SortIndex);
            var _local_4:Number = Number(_arg_2.SortIndex);
            var _local_5:int = (((!(isNaN(_local_3))) && (_local_3 >= 0)) ? int(_local_3) : -1);
            var _local_6:int = (((!(isNaN(_local_4))) && (_local_4 >= 0)) ? int(_local_4) : -1);
            if (_local_5 != _local_6)
            {
                if (_local_5 < 0)
                {
                    return (1);
                };
                if (_local_6 < 0)
                {
                    return (-1);
                };
                return ((_local_5 < _local_6) ? -1 : 1);
            };
            var _local_7:* = sortRank[_arg_1.sType];
            var _local_8:* = sortRank[_arg_2.sType];
            var _local_9:int = ((_local_7 == null) ? UNKNOWN_RANK : int(_local_7));
            var _local_10:int = ((_local_8 == null) ? UNKNOWN_RANK : int(_local_8));
            if (_local_9 != _local_10)
            {
                return ((_local_9 < _local_10) ? -1 : 1);
            };
            if (_local_9 == UNKNOWN_RANK)
            {
                _local_11 = String(_arg_1.sType);
                _local_12 = String(_arg_2.sType);
                if (_local_11 != _local_12)
                {
                    return ((_local_11 < _local_12) ? -1 : 1);
                };
            };
            _local_11 = String(_arg_1.sName);
            _local_12 = String(_arg_2.sName);
            if (_local_11 != _local_12)
            {
                return ((_local_11 < _local_12) ? -1 : 1);
            };
            var _local_13:int = int(_arg_1.iLvl);
            var _local_14:int = int(_arg_2.iLvl);
            if (_local_13 != _local_14)
            {
                return ((_local_13 > _local_14) ? -1 : 1);
            };
            var _local_15:int = int(_arg_1.ItemID);
            var _local_16:int = int(_arg_2.ItemID);
            if (_local_15 != _local_16)
            {
                return ((_local_15 < _local_16) ? -1 : 1);
            };
            return (0);
        }


        override public function fOpen(_arg_1:Object):void
        {
            eventTypes = ["refreshItems", "refreshInv", "sModeSet", "listItemASel", "refreshCoins", "refreshSlots"];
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
            FavStore.addListener(this.onFavChanged);
            this.mode = String(getLayout().sMode);
            if (((!(this.mode == "shopBuy")) && (!(this.mode == "shopSell"))))
            {
                this.mode = "shopBuy";
            };
            this.buildFormats();
            this.filterDefs = MovieClip(getLayout()).getTabStates();
            this.buildSearch();
            this.setPlaceholderText();
            this.buildModeTabs();
            this.subStrip = new Sprite();
            this.subStrip.x = 14;
            this.subStrip.y = LIST_Y;
            addChild(this.subStrip);
            this.buildSubStrip();
            this.buildList();
            this.buildFooter();
            this.layoutList();
            this.drawPills();
            this.drawFooterSlots();
            this.rebuild();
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
                    return;
                case "sModeSet":
                    this.onModeChanged(_arg_1);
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
                    this.drawFooterSlots();
                    return;
            };
        }

        private function onModeChanged(_arg_1:Object):void
        {
            var _local_2:String = ((_arg_1.sModeBroadcast != null) ? String(_arg_1.sModeBroadcast) : String(getLayout().sMode));
            if (((!(_local_2 == "shopBuy")) && (!(_local_2 == "shopSell"))))
            {
                return;
            };
            this.mode = _local_2;
            this.subIdx = 0;
            this.scrollY = 0;
            this.searchQ = "";
            if (this.tfSearch != null)
            {
                this.tfSearch.text = "";
            };
            this.updatePlaceholder();
            this.setPlaceholderText();
            this.selItem = null;
            this.rebuild();
        }

        private function buildFormats():void
        {
            this.fmtTabName = MailArt.fmt(11, 0xBBBBBB, false);
            this.fmtTabNameSel = MailArt.fmt(11, 0xFFFFFF, true);
            this.fmtWhiteB12 = MailArt.fmt(12, 0xFFFFFF, true, false);
            this.fmtGoldB12 = MailArt.fmt(12, 0xE0B300, true, false);
            this.fmtSlotNum = MailArt.fmt(12, 0xFFFFFF, true);
            this.fmtSlotRed = MailArt.fmt(12, 16729156, true);
            this.fmtSlotLabel = MailArt.fmt(12, 0x999999, false);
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

        private function setPlaceholderText():void
        {
            this.tfPlaceholder.text = ((this.mode == "shopSell") ? "Search inventory" : "Search shop");
        }

        private function buildModeTabs():void
        {
            this.tabBuy = new Sprite();
            this.tabBuy.name = "shopBuy";
            this.tabBuy.buttonMode = true;
            this.tabBuy.mouseChildren = false;
            this.tfBuy = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
            this.tabBuy.addChild(this.tfBuy);
            this.tabBuy.addEventListener(MouseEvent.CLICK, this.onModeTabClick, false, 0, true);
            addChild(this.tabBuy);
            this.tabSell = new Sprite();
            this.tabSell.name = "shopSell";
            this.tabSell.buttonMode = true;
            this.tabSell.mouseChildren = false;
            this.tfSell = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
            this.tabSell.addChild(this.tfSell);
            this.tabSell.addEventListener(MouseEvent.CLICK, this.onModeTabClick, false, 0, true);
            addChild(this.tabSell);
        }

        private function drawModeTab(_arg_1:Sprite, _arg_2:TextField, _arg_3:Number, _arg_4:Boolean):void
        {
            var _local_5:Graphics = _arg_1.graphics;
            _local_5.clear();
            mtx.createGradientBox(_arg_3, TAB_H, (Math.PI / 2), 0, 0);
            _local_5.beginGradientFill(GradientType.LINEAR, ((_arg_4) ? [7030051, 3021836] : [0x1B1B1B, 986895]), [1, 1], [0, 0xFF], mtx);
            _local_5.moveTo(0, TAB_H);
            _local_5.lineTo(0, 5);
            _local_5.curveTo(0, 0, 5, 0);
            _local_5.lineTo((_arg_3 - 5), 0);
            _local_5.curveTo(_arg_3, 0, _arg_3, 5);
            _local_5.lineTo(_arg_3, TAB_H);
            _local_5.lineTo(0, TAB_H);
            _local_5.endFill();
            _local_5.lineStyle(1, ((_arg_4) ? 13145646 : 0x444444), 1, true);
            _local_5.moveTo(0.5, TAB_H);
            _local_5.lineTo(0.5, 5);
            _local_5.curveTo(0.5, 0.5, 5, 0.5);
            _local_5.lineTo((_arg_3 - 5), 0.5);
            _local_5.curveTo((_arg_3 - 0.5), 0.5, (_arg_3 - 0.5), 5);
            _local_5.lineTo((_arg_3 - 0.5), TAB_H);
            _arg_2.setTextFormat(((_arg_4) ? this.fmtTabNameSel : this.fmtTabName));
            _arg_2.x = Math.round(((_arg_3 - _arg_2.width) / 2));
            _arg_2.y = Math.round(((TAB_H - _arg_2.height) / 2));
        }

        private function drawModeTabs():void
        {
            var _local_1:Object = getLayout();
            var _local_2:Object = (((!(this.rootClass == null)) && (!(this.rootClass.world == null))) ? this.rootClass.world.myAvatar : null);
            var _local_3:int = ((_local_1.itemsShop != null) ? _local_1.itemsShop.length : 0);
            var _local_4:Array = ((_local_2 != null) ? ((this.isHouseShop()) ? _local_2.houseitems : _local_2.items) : null);
            var _local_5:int = ((_local_4 != null) ? _local_4.length : 0);
            this.tfBuy.text = (("Buy (" + _local_3) + ")");
            this.tfSell.text = (("Sell (" + _local_5) + ")");
            var _local_6:Number = (w - 28);
            var _local_7:Number = 4;
            var _local_8:Number = ((_local_6 - _local_7) / 2);
            this.drawModeTab(this.tabBuy, this.tfBuy, _local_8, (this.mode == "shopBuy"));
            this.drawModeTab(this.tabSell, this.tfSell, _local_8, (this.mode == "shopSell"));
            this.tabBuy.x = 14;
            this.tabBuy.y = TAB_Y;
            this.tabSell.x = ((14 + _local_8) + _local_7);
            this.tabSell.y = TAB_Y;
        }

        private function onModeTabClick(_arg_1:MouseEvent):void
        {
            var _local_2:String = Sprite(_arg_1.currentTarget).name;
            if (_local_2 == this.mode)
            {
                return;
            };
            update({
                "eventType":"sModeSet",
                "sModeBroadcast":_local_2
            });
        }

        private function buildSubStrip():void
        {
            var _local_1:int;
            var _local_2:Sprite;
            var _local_3:int = int(Math.min(33, int(((this.listH - 30) / Math.max(1, (this.filterDefs.length - 1))))));
            _local_1 = 0;
            while (_local_1 < this.filterDefs.length)
            {
                _local_2 = new Sprite();
                _local_2.name = String(_local_1);
                _local_2.y = (_local_1 * _local_3);
                _local_2.buttonMode = true;
                _local_2.mouseChildren = false;
                this.addSubIcon(_local_2, this.filterDefs[_local_1].icon);
                _local_2.addEventListener(MouseEvent.CLICK, this.onSubClick, false, 0, true);
                _local_2.addEventListener(MouseEvent.ROLL_OVER, this.onSubOver, false, 0, true);
                _local_2.addEventListener(MouseEvent.ROLL_OUT, this.onSubOut, false, 0, true);
                this.subStrip.addChild(_local_2);
                this.subBtns.push(_local_2);
                _local_1++;
            };
        }

        private function addSubIcon(b:Sprite, link:String):void
        {
            var d:DisplayObject;
            var bw:Number;
            var bh:Number;
            var s:Number;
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
                    s = (20 / bh);
                    if ((bw * s) > 26)
                    {
                        s = (26 / bw);
                    };
                    d.scaleX = (d.scaleY = s);
                };
                LPFElementInvAQRow.centerAt(d, 15, 15);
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
            var _local_1:int;
            var _local_2:Graphics;
            var _local_3:Boolean;
            var _local_4:Boolean;
            var _local_5:Sprite;
            var _local_6:DisplayObject;
            _local_1 = 0;
            while (_local_1 < this.subBtns.length)
            {
                _local_5 = this.subBtns[_local_1];
                _local_3 = (_local_1 == this.subIdx);
                _local_4 = ((_local_1 < this.subEnabled.length) ? this.subEnabled[_local_1] : true);
                _local_2 = _local_5.graphics;
                _local_2.clear();
                if (_local_3)
                {
                    rrect(_local_2, 0, 0, 30, 30, 5, 4862488, 13145646);
                }
                else
                {
                    rrectRow(_local_2, 0, 0, 30, 30, 5, 0x3A3A3A);
                };
                _local_5.buttonMode = _local_4;
                _local_6 = ((_local_5.numChildren > 0) ? DisplayObject(_local_5.getChildAt(0)) : null);
                if (_local_6 != null)
                {
                    _local_6.alpha = ((_local_4) ? 1 : 0.3);
                };
                _local_1++;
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
            var _local_2:Object = this.filterDefs[int(DisplayObject(_arg_1.currentTarget).name)];
            if (((!(_local_2 == null)) && (!(this.rootClass == null))))
            {
                this.rootClass.ui.ToolTip.openWith({"str":_local_2.sTag});
            };
        }

        private function onSubOut(_arg_1:MouseEvent):void
        {
            if (this.rootClass != null)
            {
                this.rootClass.ui.ToolTip.close();
            };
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

        private function layoutList():void
        {
            this.listX = 50;
            this.listW = ((w - 14) - this.listX);
            this.rowW = (this.listW - 10);
            this.listArea.x = this.listX;
            var _local_1:Graphics = this.listBg.graphics;
            _local_1.clear();
            _local_1.beginFill(657930);
            _local_1.drawRoundRect(0, 0, this.listW, this.listH, 8, 8);
            _local_1.endFill();
            _local_1 = this.listBorder.graphics;
            _local_1.clear();
            _local_1.lineStyle(1, 0x2A2A2A, 1, true);
            _local_1.drawRoundRect(0, 0, this.listW, this.listH, 8, 8);
            this.sbTrack.x = (this.listW - 10);
            this.sbTrack.y = 2;
            _local_1 = this.sbTrack.graphics;
            _local_1.clear();
            _local_1.beginFill(0x1A1A1A);
            _local_1.drawRoundRect(0, 0, 8, (this.listH - 4), 8, 8);
            _local_1.endFill();
        }

        private function buildFooter():void
        {
            var g:Graphics;
            this.goldPill = new Sprite();
            this.goldPill.x = 14;
            this.goldPill.y = this.pillY;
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
            this.acPill.y = this.pillY;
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
            var tfPlus:TextField = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            tfPlus.text = "+";
            tfPlus.x = Math.round(((20 - tfPlus.width) / 2));
            tfPlus.y = Math.round(((20 - tfPlus.height) / 2));
            this.btnPlus.addChild(tfPlus);
            this.btnPlus.buttonMode = true;
            this.btnPlus.mouseChildren = false;
            this.btnPlus.addEventListener(MouseEvent.CLICK, this.onPlusClick, false, 0, true);
            addChild(this.btnPlus);
            this.tfItemSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfItemSlots);
            this.tfMiscSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfMiscSlots);
            this.tfSlotSep = LPFListFooter.makeSeparator();
            addChild(this.tfSlotSep);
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

        private function drawFooterSlots():void
        {
            var _local_4:Array;
            var _local_5:int;
            var _local_6:int;
            var _local_7:Array;
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:int;
            var _local_1:Object = this.getObjData();
            var _local_2:Object = (((!(this.rootClass == null)) && (!(this.rootClass.world == null))) ? this.rootClass.world.myAvatar : null);
            if (((_local_1 == null) || (_local_2 == null)))
            {
                return;
            };
            var _local_3:Number = ((this.pillY + 26) + 8);
            if (this.isHouseShop())
            {
                _local_4 = ((_local_2.houseitems != null) ? _local_2.houseitems : EMPTY);
                _local_5 = _local_4.length;
                _local_6 = int(_local_1.iHouseSlots);
                LPFElementInvAQRow.setRuns(this.tfItemSlots, ((_local_5 + " / ") + _local_6), ((_local_5 >= _local_6) ? this.fmtSlotRed : this.fmtSlotNum), " House spaces", this.fmtSlotLabel);
                this.tfMiscSlots.visible = false;
            }
            else
            {
                _local_7 = ((_local_2.items != null) ? _local_2.items : EMPTY);
                _local_8 = InvCat.countBag(_local_7);
                _local_9 = int(_local_1.iBagSlots);
                _local_10 = InvCat.countMisc(_local_7);
                _local_11 = _local_9;
                LPFElementInvAQRow.setRuns(this.tfItemSlots, ((_local_8 + " / ") + _local_9), ((_local_8 >= _local_9) ? this.fmtSlotRed : this.fmtSlotNum), " Item spaces", this.fmtSlotLabel);
                LPFElementInvAQRow.setRuns(this.tfMiscSlots, ((_local_10 + " / ") + _local_11), ((_local_10 >= _local_11) ? this.fmtSlotRed : this.fmtSlotNum), " Misc spaces", this.fmtSlotLabel);
                this.tfMiscSlots.visible = true;
            };
            LPFListFooter.layoutSlotLine(this.btnPlus, true, this.tfItemSlots, this.tfSlotSep, this.tfMiscSlots, 0, w, _local_3);
        }

        private function onPlusClick(_arg_1:MouseEvent):void
        {
            update({"eventType":"buyBagSlots"});
        }

        private function isHouseShop():Boolean
        {
            var _local_1:Object = getLayout();
            return ((!(_local_1.shopinfo == null)) && (_local_1.shopinfo.bHouse == 1));
        }

        private function currentItems():Array
        {
            var _local_2:Object;
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return (EMPTY);
            };
            if (this.mode == "shopSell")
            {
                _local_2 = this.rootClass.world.myAvatar;
                if (this.isHouseShop())
                {
                    return ((_local_2.houseitems != null) ? _local_2.houseitems : EMPTY);
                };
                return ((_local_2.items != null) ? _local_2.items : EMPTY);
            };
            var _local_1:Object = getLayout();
            return ((_local_1.itemsShop != null) ? _local_1.itemsShop : EMPTY);
        }

        private function markFilterEnabled(_arg_1:Array, _arg_2:Object):void
        {
            var _local_3:int;
            _local_3 = 1;
            while (_local_3 < this.filterDefs.length)
            {
                if (((!(_arg_1[_local_3])) && (itemMatchesFilter(_arg_2, String(this.filterDefs[_local_3].filter)))))
                {
                    _arg_1[_local_3] = true;
                };
                _local_3++;
            };
        }

        private function isLocked(_arg_1:Object):Boolean
        {
            if (((!(this.mode == "shopBuy")) || (this.rootClass == null)))
            {
                return (false);
            };
            try
            {
                if (((int(_arg_1.bUpg) == 1) && (!(this.rootClass.world.myAvatar.isUpgraded()))))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                if (((int(_arg_1.FactionID) > 1) && (Number(this.rootClass.world.myAvatar.getRep(_arg_1.FactionID)) < Number(_arg_1.iReqRep))))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
            };
            if (InvCat.isQuestLocked(_arg_1, this.rootClass.world))
            {
                return (true);
            };
            try
            {
                if (!this.rootClass.validateArmor(_arg_1))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        private function isEquipped(_arg_1:Object):Boolean
        {
            return ((!(_arg_1 == null)) && ((_arg_1.bEquip == 1) || (_arg_1.bWear == 1)));
        }

        private function isHiddenLocked(_arg_1:Object):Boolean
        {
            if (this.mode == "shopSell")
            {
                return (FavStore.has(_arg_1.ItemID));
            };
            return (((this.mode == "shopBuy") && (int(_arg_1.bHide) == 1)) && (InvCat.isQuestLocked(_arg_1, this.rootClass.world)));
        }

        private function isSilhouetted(_arg_1:Object):Boolean
        {
            return (((this.mode == "shopBuy") && (int(_arg_1.bSilhouette) == 1)) && (InvCat.isQuestLocked(_arg_1, this.rootClass.world)));
        }

        private function rebuild():void
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_9:int;
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return;
            };
            if (sortRank == null)
            {
                sortRank = {};
                _local_9 = 0;
                while (_local_9 < SORT_ORDER.length)
                {
                    sortRank[SORT_ORDER[_local_9]] = _local_9;
                    _local_9++;
                };
            };
            var _local_1:Array = this.currentItems();
            var _local_2:int = this.filterDefs.length;
            var _local_5:Boolean;
            this.subEnabled = [];
            _local_3 = 0;
            while (_local_3 < _local_2)
            {
                this.subEnabled.push((_local_3 == 0));
                _local_3++;
            };
            for each (_local_4 in _local_1)
            {
                if (!((_local_4 == null) || (this.isHiddenLocked(_local_4))))
                {
                    this.markFilterEnabled(this.subEnabled, _local_4);
                };
            };
            if ((((_local_2 > 0) && (this.subIdx < _local_2)) && (!(this.subEnabled[this.subIdx]))))
            {
                this.subIdx = 0;
            };
            var _local_6:String = ((_local_2 > 0) ? String(this.filterDefs[this.subIdx].filter) : "*");
            var _local_7:String = this.searchQ.toLowerCase();
            var _local_8:* = (_local_7.length > 0);
            this.view = [];
            for each (_local_4 in _local_1)
            {
                if (!((_local_4 == null) || (this.isHiddenLocked(_local_4))))
                {
                    if (_local_4 === this.selItem)
                    {
                        _local_5 = true;
                    };
                    if (((itemMatchesFilter(_local_4, _local_6)) && ((!(_local_8)) || (String(_local_4.sName).toLowerCase().indexOf(_local_7) > -1))))
                    {
                        this.view.push(_local_4);
                    };
                };
            };
            if (!_local_5)
            {
                this.selItem = null;
            };
            this.view.sort(compareItems);
            this.drawModeTabs();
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
                this.tfEmpty.y = Math.round(((this.listH - this.tfEmpty.height) / 2));
                this.tfEmpty.visible = true;
            }
            else
            {
                this.tfEmpty.visible = false;
            };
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

        private function bindRow(_arg_1:LPFElementInvAQRow, _arg_2:Object):void
        {
            _arg_1.priceText = null;
            _arg_1.priceCoins = false;
            _arg_1.locked = this.isLocked(_arg_2);
            _arg_1.silhouette = this.isSilhouetted(_arg_2);
            _arg_1.markCheck = (((this.mode == "shopBuy") && (!(_arg_1.locked))) && (InvCat.isOwned(_arg_2, this.rootClass.world)));
            var _local_3:Object = getLayout().shopinfo;
            _arg_1.limitedStock = (((this.mode == "shopBuy") && (!(_local_3 == null))) && (Boolean(_local_3.bLimited)));
            _arg_1.bind(_arg_2, this.rootClass, (_arg_2 === this.selItem), this.isEquipped(_arg_2));
        }

        private function layoutRows(_arg_1:Boolean=false):void
        {
            var _local_7:String;
            var _local_8:int;
            var _local_9:LPFElementInvAQRow;
            var _local_10:Object;
            var _local_2:int = this.view.length;
            var _local_3:int = (((_local_2 * LPFFrameInvAQ.ROW_H) > this.listH) ? (this.listW - 12) : (this.listW - 2));
            if (_local_3 != this.rowW)
            {
                this.rowW = _local_3;
                _arg_1 = true;
            };
            var _local_4:int = ((_local_2 * LPFFrameInvAQ.ROW_H) - this.listH);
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
            this.scrollRectR.height = this.listH;
            this.listHolder.scrollRect = this.scrollRectR;
            var _local_5:int = int(int((this.scrollY / LPFFrameInvAQ.ROW_H)));
            var _local_6:int = int(int((((this.scrollY + this.listH) - 1) / LPFFrameInvAQ.ROW_H)));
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
                    this.bindRow(_local_9, _local_10);
                    _local_9.y = (_local_8 * LPFFrameInvAQ.ROW_H);
                    this.listHolder.addChild(_local_9);
                }
                else
                {
                    if (_arg_1)
                    {
                        _local_9.rowW = this.rowW;
                        this.bindRow(_local_9, _local_10);
                    };
                };
                _local_8++;
            };
            this.updateScrollbar();
        }

        private function onFavChanged():void
        {
            if (((this.closed) || (this.rootClass == null)))
            {
                return;
            };
            if (this.mode == "shopSell")
            {
                this.rebuild();
            }
            else
            {
                this.refreshActiveRows();
            };
        }

        private function refreshActiveRows():void
        {
            var _local_1:String;
            var _local_2:LPFElementInvAQRow;
            for (_local_1 in this.activeRows)
            {
                _local_2 = this.activeRows[_local_1];
                this.bindRow(_local_2, _local_2.item);
            };
        }

        private function updateScrollbar():void
        {
            var _local_4:Graphics;
            var _local_5:Matrix;
            var _local_1:int = (this.view.length * LPFFrameInvAQ.ROW_H);
            if (_local_1 <= this.listH)
            {
                this.sbTrack.visible = false;
                return;
            };
            this.sbTrack.visible = true;
            var _local_2:int = (this.listH - 4);
            var _local_3:int = int(int(((this.listH * this.listH) / _local_1)));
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
            this.sbThumb.y = int((((_local_2 - this.thumbH) * this.scrollY) / (_local_1 - this.listH)));
        }

        private function hookStageInput():void
        {
            if (((!(this.wheelStage == null)) || (stage == null)))
            {
                return;
            };
            this.wheelStage = stage;
            this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
        }

        private function unhookStageInput():void
        {
            if (this.wheelStage == null)
            {
                return;
            };
            this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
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
            return (Math.max(0, ((this.view.length * LPFFrameInvAQ.ROW_H) - this.listH)));
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            if ((this.view.length * LPFFrameInvAQ.ROW_H) <= this.listH)
            {
                return;
            };
            this.scrollY = (this.scrollY - (_arg_1.delta * (LPFFrameInvAQ.ROW_H / 3)));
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
                this.scrollY = (this.scrollY + ((this.sbTrack.mouseY < this.sbThumb.y) ? -(this.listH) : this.listH));
                this.layoutRows();
            };
        }

        private function onDragMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = ((this.listH - 4) - this.thumbH);
            var _local_3:int = ((this.view.length * LPFFrameInvAQ.ROW_H) - this.listH);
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


    }
}//package 

