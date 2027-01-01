// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameBankAQ

package 
{
    import flash.geom.Matrix;
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.geom.Rectangle;
    import liteAssets.mobile.TouchScroll;
    import flash.geom.Point;
    import flash.utils.Timer;
    import flash.utils.Dictionary;
    import flash.display.DisplayObject;
    import flash.text.TextFormat;
    import flash.display.Graphics;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.FocusEvent;
    import flash.events.TimerEvent;
    import flash.events.MouseEvent;
    import flash.display.BitmapData;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class LPFFrameBankAQ extends LPFFrame 
    {

        private static const LIST_Y:int = 118;
        private static const LIST_H:int = 324;
        private static const BANK_LIST_X:int = 14;
        private static const BANK_LIST_W:int = 300;
        private static const CENTER_X:int = 322;
        private static const CENTER_W:int = 0x0100;
        private static const INV_LIST_X:int = 586;
        private static const INV_LIST_W:int = 300;
        private static const ROW_RIGHT:int = 886;
        private static const SEARCH_X:int = 14;
        private static const SEARCH_Y:int = 40;
        private static const SEARCH_W:int = 420;
        private static const SEARCH_H:int = 24;
        private static const TAB_Y:int = 70;
        private static const TAB_H:int = 24;
        private static const ROW_X0:int = 14;
        private static const LINK_H:int = 18;
        private static const HEADER_Y:int = 98;
        private static const BTN_X:int = 330;
        private static const BTN_W:int = 240;
        private static const BTN_H:int = 30;
        private static const BTN_GAP:int = 6;
        private static const HALF_BTN_W:int = ((BTN_W - BTN_GAP) / 2);//117
        private static const TRANSFER_Y:int = 340;
        private static const SWAP_Y:int = 374;
        private static const HINT_Y:int = 408;
        private static const SPACE_LABEL_Y1:int = ((LIST_Y + LIST_H) + 6);//448
        private static const PILL_W:int = 124;
        private static const PILL_H:int = 26;
        private static const PILL_Y:int = 430;
        private static const CIRCLE_D:int = 20;
        private static const RARITY_ROW_H:int = 22;
        private static const RARITY_LIST_MAXH:int = 220;
        private static const RARITY_LIST_MINW:int = 190;
        private static const BATCH_MIN_GAP:int = 150;
        private static const BATCH_TIMEOUT:int = 5000;
        private static const RESULT_MS:int = 3000;
        private static const TABS:Array = [{
            "label":"All",
            "icon":"iipack",
            "k":"*"
        }, {
            "label":"Weapons",
            "icon":"iwsword",
            "k":"Weapon"
        }, {
            "label":"Armor",
            "icon":"iwarmor",
            "k":"ar"
        }, {
            "label":"Helms",
            "icon":"iihelm",
            "k":"he"
        }, {
            "label":"Capes",
            "icon":"iicape",
            "k":"ba"
        }, {
            "label":"Pets",
            "icon":"iipet",
            "k":"pe"
        }, {
            "label":"Accessories",
            "icon":"iin1",
            "k":"am"
        }, {
            "label":"Items",
            "icon":"iibag",
            "k":"it"
        }, {
            "label":"Enhance",
            "icon":"iidesign",
            "k":"enh"
        }, {
            "label":"Favs",
            "icon":"favstar",
            "k":"fav"
        }, {
            "label":"Houses",
            "icon":"ihhouse",
            "k":"ho"
        }, {
            "label":"Walls",
            "icon":"ihwall",
            "k":"wa"
        }, {
            "label":"Floors",
            "icon":"ihfloor",
            "k":"fl"
        }];
        private static const HOUSE_FILTER_KEYS:Array = ["ho", "wa", "fl"];
        private static const SORT_ORDER:Array = ["Note", "Resource", "Item", "Quest Item", "ServerUse", "Enhancement", "Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand", "Class", "Armor", "Helm", "Cape", "Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring", "Pet"];
        private static const FILTER_MAP:Object = {
            "Weapon":["Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand"],
            "ar":["Class", "Armor"],
            "he":["Helm"],
            "ba":["Cape"],
            "pe":["Pet"],
            "am":["Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring"],
            "it":["Note", "Resource", "Item", "Quest Item", "ServerUse"],
            "enh":["Enhancement"],
            "ho":["House"],
            "wa":["Wall Item"],
            "fl":["Floor Item"]
        };
        private static var sortRank:Object = null;
        private static var mtx:Matrix = new Matrix();
        private static var goldIconClass:Class = null;
        private static var goldIconClassChecked:Boolean = false;
        private static var coinsIconClass:Class = null;
        private static var coinsIconClassChecked:Boolean = false;
        private static const ROW_FILL_MTX:Matrix = new Matrix();
        private static const REBUILD_BATCH_GAP:int = 500;
        public static var active:LPFFrameBankAQ;

        private var rootClass:MovieClip;
        private var closed:Boolean = false;
        private var bankMaster:Array = [];
        private var invMaster:Array = [];
        private var bankView:Array = [];
        private var invView:Array = [];
        private var bankLoaded:Boolean = false;
        private var tabIdx:int = 0;
        private var tabCounts:Array = [];
        private var typeTabs:Object = {};
        private var catOn:Array = [];
        private var tabRow:BankTabRow;
        private var keyStage:Stage;
        private var chipKeys:Array = ["AC", "Gold", "Legend", "Free"];
        private var chipOn:Object = {
            "AC":false,
            "Gold":false,
            "Legend":false,
            "Free":false
        };
        private var chipSprites:Array = [];
        private var chipLabels:Array = [];
        private var rarityDD:Sprite;
        private var rarityDDLabel:TextField;
        private var rarityListPanel:Sprite;
        private var rarityListBg:Shape;
        private var rarityListBorder:Shape;
        private var rarityListHolder:Sprite;
        private var raritySbTrack:Sprite;
        private var raritySbThumb:Sprite;
        private var rarityRows:Array = [];
        private var rarityOpen:Boolean = false;
        private var rarityFilter:int = -1;
        private var rarityCounts:Object = {};
        private var rarityKeys:Array = [];
        private var rarityScrollY:int = 0;
        private var rarityListW:int = 190;
        private var rarityDDW:Number = 0;
        private var rarityRowsDirty:Boolean = true;
        private var rarityScrollRect:Rectangle = new Rectangle();
        private var rarityTrackH:int = 0;
        private var rarityThumbH:int = 0;
        private var rarityMaxScroll:int = 0;
        private var rarityTouch:TouchScroll;
        private var rarityDragOffset:Number = 0;
        private var rarityPt:Point = new Point();
        private var rarityPanelW:Number = 0;
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var searchBox:Sprite;
        private var tfSearch:TextField;
        private var tfPlaceholder:TextField;
        private var selBank:Dictionary;
        private var selInv:Dictionary;
        private var selBankCount:int = 0;
        private var selInvCount:int = 0;
        private var selectionOrder:Array = [];
        private var anchorBank:int = -1;
        private var anchorInv:int = -1;
        private var bankList:BankAQList;
        private var invList:BankAQList;
        private var headerBank:TextField;
        private var headerCenter:TextField;
        private var headerInv:TextField;
        private var allBankTf:Sprite;
        private var noneBankTf:Sprite;
        private var multiBtn:Sprite;
        private var allInvTf:Sprite;
        private var noneInvTf:Sprite;
        private var withdrawBtn:Sprite;
        private var withdrawLabel:TextField;
        private var depositBtn:Sprite;
        private var depositLabel:TextField;
        private var swapBtn:Sprite;
        private var swapLabel:TextField;
        private var hintTf:TextField;
        private var centerLinkTf:TextField;
        private var resultMessage:String = null;
        private var swapPending:Boolean = false;
        private var swapBankId:int = 0;
        private var swapInvId:int = 0;
        private var swapTimer:Timer;
        private var batchRunning:Boolean = false;
        private var batchCancelled:Boolean = false;
        private var batchWaitingResponse:Boolean = false;
        private var batchDirection:String = "";
        private var batchVerb:String = "";
        private var batchQueue:Array = [];
        private var batchTotal:int = 0;
        private var batchMovedCount:int = 0;
        private var batchSkippedCount:int = 0;
        private var batchTimedOut:Dictionary = new Dictionary();
        private var rebuildDirty:Boolean = false;
        private var rebuildListening:Boolean = false;
        private var lastRebuildTime:int = 0;
        private var batchSkipReasons:Object = {};
        private var batchLastSendTime:int = 0;
        private var batchStartTime:int = 0;
        private var busy:Sprite;
        private var busyTitle:TextField;
        private var busyInfo:TextField;
        private var busyBar:Shape;
        private var busyCancel:Sprite;
        private var busyCancelTF:TextField;
        private var batchInFlightItem:Object;
        private var batchInFlightId:int = 0;
        private var batchTimer:Timer;
        private var statusTimer:Timer;
        private var tfBankSlots:TextField;
        private var goldPill:Sprite;
        private var acPill:Sprite;
        private var goldIcon:DisplayObject;
        private var coinsIcon:DisplayObject;
        private var goldCR:Rectangle;
        private var coinsCR:Rectangle;
        private var tfGold:TextField;
        private var tfCoins:TextField;
        private var helpBtn:Sprite;
        private var plusBtn:Sprite;
        private var bankPlusBtn:Sprite;
        private var tfItemSlots:TextField;
        private var tfMiscSlots:TextField;
        private var tfSlotSep:TextField;
        private var fmtWhiteB12:TextFormat;
        private var fmtGoldB12:TextFormat;
        private var fmtSlotNum:TextFormat;
        private var fmtSlotRed:TextFormat;
        private var fmtSlotLabel:TextFormat;

        public function LPFFrameBankAQ():void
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

        private static function ensureSortRank():void
        {
            if (sortRank != null)
            {
                return;
            };
            sortRank = {};
            var _local_1:int;
            while (_local_1 < SORT_ORDER.length)
            {
                sortRank[SORT_ORDER[_local_1]] = _local_1;
                _local_1++;
            };
        }

        public static function rrect(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:uint, _arg_8:uint):void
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

        private static function itemMatchesTab(_arg_1:Object, _arg_2:String):Boolean
        {
            if (_arg_2 == "*")
            {
                return (true);
            };
            if (_arg_2 == "fav")
            {
                return (FavStore.has(_arg_1.ItemID));
            };
            var _local_3:Array = (FILTER_MAP[_arg_2] as Array);
            return (((!(_local_3 == null)) && (_local_3.indexOf(_arg_1.sType) > -1)) || ((_arg_1.sType == "Enhancement") && (String(_arg_1.sES).indexOf(_arg_2) > -1)));
        }


        override public function fOpen(_arg_1:Object):void
        {
            eventTypes = ["refreshItems", "refreshBank", "refreshInventory", "refreshInv", "refreshCoins", "refreshSlots", "previewButton1Update"];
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
            active = this;
            FavStore.addListener(this.onFavChanged);
            this.buildFormats();
            this.selBank = new Dictionary(false);
            this.selInv = new Dictionary(false);
            this.selectionOrder = [];
            this.selBankCount = 0;
            this.selInvCount = 0;
            this.anchorBank = -1;
            this.anchorInv = -1;
            this.batchSkipReasons = {};
            this.swapPending = false;
            this.rarityFilter = -1;
            this.rarityOpen = false;
            this.rarityScrollY = 0;
            if ((("bankOpenHouse" in this.rootClass.world) && (this.rootClass.world.bankOpenHouse == true)))
            {
                this.tabIdx = 10;
                this.rootClass.world.bankOpenHouse = false;
            };
            this.buildSearch();
            this.buildChips();
            this.buildRarityDropdown();
            this.buildTabs();
            this.buildHeaders();
            this.bankList = new BankAQList("bank");
            this.bankList.x = BANK_LIST_X;
            this.bankList.y = LIST_Y;
            this.bankList.onItemClick = this.onBankRowClick;
            this.bankList.selSet = this.selBank;
            this.bankList.setup(this.rootClass, BANK_LIST_W, LIST_H);
            addChild(this.bankList);
            this.invList = new BankAQList("inv");
            this.invList.x = INV_LIST_X;
            this.invList.y = LIST_Y;
            this.invList.onItemClick = this.onInvRowClick;
            this.invList.isRowEquipped = this.isInvEquipped;
            this.invList.selSet = this.selInv;
            this.invList.setup(this.rootClass, INV_LIST_W, LIST_H);
            addChild(this.invList);
            this.buildCenterControls();
            this.buildFooter();
            this.bankLoaded = (this.rootClass.world.bankinfo.BankArray.length > 0);
            this.rebuildMasters();
            this.lastRebuildTime = getTimer();
            this.rebuildViews(true);
            this.drawPills();
            this.drawFooterSlots();
            this.afterSelectionChange();
        }

        override public function fClose():void
        {
            if (this.closed)
            {
                return;
            };
            this.closed = true;
            FavStore.removeListener(this.onFavChanged);
            if (active == this)
            {
                active = null;
            };
            this.hideBusy();
            this.stopBatchTimer();
            this.stopStatusTimer();
            this.stopSwapTimer();
            if (this.rebuildListening)
            {
                this.rebuildListening = false;
                removeEventListener(Event.ENTER_FRAME, this.onRebuildFrame);
            };
            this.rebuildDirty = false;
            this.batchQueue = [];
            this.batchRunning = false;
            this.swapPending = false;
            if (this.searchTimer != null)
            {
                this.searchTimer.stop();
                this.searchTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer);
                this.searchTimer = null;
            };
            if ((((!(stage == null)) && (!(this.tfSearch == null))) && (stage.focus == this.tfSearch)))
            {
                stage.focus = null;
            };
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageMouseDownRarity, true);
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKeyDownRarity);
                stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheelRarity, true);
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onRarityDragMove);
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.onRarityDragUp);
            };
            if (this.rarityTouch != null)
            {
                this.rarityTouch.detach();
                this.rarityTouch = null;
            };
            if (this.tabRow != null)
            {
                this.tabRow.destroy();
                this.tabRow = null;
            };
            this.unhookStageKeys();
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
            if (this.bankList != null)
            {
                this.bankList.destroy();
                this.bankList = null;
            };
            if (this.invList != null)
            {
                this.invList.destroy();
                this.invList = null;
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
            if (((this.closed) || (this.rootClass == null)))
            {
                return;
            };
            switch (String(_arg_1.eventType))
            {
                case "refreshItems":
                    this.markRebuild();
                    if (((this.batchRunning) && (this.batchWaitingResponse)))
                    {
                        this.checkBatchConfirmation();
                    };
                    if (this.swapPending)
                    {
                        this.checkSwapConfirmation();
                    };
                    return;
                case "refreshBank":
                    this.bankLoaded = true;
                    this.markRebuild();
                    if (((this.batchRunning) && (this.batchWaitingResponse)))
                    {
                        this.checkBatchConfirmation();
                    };
                    if (this.swapPending)
                    {
                        this.checkSwapConfirmation();
                    };
                    return;
                case "refreshInventory":
                    this.markRebuild();
                    return;
                case "refreshInv":
                    return;
                case "refreshCoins":
                    this.drawPills();
                    return;
                case "refreshSlots":
                    this.drawFooterSlots();
                    return;
                case "previewButton1Update":
                    return;
            };
        }

        private function onFavChanged():void
        {
            if (((!(this.closed)) && (!(this.rootClass == null))))
            {
                this.markRebuild();
            };
        }

        private function markRebuild():void
        {
            this.rebuildDirty = true;
            if (this.rebuildListening)
            {
                return;
            };
            this.rebuildListening = true;
            addEventListener(Event.ENTER_FRAME, this.onRebuildFrame, false, 0, true);
        }

        private function onRebuildFrame(_arg_1:Event):void
        {
            if (((this.closed) || (this.rootClass == null)))
            {
                this.rebuildListening = false;
                removeEventListener(Event.ENTER_FRAME, this.onRebuildFrame);
                return;
            };
            if (((this.batchRunning) && ((getTimer() - this.lastRebuildTime) < REBUILD_BATCH_GAP)))
            {
                return;
            };
            this.flushRebuild();
        }

        private function flushRebuild():void
        {
            if (this.rebuildListening)
            {
                this.rebuildListening = false;
                removeEventListener(Event.ENTER_FRAME, this.onRebuildFrame);
            };
            if ((((!(this.rebuildDirty)) || (this.closed)) || (this.rootClass == null)))
            {
                return;
            };
            this.rebuildDirty = false;
            this.lastRebuildTime = getTimer();
            this.rebuildMasters();
            this.rebuildViews(false);
            this.afterSelectionChange();
        }

        private function buildFormats():void
        {
            this.fmtWhiteB12 = MailArt.fmt(12, 0xFFFFFF, true, false);
            this.fmtGoldB12 = MailArt.fmt(12, 0xE0B300, true, false);
            this.fmtSlotNum = MailArt.fmt(12, 0xFFFFFF, true);
            this.fmtSlotRed = MailArt.fmt(12, 16729156, true);
            this.fmtSlotLabel = MailArt.fmt(12, 0x999999, false);
        }

        private function buildSearch():void
        {
            this.searchBox = new Sprite();
            this.searchBox.x = SEARCH_X;
            this.searchBox.y = SEARCH_Y;
            var _local_1:Graphics = this.searchBox.graphics;
            rrect(_local_1, 0, 0, SEARCH_W, SEARCH_H, 6, 855309, 0x3A3A3A);
            var _local_2:Number = (SEARCH_W - 14);
            var _local_3:Number = (SEARCH_H / 2);
            _local_1.lineStyle(2, 0x999999, 1, true);
            _local_1.drawCircle(_local_2, _local_3, 5);
            _local_1.moveTo((_local_2 + 3.5), (_local_3 + 3.5));
            _local_1.lineTo((_local_2 + 6.5), (_local_3 + 6.5));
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
            this.tfSearch.maxChars = 60;
            this.tfSearch.restrict = null;
            this.tfSearch.defaultTextFormat = MailArt.fmt(12, 0xFFFFFF);
            this.tfSearch.text = "Wg";
            var _local_4:Number = (this.tfSearch.textHeight + 4);
            this.tfSearch.text = "";
            this.tfSearch.width = ((SEARCH_W - 8) - 26);
            this.tfSearch.height = _local_4;
            this.tfSearch.x = 8;
            this.tfSearch.y = Math.round(((SEARCH_H - _local_4) / 2));
            this.tfPlaceholder = LPFElementInvAQRow.makeTF(12, 0x777777);
            this.tfPlaceholder.text = "Search bank & inventory";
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
            SearchAssist.attach(this.rootClass, this.searchBox, this.tfSearch, this.tfPlaceholder, SEARCH_W, SEARCH_H, 855309);
            this.searchTimer = new Timer(150, 1);
            this.searchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer);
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
            this.rebuildViews(true);
        }

        private function buildChips():void
        {
            var _local_1:int;
            var _local_2:Sprite;
            var _local_3:TextField;
            _local_1 = 0;
            while (_local_1 < this.chipKeys.length)
            {
                _local_2 = new Sprite();
                _local_2.buttonMode = true;
                _local_2.mouseChildren = false;
                _local_2.name = this.chipKeys[_local_1];
                _local_3 = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
                _local_3.text = this.chipKeys[_local_1];
                _local_2.addChild(_local_3);
                _local_2.addEventListener(MouseEvent.CLICK, this.onChipClick, false, 0, true);
                addChild(_local_2);
                this.chipSprites.push(_local_2);
                this.chipLabels.push(_local_3);
                _local_1++;
            };
            this.multiBtn = new Sprite();
            this.multiBtn.buttonMode = true;
            this.multiBtn.mouseChildren = false;
            _local_3 = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
            _local_3.text = "Multi-select";
            this.multiBtn.addChild(_local_3);
            this.multiBtn.addEventListener(MouseEvent.CLICK, this.onMultiClick, false, 0, true);
            addChild(this.multiBtn);
            this.layoutChips();
        }

        private function layoutChips():void
        {
            var _local_2:int;
            var _local_3:Sprite;
            var _local_4:TextField;
            var _local_5:Number;
            var _local_6:Boolean;
            var _local_1:Number = ((SEARCH_X + SEARCH_W) + 8);
            _local_2 = 0;
            while (_local_2 < this.chipSprites.length)
            {
                _local_3 = this.chipSprites[_local_2];
                _local_4 = this.chipLabels[_local_2];
                _local_6 = this.chipOn[this.chipKeys[_local_2]];
                _local_5 = (_local_4.textWidth + 20);
                _local_3.x = _local_1;
                _local_3.y = SEARCH_Y;
                _local_3.graphics.clear();
                if (_local_6)
                {
                    rrect(_local_3.graphics, 0, 0, _local_5, SEARCH_H, 12, 4862488, 13145646);
                }
                else
                {
                    rrectRow(_local_3.graphics, 0, 0, _local_5, SEARCH_H, 12, 0x3A3A3A);
                };
                _local_4.textColor = ((_local_6) ? 0xFFFFFF : 0xBBBBBB);
                _local_4.x = Math.round(((_local_5 - _local_4.width) / 2));
                _local_4.y = Math.round(((SEARCH_H - _local_4.height) / 2));
                _local_1 = (_local_1 + (_local_5 + 8));
                _local_2++;
            };
            _local_4 = TextField(this.multiBtn.getChildAt(0));
            _local_6 = this.multiOn();
            _local_5 = (_local_4.textWidth + 20);
            this.multiBtn.x = _local_1;
            this.multiBtn.y = SEARCH_Y;
            this.multiBtn.graphics.clear();
            if (_local_6)
            {
                rrect(this.multiBtn.graphics, 0, 0, _local_5, SEARCH_H, 6, 4862488, 13145646);
            }
            else
            {
                rrectRow(this.multiBtn.graphics, 0, 0, _local_5, SEARCH_H, 6, 0x3A3A3A);
            };
            _local_4.textColor = ((_local_6) ? 0xFFFFFF : 0xBBBBBB);
            _local_4.x = Math.round(((_local_5 - _local_4.width) / 2));
            _local_4.y = Math.round(((SEARCH_H - _local_4.height) / 2));
        }

        private function onChipClick(_arg_1:MouseEvent):void
        {
            var _local_2:String = Sprite(_arg_1.currentTarget).name;
            switch (_local_2)
            {
                case "AC":
                    this.chipOn.AC = (!(this.chipOn.AC));
                    if (this.chipOn.AC)
                    {
                        this.chipOn.Gold = false;
                    };
                    break;
                case "Gold":
                    this.chipOn.Gold = (!(this.chipOn.Gold));
                    if (this.chipOn.Gold)
                    {
                        this.chipOn.AC = false;
                    };
                    break;
                case "Legend":
                    this.chipOn.Legend = (!(this.chipOn.Legend));
                    if (this.chipOn.Legend)
                    {
                        this.chipOn.Free = false;
                    };
                    break;
                case "Free":
                    this.chipOn.Free = (!(this.chipOn.Free));
                    if (this.chipOn.Free)
                    {
                        this.chipOn.Legend = false;
                    };
                    break;
            };
            this.layoutChips();
            this.rebuildViews(true);
        }

        private function chipMatches(_arg_1:Object):Boolean
        {
            var _local_2:Boolean = true;
            if (this.chipOn.AC)
            {
                _local_2 = (int(_arg_1.bCoins) == 1);
            }
            else
            {
                if (this.chipOn.Gold)
                {
                    _local_2 = (int(_arg_1.bCoins) == 0);
                };
            };
            if (this.chipOn.Legend)
            {
                _local_2 = ((_local_2) && (int(_arg_1.bUpg) == 1));
            }
            else
            {
                if (this.chipOn.Free)
                {
                    _local_2 = ((_local_2) && (int(_arg_1.bUpg) == 0));
                };
            };
            return (_local_2);
        }

        private function normalizeRty(_arg_1:int):int
        {
            return ((_arg_1 == 10) ? 0 : _arg_1);
        }

        private function rarityMatches(_arg_1:Object):Boolean
        {
            return ((this.rarityFilter == -1) || (this.normalizeRty(int(_arg_1.iRty)) == this.rarityFilter));
        }

        private function getRarityLabel(_arg_1:int):String
        {
            return ((this.rootClass != null) ? String(this.rootClass.getRarityString(_arg_1)) : "Unknown");
        }

        private function rarityEntryLabel(_arg_1:int, _arg_2:int):String
        {
            var _local_3:String = ((_arg_1 == -1) ? "All rarities" : this.getRarityLabel(_arg_1));
            return (((_local_3 + " (") + this.rootClass.strNumWithCommas(_arg_2)) + ")");
        }

        private function buildRarityDropdown():void
        {
            this.rarityDD = new Sprite();
            this.rarityDD.buttonMode = true;
            this.rarityDD.mouseChildren = false;
            this.rarityDDLabel = LPFElementInvAQRow.makeTF(11, 0xBBBBBB, true);
            this.rarityDD.addChild(this.rarityDDLabel);
            this.rarityDD.addEventListener(MouseEvent.CLICK, this.onRarityDDClick, false, 0, true);
            addChild(this.rarityDD);
            this.rarityListPanel = new Sprite();
            this.rarityListPanel.visible = false;
            this.rarityListBg = new Shape();
            this.rarityListHolder = new Sprite();
            this.rarityListBorder = new Shape();
            this.raritySbTrack = new Sprite();
            this.raritySbThumb = new Sprite();
            this.raritySbTrack.addChild(this.raritySbThumb);
            this.raritySbThumb.buttonMode = true;
            this.raritySbThumb.addEventListener(MouseEvent.MOUSE_DOWN, this.onRarityThumbDown, false, 0, true);
            this.raritySbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onRarityTrackDown, false, 0, true);
            this.rarityListPanel.addChild(this.rarityListBg);
            this.rarityListPanel.addChild(this.rarityListHolder);
            this.rarityListPanel.addChild(this.rarityListBorder);
            this.rarityListPanel.addChild(this.raritySbTrack);
            addChild(this.rarityListPanel);
            this.rarityTouch = TouchScroll.attach(this.rarityListHolder, this.rarityTouchGetPos, this.rarityTouchSetPos, this.rarityTouchGetMax);
            this.layoutRarityDropdown();
            if (stage != null)
            {
                stage.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageMouseDownRarity, true, 0, true);
                stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKeyDownRarity, false, 0, true);
                stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheelRarity, true, 0, true);
            };
        }

        private function rarityTouchGetPos():Number
        {
            return (this.rarityScrollY);
        }

        private function rarityTouchSetPos(_arg_1:Number):void
        {
            this.rarityScrollY = int(_arg_1);
            this.layoutRarityListPanel();
        }

        private function rarityTouchGetMax():Number
        {
            var _local_1:int = (this.rarityRows.length * RARITY_ROW_H);
            return (Math.max(0, (_local_1 - Math.min(_local_1, RARITY_LIST_MAXH))));
        }

        private function currentRarityLabel():String
        {
            return (((this.rarityFilter == -1) ? "All rarities" : this.getRarityLabel(this.rarityFilter)) + " ▼");
        }

        private function layoutRarityDropdown():void
        {
            var _local_1:* = (!(this.rarityFilter == -1));
            this.rarityDDLabel.text = this.currentRarityLabel();
            this.rarityDDLabel.textColor = ((_local_1) ? 0xFFFFFF : 0xBBBBBB);
            var _local_2:Number = ((this.multiBtn.x + this.multiBtn.width) + 8);
            var _local_3:Number = Math.min(Math.max((this.rarityDDLabel.textWidth + 28), 120), (ROW_RIGHT - _local_2));
            var _local_4:Number = (ROW_RIGHT - _local_3);
            this.rarityDD.x = _local_4;
            this.rarityDD.y = SEARCH_Y;
            this.rarityDD.graphics.clear();
            if (_local_1)
            {
                rrect(this.rarityDD.graphics, 0, 0, _local_3, SEARCH_H, 6, 4862488, 13145646);
            }
            else
            {
                rrectRow(this.rarityDD.graphics, 0, 0, _local_3, SEARCH_H, 6, 0x3A3A3A);
            };
            this.rarityDDLabel.x = Math.round(((_local_3 - this.rarityDDLabel.width) / 2));
            this.rarityDDLabel.y = Math.round(((SEARCH_H - this.rarityDDLabel.height) / 2));
            this.rarityDDW = _local_3;
            this.rarityListPanel.x = ((_local_4 + _local_3) - Math.max(_local_3, this.rarityPanelW));
            this.rarityListPanel.y = ((SEARCH_Y + SEARCH_H) + 4);
        }

        private function onRarityDDClick(_arg_1:MouseEvent):void
        {
            this.setRarityOpen((!(this.rarityOpen)));
        }

        private function setRarityOpen(_arg_1:Boolean):void
        {
            if (this.rarityOpen == _arg_1)
            {
                return;
            };
            this.rarityOpen = _arg_1;
            this.rarityListPanel.visible = _arg_1;
            if (_arg_1)
            {
                if (this.rarityRowsDirty)
                {
                    this.rarityRowsDirty = false;
                    this.rebuildRarityRows();
                };
                this.rarityScrollY = 0;
                this.layoutRarityListPanel();
                setChildIndex(this.rarityListPanel, (numChildren - 1));
            };
        }

        private function markRarityRowsDirty():void
        {
            if (this.rarityOpen)
            {
                this.rebuildRarityRows();
                this.layoutRarityListPanel();
            }
            else
            {
                this.rarityRowsDirty = true;
            };
        }

        private function rebuildRarityCounts():void
        {
            var _local_3:Object;
            var _local_4:int;
            var _local_1:Object = {};
            var _local_2:Array = [];
            for each (_local_3 in this.bankMaster)
            {
                if (_local_3 != null)
                {
                    _local_4 = this.normalizeRty(int(_local_3.iRty));
                    if (_local_1[_local_4] == undefined)
                    {
                        _local_1[_local_4] = 0;
                        _local_2.push(_local_4);
                    };
                    _local_1[_local_4]++;
                };
            };
            _local_2.sort(Array.NUMERIC);
            this.rarityCounts = _local_1;
            this.rarityKeys = _local_2;
            if (((!(this.rarityFilter == -1)) && (_local_1[this.rarityFilter] == undefined)))
            {
                this.rarityFilter = -1;
            };
            this.markRarityRowsDirty();
            this.layoutRarityDropdown();
        }

        private function clearRarityRows():void
        {
            var _local_1:Sprite;
            for each (_local_1 in this.rarityRows)
            {
                _local_1.removeEventListener(MouseEvent.CLICK, this.onRarityRowClick);
                _local_1.removeEventListener(MouseEvent.ROLL_OVER, this.onRarityRowOver);
                _local_1.removeEventListener(MouseEvent.ROLL_OUT, this.onRarityRowOut);
                if (_local_1.parent != null)
                {
                    _local_1.parent.removeChild(_local_1);
                };
            };
            this.rarityRows = [];
        }

        private function drawRarityRowBg(_arg_1:Sprite, _arg_2:int, _arg_3:int, _arg_4:Boolean):void
        {
            var _local_5:Graphics = _arg_1.graphics;
            _local_5.clear();
            var _local_6:* = (_arg_3 == this.rarityFilter);
            var _local_7:uint = ((_arg_4) ? 0x2A2A2A : ((_local_6) ? 3351567 : 657930));
            var _local_8:Number = (((_arg_4) || (_local_6)) ? 1 : 0);
            _local_5.beginFill(_local_7, _local_8);
            _local_5.drawRect(0, 0, _arg_2, RARITY_ROW_H);
            _local_5.endFill();
        }

        private function buildRarityRow(_arg_1:int, _arg_2:String, _arg_3:int, _arg_4:int):Sprite
        {
            var _local_5:Sprite = new Sprite();
            _local_5.name = String(_arg_1);
            _local_5.buttonMode = true;
            _local_5.mouseChildren = false;
            var _local_6:TextField = LPFElementInvAQRow.makeTF(12, ((_arg_1 == this.rarityFilter) ? 0xE0B300 : 0xCCCCCC), true);
            _local_6.text = _arg_2;
            _local_5.addChild(_local_6);
            _local_6.x = 10;
            _local_6.y = Math.round(((RARITY_ROW_H - _local_6.height) / 2));
            this.drawRarityRowBg(_local_5, _arg_4, _arg_1, false);
            _local_5.y = _arg_3;
            _local_5.addEventListener(MouseEvent.CLICK, this.onRarityRowClick, false, 0, true);
            _local_5.addEventListener(MouseEvent.ROLL_OVER, this.onRarityRowOver, false, 0, true);
            _local_5.addEventListener(MouseEvent.ROLL_OUT, this.onRarityRowOut, false, 0, true);
            return (_local_5);
        }

        private function rebuildRarityRows():void
        {
            var _local_2:int;
            var _local_3:TextField;
            var _local_4:Number;
            var _local_5:Object;
            var _local_6:int;
            var _local_7:Sprite;
            this.clearRarityRows();
            if (this.rootClass == null)
            {
                return;
            };
            var _local_1:Array = [{
                "key":-1,
                "label":this.rarityEntryLabel(-1, this.bankMaster.length)
            }];
            for each (_local_2 in this.rarityKeys)
            {
                _local_1.push({
                    "key":_local_2,
                    "label":this.rarityEntryLabel(_local_2, int(this.rarityCounts[_local_2]))
                });
            };
            _local_3 = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            _local_4 = 0;
            for each (_local_5 in _local_1)
            {
                _local_3.text = String(_local_5.label);
                if (_local_3.textWidth > _local_4)
                {
                    _local_4 = _local_3.textWidth;
                };
            };
            this.rarityListW = (Math.max((RARITY_LIST_MINW - 20), int(_local_4)) + 20);
            _local_6 = 0;
            for each (_local_5 in _local_1)
            {
                _local_7 = this.buildRarityRow(int(_local_5.key), String(_local_5.label), _local_6, this.rarityListW);
                this.rarityListHolder.addChild(_local_7);
                this.rarityRows.push(_local_7);
                _local_6 = (_local_6 + RARITY_ROW_H);
            };
            this.layoutRarityListPanel();
        }

        private function layoutRarityListPanel():void
        {
            var _local_8:int;
            var _local_9:int;
            var _local_1:int = this.rarityRows.length;
            var _local_2:int = (_local_1 * RARITY_ROW_H);
            var _local_3:int = Math.min(_local_2, RARITY_LIST_MAXH);
            if (_local_3 <= 0)
            {
                _local_3 = RARITY_ROW_H;
            };
            var _local_4:* = (_local_2 > _local_3);
            var _local_5:int = (this.rarityListW + ((_local_4) ? 10 : 0));
            this.rarityPanelW = _local_5;
            this.rarityListPanel.x = ((this.rarityDD.x + this.rarityDDW) - Math.max(this.rarityDDW, _local_5));
            var _local_6:Graphics = this.rarityListBg.graphics;
            _local_6.clear();
            _local_6.beginFill(657930);
            _local_6.drawRoundRect(0, 0, _local_5, _local_3, 8, 8);
            _local_6.endFill();
            _local_6 = this.rarityListBorder.graphics;
            _local_6.clear();
            _local_6.lineStyle(1, 0x2A2A2A, 1, true);
            _local_6.drawRoundRect(0, 0, _local_5, _local_3, 8, 8);
            var _local_7:int = Math.max(0, (_local_2 - _local_3));
            if (this.rarityScrollY > _local_7)
            {
                this.rarityScrollY = _local_7;
            };
            if (this.rarityScrollY < 0)
            {
                this.rarityScrollY = 0;
            };
            this.rarityScrollRect.x = 0;
            this.rarityScrollRect.y = this.rarityScrollY;
            this.rarityScrollRect.width = ((_local_4) ? (_local_5 - 10) : _local_5);
            this.rarityScrollRect.height = _local_3;
            this.rarityListHolder.scrollRect = this.rarityScrollRect;
            this.raritySbTrack.visible = _local_4;
            if (_local_4)
            {
                this.raritySbTrack.x = (_local_5 - 10);
                this.raritySbTrack.y = 2;
                _local_6 = this.raritySbTrack.graphics;
                _local_6.clear();
                _local_6.beginFill(0x1A1A1A);
                _local_6.drawRoundRect(0, 0, 8, (_local_3 - 4), 8, 8);
                _local_6.endFill();
                _local_8 = (_local_3 - 4);
                _local_9 = int(Math.max(24, Math.min(_local_8, int(((_local_3 * _local_3) / _local_2)))));
                mtx.createGradientBox(8, _local_9, 0, 0, 0);
                _local_6 = this.raritySbThumb.graphics;
                _local_6.clear();
                _local_6.lineStyle(1, 13145646, 1, true);
                _local_6.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], mtx);
                _local_6.drawRoundRect(0, 0, 8, _local_9, 8, 8);
                _local_6.endFill();
                this.raritySbThumb.y = ((_local_7 > 0) ? int((((_local_8 - _local_9) * this.rarityScrollY) / _local_7)) : 0);
                this.rarityTrackH = _local_8;
                this.rarityThumbH = _local_9;
                this.rarityMaxScroll = _local_7;
            };
            this.rarityListPanel.y = ((SEARCH_Y + SEARCH_H) + 4);
        }

        private function onRarityRowOver(_arg_1:MouseEvent):void
        {
            var _local_2:Sprite = Sprite(_arg_1.currentTarget);
            this.drawRarityRowBg(_local_2, this.rarityListW, int(_local_2.name), true);
        }

        private function onRarityRowOut(_arg_1:MouseEvent):void
        {
            var _local_2:Sprite = Sprite(_arg_1.currentTarget);
            this.drawRarityRowBg(_local_2, this.rarityListW, int(_local_2.name), false);
        }

        private function onRarityRowClick(_arg_1:MouseEvent):void
        {
            this.selectRarity(int(Sprite(_arg_1.currentTarget).name));
        }

        private function selectRarity(_arg_1:int):void
        {
            this.setRarityOpen(false);
            if (_arg_1 == this.rarityFilter)
            {
                return;
            };
            this.rarityFilter = _arg_1;
            this.markRarityRowsDirty();
            this.layoutRarityDropdown();
            this.rebuildViews(true);
        }

        private function onStageWheelRarity(_arg_1:MouseEvent):void
        {
            if (!this.rarityOpen)
            {
                return;
            };
            if (!this.rarityListPanel.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                return;
            };
            _arg_1.stopImmediatePropagation();
            var _local_2:int = (this.rarityRows.length * RARITY_ROW_H);
            var _local_3:int = Math.min(_local_2, RARITY_LIST_MAXH);
            if (_local_2 <= _local_3)
            {
                return;
            };
            this.rarityScrollY = (this.rarityScrollY - (_arg_1.delta * (RARITY_ROW_H / 3)));
            this.layoutRarityListPanel();
        }

        private function localYIn(_arg_1:DisplayObject, _arg_2:MouseEvent):Number
        {
            this.rarityPt.x = _arg_2.stageX;
            this.rarityPt.y = _arg_2.stageY;
            return (_arg_1.globalToLocal(this.rarityPt).y);
        }

        private function onRarityThumbDown(_arg_1:MouseEvent):void
        {
            _arg_1.stopPropagation();
            if (stage == null)
            {
                return;
            };
            this.rarityDragOffset = this.localYIn(this.raritySbThumb, _arg_1);
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onRarityDragMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onRarityDragUp, false, 0, true);
        }

        private function onRarityDragMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = (this.rarityTrackH - this.rarityThumbH);
            if (((!(this.rarityOpen)) || (_local_2 <= 0)))
            {
                return;
            };
            var _local_3:Number = Math.max(0, Math.min(_local_2, (this.localYIn(this.raritySbTrack, _arg_1) - this.rarityDragOffset)));
            this.rarityScrollY = int(((_local_3 / _local_2) * this.rarityMaxScroll));
            this.layoutRarityListPanel();
            _arg_1.updateAfterEvent();
        }

        private function onRarityDragUp(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onRarityDragMove);
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onRarityDragUp);
        }

        private function onRarityTrackDown(_arg_1:MouseEvent):void
        {
            if (_arg_1.target == this.raritySbThumb)
            {
                return;
            };
            this.rarityScrollY = (this.rarityScrollY + ((this.localYIn(this.raritySbTrack, _arg_1) < this.raritySbThumb.y) ? -(this.rarityTrackH + 4) : (this.rarityTrackH + 4)));
            this.layoutRarityListPanel();
        }

        private function onStageMouseDownRarity(_arg_1:MouseEvent):void
        {
            if (!this.rarityOpen)
            {
                return;
            };
            if (this.rarityDD.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                return;
            };
            if (this.rarityListPanel.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                return;
            };
            this.setRarityOpen(false);
        }

        private function onStageKeyDownRarity(_arg_1:KeyboardEvent):void
        {
            if (!this.rarityOpen)
            {
                return;
            };
            if (_arg_1.keyCode == Keyboard.ESCAPE)
            {
                this.setRarityOpen(false);
            };
        }

        private function buildTabIcon(link:String, box:int, maxW:int):DisplayObject
        {
            var d:DisplayObject;
            var c:Class;
            var bh:Number;
            var bw:Number;
            var sc:Number;
            if (((this.rootClass == null) || (this.rootClass.world == null)))
            {
                return (null);
            };
            var holder:Sprite = new Sprite();
            if (link == "favstar")
            {
                d = FavStore.starShape(box);
            }
            else
            {
                c = this.rootClass.world.getClass(link);
                if (c == null)
                {
                    return (null);
                };
                try
                {
                    d = (new (c)() as DisplayObject);
                }
                catch(e:Error)
                {
                    return (null);
                };
                if (d == null)
                {
                    return (null);
                };
                bh = d.height;
                bw = d.width;
                if (bh > 0)
                {
                    sc = ((link == "iCheck") ? (16 / bh) : (box / bh));
                    if ((bw * sc) > maxW)
                    {
                        sc = (maxW / bw);
                    };
                    d.scaleX = (d.scaleY = sc);
                };
            };
            holder.addChild(d);
            LPFElementInvAQRow.centerAt(d, Math.round((maxW / 2)), Math.round((box / 2)));
            return (holder);
        }

        private function buildTabs():void
        {
            var _local_3:int;
            var _local_1:Array = [];
            var _local_2:Array = [];
            _local_3 = 0;
            while (_local_3 < TABS.length)
            {
                _local_1.push(TABS[_local_3].label);
                _local_2.push(this.buildTabIcon(TABS[_local_3].icon, 14, 14));
                _local_3++;
            };
            this.tabRow = new BankTabRow("Q", "E", TAB_H, ROW_X0, ROW_RIGHT, 14);
            this.tabRow.y = TAB_Y;
            this.tabRow.onSelect = this.selectTab;
            this.tabRow.setTabs(_local_1, _local_2);
            addChild(this.tabRow);
            if (stage != null)
            {
                this.hookStageKeys();
            }
            else
            {
                addEventListener(Event.ADDED_TO_STAGE, this.onAddedHook, false, 0, true);
            };
        }

        private function selectTab(_arg_1:int):void
        {
            if (_arg_1 == this.tabIdx)
            {
                return;
            };
            if (((_arg_1 < this.catOn.length) && (!(this.catOn[_arg_1]))))
            {
                return;
            };
            this.tabIdx = _arg_1;
            this.tabRow.reveal();
            this.applyFilterChange();
        }

        private function applyFilterChange():void
        {
            this.rebuildViews(true);
            this.pruneToView("bank", this.selBank, this.bankView);
            this.pruneToView("inv", this.selInv, this.invView);
            this.bankList.refreshHighlight();
            this.invList.refreshHighlight();
            this.afterSelectionChange();
        }

        private function hookStageKeys():void
        {
            if (((!(this.keyStage == null)) || (stage == null)))
            {
                return;
            };
            this.keyStage = stage;
            this.keyStage.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true, 100, true);
            this.keyStage.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false, 100, true);
            this.keyStage.addEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, true, 100, true);
            this.keyStage.addEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, false, 100, true);
        }

        private function unhookStageKeys():void
        {
            if (this.keyStage == null)
            {
                return;
            };
            this.keyStage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true);
            this.keyStage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false);
            this.keyStage.removeEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, true);
            this.keyStage.removeEventListener(KeyboardEvent.KEY_UP, this.onStageKeyUp, false);
            this.keyStage = null;
        }

        private function onAddedHook(_arg_1:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
            this.hookStageKeys();
        }

        private function isTypingFocus():Boolean
        {
            var _local_1:Object = ((this.keyStage != null) ? this.keyStage.focus : null);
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
                this.tabRow.step(-1);
            }
            else
            {
                if (_arg_1.keyCode == 69)
                {
                    _arg_1.stopImmediatePropagation();
                    this.tabRow.step(1);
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

        private function pruneToView(_arg_1:String, _arg_2:Dictionary, _arg_3:Array):void
        {
            var _local_5:Object;
            var _local_6:Array;
            var _local_7:Object;
            var _local_4:Dictionary = new Dictionary(false);
            for each (_local_5 in _arg_3)
            {
                _local_4[_local_5] = true;
            };
            _local_6 = [];
            for (_local_7 in _arg_2)
            {
                if (!(_local_7 in _local_4))
                {
                    _local_6.push(_local_7);
                };
            };
            for each (_local_7 in _local_6)
            {
                this.removeFromSelection(_arg_1, _local_7);
            };
        }

        private function buildLinkBtn(_arg_1:String, _arg_2:Function):Sprite
        {
            var _local_3:Sprite = new Sprite();
            _local_3.buttonMode = true;
            _local_3.mouseChildren = false;
            var _local_4:TextField = LPFElementInvAQRow.makeTF(11, 0xBBBBBB, true);
            _local_4.text = _arg_1;
            _local_3.addChild(_local_4);
            var _local_5:int = (int(_local_4.textWidth) + 14);
            _local_4.x = Math.round(((_local_5 - _local_4.width) / 2));
            _local_4.y = Math.round(((LINK_H - _local_4.height) / 2));
            this.drawLinkBtn(_local_3, false);
            _local_3.addEventListener(MouseEvent.CLICK, _arg_2, false, 0, true);
            _local_3.addEventListener(MouseEvent.ROLL_OVER, this.onHeaderLinkOver, false, 0, true);
            _local_3.addEventListener(MouseEvent.ROLL_OUT, this.onHeaderLinkOut, false, 0, true);
            return (_local_3);
        }

        private function drawLinkBtn(_arg_1:Sprite, _arg_2:Boolean):void
        {
            var _local_3:TextField = TextField(_arg_1.getChildAt(0));
            var _local_4:int = (int(_local_3.textWidth) + 14);
            _arg_1.graphics.clear();
            var _local_5:Boolean = _arg_2;
            if (_local_5)
            {
                rrect(_arg_1.graphics, 0, 0, _local_4, LINK_H, 5, 4862488, 13145646);
            }
            else
            {
                rrectRow(_arg_1.graphics, 0, 0, _local_4, LINK_H, 5, 0x3A3A3A);
            };
            _local_3.textColor = ((_local_5) ? 0xFFFFFF : 0xBBBBBB);
        }

        private function onHeaderLinkOver(_arg_1:MouseEvent):void
        {
            this.drawLinkBtn(Sprite(_arg_1.currentTarget), true);
        }

        private function onHeaderLinkOut(_arg_1:MouseEvent):void
        {
            this.drawLinkBtn(Sprite(_arg_1.currentTarget), false);
        }

        private function buildHeaders():void
        {
            this.headerBank = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.headerBank.text = "Bank (0)";
            this.headerBank.x = BANK_LIST_X;
            this.headerBank.y = HEADER_Y;
            addChild(this.headerBank);
            this.headerCenter = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.headerCenter.text = "Preview";
            this.headerCenter.x = CENTER_X;
            this.headerCenter.y = HEADER_Y;
            addChild(this.headerCenter);
            this.headerInv = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.headerInv.text = "Inventory (0)";
            this.headerInv.x = INV_LIST_X;
            this.headerInv.y = HEADER_Y;
            addChild(this.headerInv);
            this.allBankTf = this.buildLinkBtn("All", this.onAllBankClick);
            addChild(this.allBankTf);
            this.noneBankTf = this.buildLinkBtn("None", this.onNoneBankClick);
            addChild(this.noneBankTf);
            this.allInvTf = this.buildLinkBtn("All", this.onAllInvClick);
            addChild(this.allInvTf);
            this.noneInvTf = this.buildLinkBtn("None", this.onNoneInvClick);
            addChild(this.noneInvTf);
            this.updateHeaders();
        }

        private function updateHeaders():void
        {
            var _local_1:String = ((this.selBankCount > 0) ? ((" · " + this.selBankCount) + " selected") : "");
            var _local_2:String = ((this.selInvCount > 0) ? ((" · " + this.selInvCount) + " selected") : "");
            LPFElementInvAQRow.setRuns(this.headerBank, (("Bank (" + this.bankView.length) + ")"), this.fmtWhiteB12, _local_1, this.fmtGoldB12);
            LPFElementInvAQRow.setRuns(this.headerInv, (("Inventory (" + this.invView.length) + ")"), this.fmtWhiteB12, _local_2, this.fmtGoldB12);
            this.noneBankTf.y = HEADER_Y;
            this.noneBankTf.x = ((BANK_LIST_X + BANK_LIST_W) - int(this.noneBankTf.width));
            this.allBankTf.y = HEADER_Y;
            this.allBankTf.x = ((this.noneBankTf.x - 6) - int(this.allBankTf.width));
            this.noneInvTf.y = HEADER_Y;
            this.noneInvTf.x = (ROW_RIGHT - int(this.noneInvTf.width));
            this.allInvTf.y = HEADER_Y;
            this.allInvTf.x = ((this.noneInvTf.x - 6) - int(this.allInvTf.width));
        }

        private function multiOn():Boolean
        {
            var _local_1:Object = ((this.rootClass != null) ? this.rootClass.litePreference.data.dOptions : null);
            return ((!(_local_1 == null)) && (_local_1.bankMulti == true));
        }

        private function onMultiClick(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.rootClass.litePreference.data;
            if (_local_2.dOptions == null)
            {
                _local_2.dOptions = {};
            };
            _local_2.dOptions.bankMulti = (!(this.multiOn()));
            try
            {
                this.rootClass.litePreference.flush();
            }
            catch(err:Error)
            {
            };
            this.layoutChips();
        }

        private function buildCenterControls():void
        {
            this.depositBtn = new Sprite();
            this.depositBtn.x = BTN_X;
            this.depositBtn.y = TRANSFER_Y;
            this.depositBtn.mouseChildren = false;
            this.depositLabel = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            this.depositBtn.addChild(this.depositLabel);
            this.depositBtn.addEventListener(MouseEvent.CLICK, this.onDepositClick, false, 0, true);
            addChild(this.depositBtn);
            this.withdrawBtn = new Sprite();
            this.withdrawBtn.x = ((BTN_X + HALF_BTN_W) + BTN_GAP);
            this.withdrawBtn.y = TRANSFER_Y;
            this.withdrawBtn.mouseChildren = false;
            this.withdrawLabel = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            this.withdrawBtn.addChild(this.withdrawLabel);
            this.withdrawBtn.addEventListener(MouseEvent.CLICK, this.onWithdrawClick, false, 0, true);
            addChild(this.withdrawBtn);
            this.swapBtn = new Sprite();
            this.swapBtn.x = BTN_X;
            this.swapBtn.y = SWAP_Y;
            this.swapBtn.mouseChildren = false;
            this.swapLabel = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            this.swapBtn.addChild(this.swapLabel);
            this.swapBtn.addEventListener(MouseEvent.CLICK, this.onSwapClick, false, 0, true);
            addChild(this.swapBtn);
            this.hintTf = LPFElementInvAQRow.makeTF(11, 0x888888);
            addChild(this.hintTf);
            this.centerLinkTf = LPFElementInvAQRow.makeTF(11, 0xE0B300, true);
            this.centerLinkTf.mouseEnabled = false;
            this.centerLinkTf.visible = false;
            this.centerLinkTf.addEventListener(MouseEvent.CLICK, this.onCenterLinkClick, false, 0, true);
            addChild(this.centerLinkTf);
            this.updateCenterButtons();
            this.drawCenterLine();
        }

        private function drawCenterButton(_arg_1:Sprite, _arg_2:TextField, _arg_3:Boolean, _arg_4:Number, _arg_5:Number):void
        {
            var _local_6:Graphics = _arg_1.graphics;
            _local_6.clear();
            mtx.createGradientBox(_arg_4, _arg_5, (Math.PI / 2), 0, 0);
            _local_6.lineStyle(2, ((_arg_3) ? 13145646 : 0x555555), 1, true);
            _local_6.beginGradientFill(GradientType.LINEAR, ((_arg_3) ? [11740702, 7212811] : [0x3A3A3A, 0x222222]), [1, 1], [0, 0xFF], mtx);
            _local_6.drawRoundRect(0, 0, _arg_4, _arg_5, 16, 16);
            _local_6.endFill();
            _arg_2.textColor = ((_arg_3) ? 0xFFFFFF : 0x888888);
            _arg_2.x = Math.round(((_arg_4 - _arg_2.width) / 2));
            _arg_2.y = Math.round(((_arg_5 - _arg_2.height) / 2));
            _arg_1.buttonMode = _arg_3;
            _arg_1.mouseEnabled = _arg_3;
        }

        private function updateCenterButtons():void
        {
            var _local_1:Boolean = (((!(this.batchRunning)) && (!(this.swapPending))) && (this.selBankCount > 0));
            var _local_2:Boolean = (((!(this.batchRunning)) && (!(this.swapPending))) && (this.selInvCount > 0));
            var _local_3:Boolean = ((((!(this.batchRunning)) && (!(this.swapPending))) && (this.selBankCount == 1)) && (this.selInvCount == 1));
            this.withdrawLabel.text = ((this.selBankCount > 0) ? (("Withdraw " + this.selBankCount) + " →") : "Withdraw →");
            this.depositLabel.text = ((this.selInvCount > 0) ? ("← Deposit " + this.selInvCount) : "← Deposit");
            this.swapLabel.text = "⇄ Swap";
            this.swapLabel.setTextFormat(MailArt.sym(), 0, 1);
            this.drawCenterButton(this.depositBtn, this.depositLabel, _local_2, HALF_BTN_W, BTN_H);
            this.drawCenterButton(this.withdrawBtn, this.withdrawLabel, _local_1, HALF_BTN_W, BTN_H);
            this.drawCenterButton(this.swapBtn, this.swapLabel, _local_3, BTN_W, BTN_H);
        }

        private function setCenterLine(_arg_1:String, _arg_2:String):void
        {
            this.hintTf.text = _arg_1;
            this.hintTf.textColor = 0x888888;
            if (_arg_2.length > 0)
            {
                this.centerLinkTf.text = _arg_2;
                this.centerLinkTf.textColor = 0xE0B300;
                this.centerLinkTf.visible = true;
                this.centerLinkTf.mouseEnabled = true;
            }
            else
            {
                this.centerLinkTf.text = "";
                this.centerLinkTf.visible = false;
                this.centerLinkTf.mouseEnabled = false;
            };
            var _local_3:Number = (((_arg_1.length > 0) && (_arg_2.length > 0)) ? 4 : 0);
            var _local_4:Number = ((this.hintTf.width + _local_3) + this.centerLinkTf.width);
            var _local_5:Number = Math.round(((BTN_X + (BTN_W / 2)) - (_local_4 / 2)));
            this.hintTf.x = _local_5;
            this.hintTf.y = HINT_Y;
            this.centerLinkTf.x = ((_local_5 + this.hintTf.width) + _local_3);
            this.centerLinkTf.y = HINT_Y;
        }

        private function drawCenterLine():void
        {
            if (this.batchRunning)
            {
                this.setCenterLine((((((this.batchVerb + " ") + this.batchMovedCount) + " / ") + this.batchTotal) + "…"), "Cancel");
                return;
            };
            if (this.swapPending)
            {
                this.setCenterLine("Swapping…", "");
                return;
            };
            if (this.resultMessage != null)
            {
                this.setCenterLine(this.resultMessage, "");
                return;
            };
            this.setCenterLine("Click to select · Shift+click for a range", "");
        }

        private function onCenterLinkClick(_arg_1:MouseEvent):void
        {
            if (this.batchRunning)
            {
                this.batchCancelled = true;
            };
        }

        public function serverWarning(_arg_1:String):Boolean
        {
            if (((!(_arg_1 == "Inventory Bag Full")) && (!(_arg_1 == "Misc inventory is full!"))))
            {
                return (false);
            };
            if (((!((this.batchRunning) && (this.batchDirection == "withdraw"))) && (!(this.swapPending))))
            {
                return (false);
            };
            return (this.serverFailed(_arg_1, 0));
        }

        public function serverFailed(_arg_1:String, _arg_2:int=0):Boolean
        {
            if (this.closed)
            {
                return (false);
            };
            if ((((this.batchRunning) && (_arg_2 > 0)) && (!(_arg_2 == this.batchInFlightId))))
            {
                return (true);
            };
            if (((this.batchRunning) && (this.batchWaitingResponse)))
            {
                this.recordSkip((((!(_arg_1 == null)) && (!(_arg_1 == ""))) ? _arg_1 : "failed"));
                this.advanceBatchFromResponse();
                this.drawCenterLine();
                return (true);
            };
            if (this.swapPending)
            {
                this.stopSwapTimer();
                this.hideBusy();
                this.swapPending = false;
                this.resultMessage = (((!(_arg_1 == null)) && (!(_arg_1 == ""))) ? _arg_1 : "Swap failed");
                this.afterSelectionChange();
                this.startStatusTimer();
                return (true);
            };
            return (false);
        }

        private function showBusy(_arg_1:String, _arg_2:Boolean):void
        {
            var _local_3:int;
            var _local_4:int;
            if (((this.rootClass == null) || (this.rootClass.ui == null)))
            {
                return;
            };
            if (this.busy == null)
            {
                this.busy = new Sprite();
                this.busy.graphics.beginFill(0, 0.5);
                this.busy.graphics.drawRect(0, 0, 960, 550);
                this.busy.graphics.endFill();
                _local_3 = 330;
                _local_4 = 205;
                this.busy.graphics.lineStyle(1, 10254908, 1, true);
                this.busy.graphics.beginFill(0x151515, 0.95);
                this.busy.graphics.drawRoundRect(_local_3, _local_4, 300, 130, 12, 12);
                this.busy.graphics.endFill();
                this.busyTitle = LPFElementInvAQRow.makeTF(15, 0xFFFFFF, true);
                this.busyTitle.x = (_local_3 + 16);
                this.busyTitle.y = (_local_4 + 14);
                this.busy.addChild(this.busyTitle);
                this.busyInfo = LPFElementInvAQRow.makeTF(12, 0xCCCCCC, false);
                this.busyInfo.x = (_local_3 + 16);
                this.busyInfo.y = (_local_4 + 40);
                this.busy.addChild(this.busyInfo);
                this.busyBar = new Shape();
                this.busyBar.x = (_local_3 + 16);
                this.busyBar.y = (_local_4 + 64);
                this.busy.addChild(this.busyBar);
                this.busyCancel = new Sprite();
                this.busyCancel.graphics.lineStyle(1, 0xBBBBBB, 1, true);
                this.busyCancel.graphics.beginFill(7999504);
                this.busyCancel.graphics.drawRoundRect(0, 0, 90, 26, 8, 8);
                this.busyCancel.graphics.endFill();
                this.busyCancelTF = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
                this.busyCancel.addChild(this.busyCancelTF);
                this.busyCancel.x = (_local_3 + 105);
                this.busyCancel.y = (_local_4 + 90);
                this.busyCancel.buttonMode = true;
                this.busyCancel.mouseChildren = false;
                this.busyCancel.addEventListener(MouseEvent.CLICK, this.onBusyCancel, false, 0, true);
                this.busy.addChild(this.busyCancel);
            };
            this.busyTitle.text = _arg_1;
            this.busyCancelTF.text = "Cancel";
            this.busyCancelTF.x = Math.round(((90 - this.busyCancelTF.width) / 2));
            this.busyCancelTF.y = Math.round(((26 - this.busyCancelTF.height) / 2));
            this.busyCancel.visible = _arg_2;
            this.busyCancel.mouseEnabled = true;
            this.rootClass.ui.addChild(this.busy);
            this.updateBusy();
        }

        private function updateBusy():void
        {
            var _local_5:int;
            if (((this.busy == null) || (this.busy.parent == null)))
            {
                return;
            };
            var _local_1:Graphics = this.busyBar.graphics;
            _local_1.clear();
            _local_1.beginFill(0x333333);
            _local_1.drawRoundRect(0, 0, 268, 8, 6, 6);
            _local_1.endFill();
            if (!this.batchRunning)
            {
                this.busyInfo.text = "Please wait…";
                return;
            };
            var _local_2:int = (this.batchMovedCount + this.batchSkippedCount);
            var _local_3:String = ((_local_2 + " / ") + this.batchTotal);
            if (((_local_2 > 0) && (_local_2 < this.batchTotal)))
            {
                _local_5 = int(Math.ceil(((((getTimer() - this.batchStartTime) / _local_2) * (this.batchTotal - _local_2)) / 1000)));
                _local_3 = (_local_3 + (("  ·  about " + ((_local_5 >= 60) ? (((int((_local_5 / 60)) + "m ") + (_local_5 % 60)) + "s") : (_local_5 + "s"))) + " left"));
            };
            if (this.batchCancelled)
            {
                _local_3 = (_local_3 + "  ·  stopping…");
            };
            this.busyInfo.text = _local_3;
            var _local_4:int = ((this.batchTotal > 0) ? int(Math.round(((268 * _local_2) / this.batchTotal))) : 0);
            if (_local_4 > 0)
            {
                _local_1.beginFill(12597547);
                _local_1.drawRoundRect(0, 0, Math.max(8, _local_4), 8, 6, 6);
                _local_1.endFill();
            };
        }

        private function hideBusy():void
        {
            if (((!(this.busy == null)) && (!(this.busy.parent == null))))
            {
                this.busy.parent.removeChild(this.busy);
            };
        }

        private function onBusyCancel(_arg_1:MouseEvent):void
        {
            if (((!(this.batchRunning)) || (this.batchCancelled)))
            {
                return;
            };
            this.batchCancelled = true;
            if (this.batchTimer == null)
            {
                this.finishBatch();
                return;
            };
            this.busyCancelTF.text = "Stopping…";
            this.busyCancelTF.x = Math.round(((90 - this.busyCancelTF.width) / 2));
            this.busyCancel.mouseEnabled = false;
            this.updateBusy();
        }

        private function onSwapClick(_arg_1:MouseEvent):void
        {
            if ((((((this.batchRunning) || (this.swapPending)) || (!(this.selBankCount == 1))) || (!(this.selInvCount == 1))) || (this.rootClass == null)))
            {
                return;
            };
            var _local_2:Object = this.soleSelected(this.selBank);
            var _local_3:Object = this.soleSelected(this.selInv);
            if (((_local_2 == null) || (_local_3 == null)))
            {
                return;
            };
            this.swapBankId = int(_local_2.ItemID);
            this.swapInvId = int(_local_3.ItemID);
            this.swapPending = true;
            this.resultMessage = null;
            this.stopStatusTimer();
            this.showBusy("Swapping items…", false);
            this.rootClass.world.sendBankSwapInvRequest(_local_2, _local_3);
            this.clearSide("bank");
            this.clearSide("inv");
            this.startSwapTimer();
        }

        private function startSwapTimer():void
        {
            this.stopSwapTimer();
            this.swapTimer = new Timer(BATCH_TIMEOUT, 1);
            this.swapTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onSwapTimeout);
            this.swapTimer.start();
        }

        private function stopSwapTimer():void
        {
            if (this.swapTimer != null)
            {
                this.swapTimer.stop();
                this.swapTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onSwapTimeout);
                this.swapTimer = null;
            };
        }

        private function onSwapTimeout(_arg_1:TimerEvent):void
        {
            this.stopSwapTimer();
            this.hideBusy();
            this.swapPending = false;
            this.resultMessage = "No response";
            this.afterSelectionChange();
            this.startStatusTimer();
        }

        private function checkSwapConfirmation():void
        {
            if (this.rootClass == null)
            {
                return;
            };
            var _local_1:Boolean = this.idInInventory(this.swapBankId);
            var _local_2:Boolean = this.rootClass.world.bankinfo.isItemInBank(this.swapInvId);
            if (((!(_local_1)) || (!(_local_2))))
            {
                return;
            };
            this.stopSwapTimer();
            this.hideBusy();
            this.swapPending = false;
            this.resultMessage = "Swapped";
            this.afterSelectionChange();
            this.startStatusTimer();
        }

        private function soleSelected(_arg_1:Dictionary):Object
        {
            var _local_2:Object;
            for (_local_2 in _arg_1)
            {
                return (_local_2);
            };
            return (null);
        }

        private function onWithdrawClick(_arg_1:MouseEvent):void
        {
            if ((((this.batchRunning) || (this.swapPending)) || (this.selBankCount == 0)))
            {
                return;
            };
            this.startBatch("withdraw");
        }

        private function onDepositClick(_arg_1:MouseEvent):void
        {
            if ((((this.batchRunning) || (this.swapPending)) || (this.selInvCount == 0)))
            {
                return;
            };
            this.startBatch("deposit");
        }

        private function afterSelectionChange():void
        {
            this.updateHeaders();
            this.updateCenterButtons();
            this.updatePreview();
            this.drawCenterLine();
        }

        private function updatePreview():void
        {
            if (this.rootClass == null)
            {
                return;
            };
            var _local_1:MovieClip = getLayout();
            if ((((_local_1 == null) || (!("previewPanel" in _local_1))) || (_local_1.previewPanel == null)))
            {
                return;
            };
            if (this.selectionOrder.length > 0)
            {
                _local_1.previewPanel.Show(this.selectionOrder[(this.selectionOrder.length - 1)]);
            }
            else
            {
                _local_1.previewPanel.Hide();
            };
        }

        private function addToSelection(_arg_1:String, _arg_2:Object):void
        {
            var _local_3:Dictionary = ((_arg_1 == "bank") ? this.selBank : this.selInv);
            if ((_arg_2 in _local_3))
            {
                return;
            };
            _local_3[_arg_2] = true;
            if (_arg_1 == "bank")
            {
                this.selBankCount++;
            }
            else
            {
                this.selInvCount++;
            };
            this.selectionOrder.push(_arg_2);
        }

        private function removeFromSelection(_arg_1:String, _arg_2:Object):void
        {
            var _local_3:Dictionary = ((_arg_1 == "bank") ? this.selBank : this.selInv);
            if (!(_arg_2 in _local_3))
            {
                return;
            };
            delete _local_3[_arg_2];
            if (_arg_1 == "bank")
            {
                this.selBankCount--;
            }
            else
            {
                this.selInvCount--;
            };
            var _local_4:int = this.selectionOrder.indexOf(_arg_2);
            if (_local_4 > -1)
            {
                this.selectionOrder.splice(_local_4, 1);
            };
        }

        private function moveToEndOfOrder(_arg_1:Object):void
        {
            var _local_2:int = this.selectionOrder.indexOf(_arg_1);
            if (_local_2 > -1)
            {
                this.selectionOrder.splice(_local_2, 1);
            };
            this.selectionOrder.push(_arg_1);
        }

        private function clearSide(_arg_1:String):void
        {
            if (this.batchRunning)
            {
                return;
            };
            this.dropSide(_arg_1);
            if (_arg_1 == "bank")
            {
                this.bankList.refreshHighlight();
            }
            else
            {
                this.invList.refreshHighlight();
            };
            this.afterSelectionChange();
        }

        private function dropSide(_arg_1:String):void
        {
            var _local_4:Object;
            var _local_5:Array;
            var _local_6:Object;
            var _local_2:Dictionary = ((_arg_1 == "bank") ? this.selBank : this.selInv);
            var _local_3:Array = [];
            for each (_local_4 in this.selectionOrder)
            {
                if (!(_local_4 in _local_2))
                {
                    _local_3.push(_local_4);
                };
            };
            this.selectionOrder = _local_3;
            _local_5 = [];
            for (_local_6 in _local_2)
            {
                _local_5.push(_local_6);
            };
            for each (_local_6 in _local_5)
            {
                delete _local_2[_local_6];
            };
            if (_arg_1 == "bank")
            {
                this.selBankCount = 0;
                this.anchorBank = -1;
            }
            else
            {
                this.selInvCount = 0;
                this.anchorInv = -1;
            };
        }

        private function selectAll(_arg_1:String):void
        {
            var _local_3:Object;
            if (this.batchRunning)
            {
                return;
            };
            var _local_2:Array = ((_arg_1 == "bank") ? this.bankView : this.invView);
            for each (_local_3 in _local_2)
            {
                this.addToSelection(_arg_1, _local_3);
            };
            if (_arg_1 == "bank")
            {
                this.bankList.refreshHighlight();
            }
            else
            {
                this.invList.refreshHighlight();
            };
            this.afterSelectionChange();
        }

        private function onAllBankClick(_arg_1:MouseEvent):void
        {
            this.selectAll("bank");
        }

        private function onNoneBankClick(_arg_1:MouseEvent):void
        {
            this.clearSide("bank");
        }

        private function onAllInvClick(_arg_1:MouseEvent):void
        {
            this.selectAll("inv");
        }

        private function onNoneInvClick(_arg_1:MouseEvent):void
        {
            this.clearSide("inv");
        }

        private function handleRowClick(_arg_1:String, _arg_2:Object, _arg_3:int, _arg_4:Boolean):void
        {
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:Boolean;
            if (((this.batchRunning) || (_arg_2 == null)))
            {
                return;
            };
            var _local_5:Dictionary = ((_arg_1 == "bank") ? this.selBank : this.selInv);
            var _local_6:Array = ((_arg_1 == "bank") ? this.bankView : this.invView);
            var _local_7:int = ((_arg_1 == "bank") ? this.anchorBank : this.anchorInv);
            if (((((_arg_4) && (_local_7 > -1)) && (_local_7 < _local_6.length)) && (_arg_3 > -1)))
            {
                _local_8 = ((_local_7 < _arg_3) ? _local_7 : _arg_3);
                _local_9 = ((_local_7 < _arg_3) ? _arg_3 : _local_7);
                _local_10 = _local_8;
                while (_local_10 <= _local_9)
                {
                    this.addToSelection(_arg_1, _local_6[_local_10]);
                    _local_10++;
                };
                this.moveToEndOfOrder(_arg_2);
            }
            else
            {
                if (!this.multiOn())
                {
                    _local_11 = ((_arg_2 in _local_5) && (((_arg_1 == "bank") ? this.selBankCount : this.selInvCount) == 1));
                    this.dropSide(_arg_1);
                    if (!_local_11)
                    {
                        this.addToSelection(_arg_1, _arg_2);
                    };
                }
                else
                {
                    if ((_arg_2 in _local_5))
                    {
                        this.removeFromSelection(_arg_1, _arg_2);
                    }
                    else
                    {
                        this.addToSelection(_arg_1, _arg_2);
                    };
                };
            };
            if (_arg_1 == "bank")
            {
                this.anchorBank = _arg_3;
            }
            else
            {
                this.anchorInv = _arg_3;
            };
            if (_arg_1 == "bank")
            {
                this.bankList.refreshHighlight();
            }
            else
            {
                this.invList.refreshHighlight();
            };
            this.afterSelectionChange();
        }

        private function onBankRowClick(_arg_1:Object, _arg_2:int, _arg_3:Boolean):void
        {
            this.handleRowClick("bank", _arg_1, _arg_2, _arg_3);
        }

        private function onInvRowClick(_arg_1:Object, _arg_2:int, _arg_3:Boolean):void
        {
            this.handleRowClick("inv", _arg_1, _arg_2, _arg_3);
        }

        private function isInvEquipped(_arg_1:Object):Boolean
        {
            return ((!(_arg_1 == null)) && ((int(_arg_1.bEquip) == 1) || (int(_arg_1.bWear) == 1)));
        }

        private function setControlsEnabled(_arg_1:Boolean):void
        {
            if (this.bankList != null)
            {
                this.bankList.clicksEnabled = _arg_1;
            };
            if (this.invList != null)
            {
                this.invList.clicksEnabled = _arg_1;
            };
        }

        private function recordSkip(_arg_1:String):void
        {
            this.batchSkippedCount++;
            this.batchSkipReasons[_arg_1] = (((this.batchSkipReasons[_arg_1] != null) ? int(this.batchSkipReasons[_arg_1]) : 0) + 1);
        }

        private function buildSkipReasonText():String
        {
            var _local_2:String;
            var _local_1:Array = [];
            for (_local_2 in this.batchSkipReasons)
            {
                _local_1.push(_local_2);
            };
            return (_local_1.join(", "));
        }

        private function buildBatchOrder(_arg_1:Dictionary, _arg_2:Array, _arg_3:Array):Array
        {
            var _local_6:Object;
            var _local_4:Array = [];
            var _local_5:Dictionary = new Dictionary(false);
            for each (_local_6 in _arg_2)
            {
                if ((_local_6 in _arg_1))
                {
                    _local_4.push(_local_6);
                    _local_5[_local_6] = true;
                };
            };
            for each (_local_6 in _arg_3)
            {
                if (((_local_6 in _arg_1) && (!(_local_6 in _local_5))))
                {
                    _local_4.push(_local_6);
                };
            };
            return (_local_4);
        }

        private function prepareWithdrawQueue(_arg_1:Array):Array
        {
            var _local_6:Object;
            var _local_7:int;
            var _local_8:int;
            var _local_9:int;
            var _local_10:Array;
            var _local_11:Object;
            var _local_2:Object = this.rootClass.world.myAvatar;
            var _local_3:Object = this.getObjData();
            var _local_4:Array = ((_local_2.houseitems != null) ? _local_2.houseitems : []);
            var _local_5:Object = {};
            for each (_local_6 in _local_2.items)
            {
                if (_local_6 != null)
                {
                    _local_5[int(_local_6.ItemID)] = true;
                };
            };
            for each (_local_6 in _local_4)
            {
                if (_local_6 != null)
                {
                    _local_5[int(_local_6.ItemID)] = true;
                };
            };
            _local_7 = (int(_local_3.iBagSlots) - InvCat.countBag(_local_2.items));
            _local_8 = (int(_local_3.iBagSlots) - InvCat.countMisc(_local_2.items));
            _local_9 = (int(_local_3.iHouseSlots) - _local_4.length);
            _local_10 = [];
            for each (_local_11 in _arg_1)
            {
                if (_local_5[int(_local_11.ItemID)])
                {
                    this.recordSkip("already in inventory");
                }
                else
                {
                    if (InvCat.isHouse(_local_11))
                    {
                        if (_local_9 <= 0)
                        {
                            this.recordSkip("house full");
                            continue;
                        };
                        _local_9--;
                    }
                    else
                    {
                        if (InvCat.isMisc(_local_11))
                        {
                            if (_local_8 <= 0)
                            {
                                this.recordSkip("misc full");
                                continue;
                            };
                            _local_8--;
                        }
                        else
                        {
                            if (InvCat.isBag(_local_11))
                            {
                                if (_local_7 <= 0)
                                {
                                    this.recordSkip("bag full");
                                    continue;
                                };
                                _local_7--;
                            };
                        };
                    };
                    _local_10.push(_local_11);
                };
            };
            return (_local_10);
        }

        private function prepareDepositQueue(_arg_1:Array):Array
        {
            var _local_6:Object;
            var _local_2:Object = this.rootClass.world.myAvatar;
            var _local_3:Object = this.getObjData();
            var _local_4:int = (int(_local_3.iBankSlots) - int(_local_2.iBankCount));
            var _local_5:Array = [];
            for each (_local_6 in _arg_1)
            {
                if (int(_local_6.bEquip) == 1)
                {
                    this.recordSkip("equipped");
                }
                else
                {
                    if (int(_local_6.bCoins) != 1)
                    {
                        if (_local_4 <= 0)
                        {
                            this.recordSkip("bank full");
                            continue;
                        };
                        _local_4--;
                    };
                    _local_5.push(_local_6);
                };
            };
            return (_local_5);
        }

        private function startBatch(_arg_1:String):void
        {
            if ((((this.batchRunning) || (this.swapPending)) || (this.rootClass == null)))
            {
                return;
            };
            this.flushRebuild();
            var _local_2:Dictionary = ((_arg_1 == "withdraw") ? this.selBank : this.selInv);
            var _local_3:Array = ((_arg_1 == "withdraw") ? this.bankView : this.invView);
            var _local_4:Array = ((_arg_1 == "withdraw") ? this.bankMaster : this.invMaster);
            var _local_5:Array = this.buildBatchOrder(_local_2, _local_3, _local_4);
            if (_local_5.length == 0)
            {
                return;
            };
            this.resultMessage = null;
            this.stopStatusTimer();
            this.batchSkippedCount = 0;
            this.batchSkipReasons = {};
            this.batchTimedOut = new Dictionary();
            this.batchMovedCount = 0;
            this.batchDirection = _arg_1;
            this.batchVerb = ((_arg_1 == "withdraw") ? "Withdrawing" : "Depositing");
            this.batchQueue = ((_arg_1 == "withdraw") ? this.prepareWithdrawQueue(_local_5) : this.prepareDepositQueue(_local_5));
            this.batchTotal = this.batchQueue.length;
            this.batchCancelled = false;
            this.batchWaitingResponse = false;
            this.batchLastSendTime = 0;
            if (this.batchTotal == 0)
            {
                this.setControlsEnabled(true);
                this.afterSelectionChange();
                this.showResult();
                return;
            };
            this.batchRunning = true;
            this.batchStartTime = getTimer();
            this.setControlsEnabled(false);
            this.afterSelectionChange();
            this.showBusy((this.batchVerb + " items…"), true);
            this.sendNextBatchItem();
        }

        private function sendNextBatchItem():void
        {
            if (((this.batchCancelled) || (this.batchQueue.length == 0)))
            {
                this.finishBatch();
                return;
            };
            var _local_1:int = getTimer();
            var _local_2:int = (_local_1 - this.batchLastSendTime);
            if (((this.batchLastSendTime > 0) && (_local_2 < BATCH_MIN_GAP)))
            {
                this.stopBatchTimer();
                this.batchTimer = new Timer((BATCH_MIN_GAP - _local_2), 1);
                this.batchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onBatchGapTimer);
                this.batchTimer.start();
                return;
            };
            this.doSendBatchItem();
        }

        private function onBatchGapTimer(_arg_1:TimerEvent):void
        {
            this.stopBatchTimer();
            this.sendNextBatchItem();
        }

        private function doSendBatchItem():void
        {
            if (this.closed)
            {
                return;
            };
            if (((this.rootClass == null) || (this.rootClass.world == null)))
            {
                this.finishBatch();
                return;
            };
            var _local_1:Object = this.batchQueue.shift();
            this.batchLastSendTime = getTimer();
            this.batchInFlightItem = _local_1;
            this.batchInFlightId = int(_local_1.ItemID);
            this.batchWaitingResponse = true;
            this.stopBatchTimer();
            this.batchTimer = new Timer(BATCH_TIMEOUT, 1);
            this.batchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onBatchResponseTimeout);
            this.batchTimer.start();
            if (this.batchDirection == "withdraw")
            {
                this.rootClass.world.sendBankToInvRequest(_local_1);
            }
            else
            {
                this.rootClass.world.sendBankFromInvRequest(_local_1);
            };
            this.drawCenterLine();
            this.updateBusy();
            this.drawFooterSlots();
        }

        private function idInInventory(_arg_1:int):Boolean
        {
            var _local_5:Object;
            var _local_2:Object = this.rootClass.world.myAvatar;
            var _local_3:Array = ((_local_2.items != null) ? _local_2.items : []);
            var _local_4:Array = ((_local_2.houseitems != null) ? _local_2.houseitems : []);
            for each (_local_5 in _local_3)
            {
                if (((!(_local_5 == null)) && (int(_local_5.ItemID) == _arg_1)))
                {
                    return (true);
                };
            };
            for each (_local_5 in _local_4)
            {
                if (((!(_local_5 == null)) && (int(_local_5.ItemID) == _arg_1)))
                {
                    return (true);
                };
            };
            return (false);
        }

        private function isBatchItemMoved(_arg_1:int):Boolean
        {
            var _local_2:Boolean = this.rootClass.world.bankinfo.isItemInBank(_arg_1);
            var _local_3:Boolean = this.idInInventory(_arg_1);
            return ((this.batchDirection == "withdraw") ? ((!(_local_2)) && (_local_3)) : ((!(_local_3)) && (_local_2)));
        }

        private function checkBatchConfirmation():void
        {
            this.checkLateMoves();
            if (!this.isBatchItemMoved(this.batchInFlightId))
            {
                return;
            };
            this.batchMovedCount++;
            this.advanceBatchFromResponse();
        }

        private function checkLateMoves():void
        {
            var _local_1:Object;
            var _local_3:int;
            var _local_2:Array;
            for (_local_1 in this.batchTimedOut)
            {
                if (this.isBatchItemMoved(int(_local_1)))
                {
                    if (_local_2 == null)
                    {
                        _local_2 = [];
                    };
                    _local_2.push(_local_1);
                };
            };
            if (_local_2 == null)
            {
                return;
            };
            for each (_local_1 in _local_2)
            {
                delete this.batchTimedOut[_local_1];
                this.batchMovedCount++;
                if (this.batchSkippedCount > 0)
                {
                    this.batchSkippedCount--;
                };
                _local_3 = (int(this.batchSkipReasons["no response"]) - 1);
                if (_local_3 > 0)
                {
                    this.batchSkipReasons["no response"] = _local_3;
                }
                else
                {
                    delete this.batchSkipReasons["no response"];
                };
            };
        }

        private function onBatchResponseTimeout(_arg_1:TimerEvent):void
        {
            this.stopBatchTimer();
            this.batchWaitingResponse = false;
            this.batchTimedOut[this.batchInFlightId] = true;
            this.recordSkip("no response");
            this.sendNextBatchItem();
        }

        private function advanceBatchFromResponse():void
        {
            this.batchWaitingResponse = false;
            this.stopBatchTimer();
            this.updateBusy();
            this.sendNextBatchItem();
        }

        private function stopBatchTimer():void
        {
            if (this.batchTimer != null)
            {
                this.batchTimer.stop();
                this.batchTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onBatchGapTimer);
                this.batchTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onBatchResponseTimeout);
                this.batchTimer = null;
            };
        }

        private function finishBatch():void
        {
            this.hideBusy();
            this.stopBatchTimer();
            if (((!(this.rootClass == null)) && (!(this.rootClass.world == null))))
            {
                this.checkLateMoves();
            };
            this.batchRunning = false;
            this.flushRebuild();
            this.batchWaitingResponse = false;
            this.batchInFlightItem = null;
            this.batchInFlightId = 0;
            this.setControlsEnabled(true);
            this.afterSelectionChange();
            this.showResult();
        }

        private function showResult():void
        {
            var _local_1:String = ("Moved " + this.batchMovedCount);
            if (this.batchSkippedCount > 0)
            {
                _local_1 = (_local_1 + (((" · " + this.batchSkippedCount) + " skipped: ") + this.buildSkipReasonText()));
            };
            this.resultMessage = _local_1;
            this.drawCenterLine();
            this.startStatusTimer();
        }

        private function startStatusTimer():void
        {
            this.stopStatusTimer();
            this.statusTimer = new Timer(RESULT_MS, 1);
            this.statusTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onStatusTimerComplete);
            this.statusTimer.start();
        }

        private function stopStatusTimer():void
        {
            if (this.statusTimer != null)
            {
                this.statusTimer.stop();
                this.statusTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onStatusTimerComplete);
                this.statusTimer = null;
            };
        }

        private function onStatusTimerComplete(_arg_1:TimerEvent):void
        {
            this.stopStatusTimer();
            this.resultMessage = null;
            this.drawCenterLine();
        }

        private function buildPlusBtn():Sprite
        {
            var _local_1:Sprite = new Sprite();
            var _local_2:Graphics = _local_1.graphics;
            _local_2.lineStyle(1, 0xBBBBBB, 1, true);
            _local_2.beginFill(0x2A2A2A);
            _local_2.drawCircle(10, 10, 10);
            _local_2.endFill();
            var _local_3:TextField = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            _local_3.text = "+";
            _local_3.x = Math.round(((CIRCLE_D - _local_3.width) / 2));
            _local_3.y = Math.round(((CIRCLE_D - _local_3.height) / 2));
            _local_1.addChild(_local_3);
            _local_1.buttonMode = true;
            _local_1.mouseChildren = false;
            _local_1.addEventListener(MouseEvent.CLICK, this.onPlusClick, false, 0, true);
            addChild(_local_1);
            return (_local_1);
        }

        private function buildFooter():void
        {
            var g:Graphics;
            var tf:TextField;
            this.tfBankSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfBankSlots);
            this.bankPlusBtn = this.buildPlusBtn();
            this.goldPill = new Sprite();
            this.goldPill.x = CENTER_X;
            this.goldPill.y = PILL_Y;
            rrectRow(this.goldPill.graphics, 0, 0, PILL_W, PILL_H, 13, 0x3A3A3A);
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
            this.acPill.x = ((CENTER_X + CENTER_W) - PILL_W);
            this.acPill.y = PILL_Y;
            rrectRow(this.acPill.graphics, 0, 0, PILL_W, PILL_H, 13, 0x3A3A3A);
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
            this.helpBtn = new Sprite();
            this.helpBtn.x = (((this.acPill.x + PILL_W) - CIRCLE_D) - 3);
            this.helpBtn.y = (PILL_Y + Math.round(((PILL_H - CIRCLE_D) / 2)));
            g = this.helpBtn.graphics;
            g.lineStyle(1, 0xBBBBBB, 1, true);
            g.beginFill(0x2A2A2A);
            g.drawCircle(10, 10, 10);
            g.endFill();
            tf = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            tf.text = "?";
            tf.x = Math.round(((CIRCLE_D - tf.width) / 2));
            tf.y = Math.round(((CIRCLE_D - tf.height) / 2));
            this.helpBtn.addChild(tf);
            this.helpBtn.buttonMode = true;
            this.helpBtn.mouseChildren = false;
            this.helpBtn.addEventListener(MouseEvent.CLICK, this.onHelpClick, false, 0, true);
            addChild(this.helpBtn);
            this.plusBtn = this.buildPlusBtn();
            this.tfItemSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfItemSlots);
            this.tfMiscSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            this.tfSlotSep = LPFListFooter.makeSeparator();
            addChild(this.tfSlotSep);
            addChild(this.tfMiscSlots);
        }

        private function getObjData():Object
        {
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return (null);
            };
            return (this.rootClass.world.myAvatar.objData);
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
            _arg_3.y = Math.round(((PILL_H - _arg_3.height) / 2));
        }

        private function drawPills():void
        {
            var _local_1:Object = this.getObjData();
            if (_local_1 == null)
            {
                return;
            };
            LPFElementInvAQRow.setRuns(this.tfGold, this.rootClass.strNumWithCommas(int(_local_1.intGold)), this.fmtWhiteB12, "g", this.fmtGoldB12);
            this.positionPillContent(this.goldIcon, this.goldCR, this.tfGold, PILL_W);
            this.tfCoins.text = this.rootClass.strNumWithCommas(int(_local_1.intCoins));
            this.positionPillContent(this.coinsIcon, this.coinsCR, this.tfCoins, ((PILL_W - CIRCLE_D) - 4));
        }

        private function layoutSpaceRow(_arg_1:Sprite, _arg_2:Boolean, _arg_3:TextField, _arg_4:int, _arg_5:int, _arg_6:int):void
        {
            _arg_1.visible = _arg_2;
            _arg_1.y = (_arg_6 - 3);
            var _local_7:Number = 8;
            var _local_8:Number = ((_arg_2) ? (CIRCLE_D + _local_7) : 0);
            var _local_9:Number = (_local_8 + _arg_3.width);
            var _local_10:Number = Math.round((_arg_4 + ((_arg_5 - _local_9) / 2)));
            if (_arg_2)
            {
                _arg_1.x = _local_10;
                _arg_3.x = ((_local_10 + CIRCLE_D) + _local_7);
            }
            else
            {
                _arg_3.x = _local_10;
            };
            _arg_3.y = Math.round((_arg_1.y + ((CIRCLE_D - _arg_3.height) / 2)));
        }

        private function drawFooterSlots():void
        {
            var _local_6:int;
            var _local_7:int;
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:int;
            var _local_1:Object = this.getObjData();
            if (((((_local_1 == null) || (this.rootClass == null)) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return;
            };
            var _local_2:Object = this.rootClass.world.myAvatar;
            var _local_3:int = int(_local_2.iBankCount);
            var _local_4:int = int(_local_1.iBankSlots);
            LPFElementInvAQRow.setRuns(this.tfBankSlots, ((_local_3 + " / ") + _local_4), ((_local_3 >= _local_4) ? this.fmtSlotRed : this.fmtSlotNum), " Bank spaces", this.fmtSlotLabel);
            this.layoutSpaceRow(this.bankPlusBtn, true, this.tfBankSlots, BANK_LIST_X, BANK_LIST_W, SPACE_LABEL_Y1);
            var _local_5:* = (HOUSE_FILTER_KEYS.indexOf(TABS[this.tabIdx].k) > -1);
            if (_local_5)
            {
                _local_6 = ((_local_2.houseitems != null) ? _local_2.houseitems.length : 0);
                _local_7 = int(_local_1.iHouseSlots);
                LPFElementInvAQRow.setRuns(this.tfItemSlots, ((_local_6 + " / ") + _local_7), ((_local_6 >= _local_7) ? this.fmtSlotRed : this.fmtSlotNum), " House spaces", this.fmtSlotLabel);
                this.tfMiscSlots.visible = false;
                LPFListFooter.layoutSlotLine(this.plusBtn, false, this.tfItemSlots, this.tfSlotSep, this.tfMiscSlots, INV_LIST_X, INV_LIST_W, (SPACE_LABEL_Y1 - 3));
            }
            else
            {
                _local_8 = InvCat.countBag(_local_2.items);
                _local_9 = int(_local_1.iBagSlots);
                LPFElementInvAQRow.setRuns(this.tfItemSlots, ((_local_8 + " / ") + _local_9), this.fmtSlotNum, " Item spaces", this.fmtSlotLabel);
                _local_10 = InvCat.countMisc(_local_2.items);
                _local_11 = _local_9;
                LPFElementInvAQRow.setRuns(this.tfMiscSlots, ((_local_10 + " / ") + _local_11), ((_local_10 >= _local_11) ? this.fmtSlotRed : this.fmtSlotNum), " Misc spaces", this.fmtSlotLabel);
                this.tfMiscSlots.visible = true;
                LPFListFooter.layoutSlotLine(this.plusBtn, true, this.tfItemSlots, this.tfSlotSep, this.tfMiscSlots, INV_LIST_X, INV_LIST_W, (SPACE_LABEL_Y1 - 3));
            };
        }

        private function onHelpClick(_arg_1:MouseEvent):void
        {
            update({"eventType":"helpAC"});
        }

        private function onPlusClick(_arg_1:MouseEvent):void
        {
            update({"eventType":"buyBagSlots"});
        }

        private function idKey(_arg_1:*):String
        {
            var _local_2:String = ((_arg_1 == null) ? "" : String(int(_arg_1)));
            while (_local_2.length < 10)
            {
                _local_2 = ("0" + _local_2);
            };
            return (_local_2);
        }

        private function ensureKeys(_arg_1:Array):void
        {
            var _local_2:Object;
            var _local_3:*;
            var _local_4:int;
            var _local_5:String;
            var _local_6:int;
            var _local_7:String;
            ensureSortRank();
            for each (_local_2 in _arg_1)
            {
                if (!((_local_2 == null) || (!(_local_2._aqk == null))))
                {
                    _local_3 = sortRank[_local_2.sType];
                    _local_4 = ((_local_3 == null) ? 99 : int(_local_3));
                    _local_5 = ((_local_4 < 10) ? ("0" + _local_4) : String(_local_4));
                    _local_6 = (9999 - int(_local_2.iLvl));
                    _local_7 = String(_local_6);
                    while (_local_7.length < 4)
                    {
                        _local_7 = ("0" + _local_7);
                    };
                    _local_2._aqn = String(_local_2.sName).toLowerCase();
                    _local_2._aqk = (((((((_local_5 + _local_2._aqn) + "\x01") + _local_7) + "\x01") + this.idKey(_local_2.ItemID)) + "\x01") + this.idKey(_local_2.CharItemID));
                };
            };
        }

        private function pruneSide(_arg_1:String, _arg_2:Dictionary, _arg_3:Array):void
        {
            var _local_5:Object;
            var _local_6:Array;
            var _local_7:Object;
            var _local_4:Dictionary = new Dictionary(false);
            for each (_local_5 in _arg_3)
            {
                _local_4[_local_5] = true;
            };
            _local_6 = [];
            for (_local_7 in _arg_2)
            {
                if (!(_local_7 in _local_4))
                {
                    _local_6.push(_local_7);
                };
            };
            for each (_local_7 in _local_6)
            {
                this.removeFromSelection(_arg_1, _local_7);
            };
        }

        private function countTabs(_arg_1:Array):void
        {
            var _local_4:int;
            var _local_6:Object;
            var _local_7:String;
            var _local_8:Array;
            var _local_9:int;
            var _local_10:Array;
            var _local_2:int = TABS.length;
            var _local_3:Array = [];
            _local_4 = 0;
            while (_local_4 < _local_2)
            {
                _local_3[_local_4] = 0;
                _local_4++;
            };
            var _local_5:* = (FavStore.count > 0);
            for each (_local_6 in _arg_1)
            {
                if (_local_6 != null)
                {
                    _local_3[0]++;
                    _local_7 = String(_local_6.sType);
                    if (_local_7 == "Enhancement")
                    {
                        _local_4 = 1;
                        while (_local_4 < _local_2)
                        {
                            if (((!(TABS[_local_4].k == "fav")) && (itemMatchesTab(_local_6, TABS[_local_4].k))))
                            {
                                _local_3[_local_4]++;
                            };
                            _local_4++;
                        };
                    }
                    else
                    {
                        _local_8 = (this.typeTabs[_local_7] as Array);
                        if (_local_8 == null)
                        {
                            _local_8 = [];
                            _local_4 = 1;
                            while (_local_4 < _local_2)
                            {
                                _local_10 = (FILTER_MAP[TABS[_local_4].k] as Array);
                                if (((!(_local_10 == null)) && (_local_10.indexOf(_local_7) > -1)))
                                {
                                    _local_8.push(_local_4);
                                };
                                _local_4++;
                            };
                            this.typeTabs[_local_7] = _local_8;
                        };
                        _local_9 = _local_8.length;
                        _local_4 = 0;
                        while (_local_4 < _local_9)
                        {
                            _local_3[_local_8[_local_4]]++;
                            _local_4++;
                        };
                    };
                    if (((_local_5) && (FavStore.has(_local_6.ItemID))))
                    {
                        _local_3[9]++;
                    };
                };
            };
            this.tabCounts = _local_3;
        }

        private function rebuildMasters():void
        {
            var _local_5:Object;
            var _local_6:Array;
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return;
            };
            var _local_1:Array = this.rootClass.world.bankinfo.BankArray.concat();
            this.ensureKeys(_local_1);
            _local_1.sortOn("_aqk");
            this.bankMaster = _local_1;
            this.rebuildRarityCounts();
            this.countTabs(_local_1);
            var _local_2:Object = this.rootClass.world.myAvatar;
            var _local_3:Array = ((_local_2.items != null) ? _local_2.items : []);
            var _local_4:Array = [];
            for each (_local_5 in _local_3)
            {
                if (((!(_local_5 == null)) && (!(InvCat.isClass(_local_5)))))
                {
                    _local_4.push(_local_5);
                };
            };
            _local_6 = ((_local_2.houseitems != null) ? _local_2.houseitems : []);
            for each (_local_5 in _local_6)
            {
                if (_local_5 != null)
                {
                    _local_4.push(_local_5);
                };
            };
            this.ensureKeys(_local_4);
            _local_4.sortOn("_aqk");
            this.invMaster = _local_4;
            this.pruneSide("bank", this.selBank, this.bankMaster);
            this.pruneSide("inv", this.selInv, this.invMaster);
        }

        private function filterSide(_arg_1:Array, _arg_2:String, _arg_3:String, _arg_4:Boolean, _arg_5:Array, _arg_6:Boolean, _arg_7:Boolean=false):Array
        {
            var _local_9:int;
            var _local_14:Object;
            var _local_15:int;
            var _local_8:int = TABS.length;
            _local_9 = 0;
            while (_local_9 < _local_8)
            {
                _arg_5[_local_9] = (_local_9 == 0);
                _local_9++;
            };
            var _local_10:int = (_local_8 - 1);
            var _local_11:Array = [];
            var _local_12:Array = ((_arg_7) ? [] : null);
            var _local_13:Array = ((FavStore.count > 0) ? [] : null);
            for each (_local_14 in _arg_1)
            {
                if (_local_14 != null)
                {
                    if (_local_10 > 0)
                    {
                        _local_15 = 1;
                        while (_local_15 < _local_8)
                        {
                            if (((!(_arg_5[_local_15])) && (itemMatchesTab(_local_14, TABS[_local_15].k))))
                            {
                                _arg_5[_local_15] = true;
                                _local_10--;
                            };
                            _local_15++;
                        };
                    };
                    if (((((itemMatchesTab(_local_14, _arg_2)) && (this.chipMatches(_local_14))) && ((!(_arg_6)) || (this.rarityMatches(_local_14)))) && ((!(_arg_4)) || (String(_local_14._aqn).indexOf(_arg_3) > -1))))
                    {
                        if (((!(_local_12 == null)) && (this.isInvEquipped(_local_14))))
                        {
                            _local_12.push(_local_14);
                        }
                        else
                        {
                            if (((!(_local_13 == null)) && (FavStore.has(_local_14.ItemID))))
                            {
                                _local_13.push(_local_14);
                            }
                            else
                            {
                                _local_11.push(_local_14);
                            };
                        };
                    };
                };
            };
            if (((!(_local_13 == null)) && (_local_13.length > 0)))
            {
                _local_11 = _local_13.concat(_local_11);
            };
            if (((!(_local_12 == null)) && (_local_12.length > 0)))
            {
                return (_local_12.concat(_local_11));
            };
            return (_local_11);
        }

        private function rebuildViews(_arg_1:Boolean):void
        {
            var _local_10:int;
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return;
            };
            var _local_2:String = this.searchQ.toLowerCase();
            var _local_3:* = (_local_2.length > 0);
            var _local_4:String = TABS[this.tabIdx].k;
            var _local_5:Array = [];
            var _local_6:Array = [];
            var _local_7:Array = this.filterSide(this.bankMaster, _local_4, _local_2, _local_3, _local_5, true);
            var _local_8:Array = this.filterSide(this.invMaster, _local_4, _local_2, _local_3, _local_6, false, _local_3);
            var _local_9:int = TABS.length;
            var _local_11:Array = [];
            _local_10 = 0;
            while (_local_10 < _local_9)
            {
                _local_11[_local_10] = ((_local_5[_local_10]) || (_local_6[_local_10]));
                _local_10++;
            };
            this.catOn = _local_11;
            if (!this.catOn[this.tabIdx])
            {
                this.tabIdx = 0;
                this.rebuildViews(_arg_1);
                return;
            };
            this.bankView = _local_7;
            this.invView = _local_8;
            this.anchorBank = -1;
            this.anchorInv = -1;
            this.tabRow.refresh(this.tabIdx, this.tabCounts, this.catOn);
            this.updateHeaders();
            var _local_12:String = ((this.bankLoaded) ? ((_local_3) ? (('No results for "' + this.searchQ) + '"') : "No items") : "Loading bank…");
            var _local_13:String = ((_local_3) ? (('No results for "' + this.searchQ) + '"') : "No items");
            this.bankList.setView(this.bankView, _local_12, _arg_1);
            this.invList.setView(this.invView, _local_13, _arg_1);
            this.drawFooterSlots();
        }


    }
}//package 

import flash.display.Sprite;
import flash.utils.Dictionary;
import flash.display.MovieClip;
import flash.display.Shape;
import flash.text.TextField;
import liteAssets.mobile.TouchScroll;
import flash.display.Stage;
import flash.display.Graphics;
import flash.geom.Matrix;
import flash.events.Event;
import flash.events.MouseEvent;
import flash.text.TextFormat;
import flash.display.DisplayObject;
import flash.geom.Rectangle;
import flash.display.*;
import flash.geom.*;
import flash.events.*;
import liteAssets.mobile.*;
import liteAssets.draw.*;
import flash.utils.*;

class BankAQList extends Sprite 
{

    /*private*/ static const POOL_MAX:int = 16;

    public var onItemClick:Function;
    public var isRowEquipped:Function;
    public var selSet:Dictionary;
    public var clicksEnabled:Boolean = true;
    /*private*/ var side:String;
    /*private*/ var rootClass:MovieClip;
    /*private*/ var listW:int;
    /*private*/ var listH:int;
    /*private*/ var rowW:int;
    /*private*/ var view:Array = [];
    /*private*/ var emptyMsg:String = "";
    /*private*/ var hitFill:Shape;
    /*private*/ var listBg:Shape;
    /*private*/ var listBorder:Shape;
    /*private*/ var listHolder:Sprite;
    /*private*/ var sbTrack:Sprite;
    /*private*/ var sbThumb:Sprite;
    /*private*/ var tfEmpty:TextField;
    /*private*/ var activeRows:Object = {};
    /*private*/ var rowPool:Array = [];
    /*private*/ var rowIndexMap:Dictionary = new Dictionary(false);
    /*private*/ var tmpKeys:Array = [];
    /*private*/ var scrollY:int = 0;
    /*private*/ var touchScroll:TouchScroll;
    /*private*/ var thumbH:int = 0;
    /*private*/ var dragOff:Number = 0;
    /*private*/ var dragStage:Stage;
    /*private*/ var wheelStage:Stage;

    public function BankAQList(_arg_1:String):void
    {
        this.side = _arg_1;
        this.hitFill = new Shape();
        this.listBg = new Shape();
        this.listBorder = new Shape();
        this.listHolder = new Sprite();
        this.sbTrack = new Sprite();
        this.sbThumb = new Sprite();
        this.sbTrack.addChild(this.sbThumb);
        this.tfEmpty = LPFElementInvAQRow.makeTF(12, 0x777777);
        this.tfEmpty.visible = false;
        addChild(this.hitFill);
        addChild(this.listBg);
        addChild(this.listHolder);
        addChild(this.listBorder);
        addChild(this.sbTrack);
        addChild(this.tfEmpty);
        this.touchScroll = TouchScroll.attach(this.listHolder, this.touchGetPos, this.touchSetPos, this.touchGetMax);
        addEventListener(Event.ADDED_TO_STAGE, this.onAddedHook, false, 0, true);
        this.sbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
    }

    public function setup(_arg_1:MovieClip, _arg_2:int, _arg_3:int):void
    {
        this.rootClass = _arg_1;
        this.listW = _arg_2;
        this.listH = _arg_3;
        this.rowW = (this.listW - 10);
        var _local_4:Graphics = this.hitFill.graphics;
        _local_4.clear();
        _local_4.beginFill(0, 0);
        _local_4.drawRect(0, 0, this.listW, this.listH);
        _local_4.endFill();
        _local_4 = this.listBg.graphics;
        _local_4.clear();
        _local_4.beginFill(657930);
        _local_4.drawRoundRect(0, 0, this.listW, this.listH, 8, 8);
        _local_4.endFill();
        _local_4 = this.listBorder.graphics;
        _local_4.clear();
        _local_4.lineStyle(1, 0x2A2A2A, 1, true);
        _local_4.drawRoundRect(0, 0, this.listW, this.listH, 8, 8);
        this.sbTrack.x = (this.listW - 10);
        this.sbTrack.y = 2;
        _local_4 = this.sbTrack.graphics;
        _local_4.clear();
        _local_4.beginFill(0x1A1A1A);
        _local_4.drawRoundRect(0, 0, 8, (this.listH - 4), 8, 8);
        _local_4.endFill();
        this.listHolder.scrollRect = new Rectangle(0, 0, (this.listW - 10), this.listH);
    }

    public function setView(_arg_1:Array, _arg_2:String, _arg_3:Boolean):void
    {
        this.view = _arg_1;
        this.emptyMsg = _arg_2;
        if (_arg_3)
        {
            this.scrollY = 0;
        };
        this.updateEmpty();
        this.layoutRows(true);
    }

    public function refreshHighlight():void
    {
        var _local_1:String;
        var _local_2:LPFElementInvAQRow;
        for (_local_1 in this.activeRows)
        {
            _local_2 = this.activeRows[_local_1];
            _local_2.bind(_local_2.item, this.rootClass, ((!(this.selSet == null)) && (_local_2.item in this.selSet)), this.eqOf(_local_2.item));
        };
    }

    /*private*/ function eqOf(_arg_1:Object):Boolean
    {
        return ((this.isRowEquipped != null) ? this.isRowEquipped(_arg_1) : false);
    }

    /*private*/ function updateEmpty():void
    {
        if (this.view.length == 0)
        {
            this.tfEmpty.text = this.emptyMsg;
            this.tfEmpty.x = Math.round(((this.listW - this.tfEmpty.width) / 2));
            this.tfEmpty.y = Math.round(((this.listH - this.tfEmpty.height) / 2));
            this.tfEmpty.visible = true;
        }
        else
        {
            this.tfEmpty.visible = false;
        };
    }

    /*private*/ function acquireRow():LPFElementInvAQRow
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

    /*private*/ function releaseSlot(_arg_1:int):void
    {
        var _local_2:LPFElementInvAQRow = this.activeRows[_arg_1];
        if (_local_2 != null)
        {
            _local_2.setHover(false);
            if (_local_2.parent != null)
            {
                _local_2.parent.removeChild(_local_2);
            };
            if (this.rowPool.length < POOL_MAX)
            {
                this.rowPool.push(_local_2);
            }
            else
            {
                this.destroyRow(_local_2);
            };
        };
        delete this.activeRows[_arg_1];
    }

    /*private*/ function destroyRow(_arg_1:LPFElementInvAQRow):void
    {
        _arg_1.removeEventListener(MouseEvent.CLICK, this.onRowClick);
        _arg_1.removeEventListener(MouseEvent.ROLL_OVER, this.onRowOver);
        _arg_1.removeEventListener(MouseEvent.ROLL_OUT, this.onRowOut);
        delete this.rowIndexMap[_arg_1];
        _arg_1.destroy();
    }

    /*private*/ function layoutRows(_arg_1:Boolean):void
    {
        var _local_9:String;
        var _local_10:int;
        var _local_11:Object;
        var _local_12:LPFElementInvAQRow;
        var _local_2:int = LPFFrameInvAQ.ROW_H;
        var _local_3:int = this.view.length;
        var _local_4:* = ((_local_3 * _local_2) > this.listH);
        var _local_5:int = ((_local_4) ? (this.listW - 12) : (this.listW - 2));
        if (_local_5 != this.rowW)
        {
            this.rowW = _local_5;
            _arg_1 = true;
        };
        var _local_6:int = ((_local_3 * _local_2) - this.listH);
        if (_local_6 < 0)
        {
            _local_6 = 0;
        };
        if (this.scrollY > _local_6)
        {
            this.scrollY = _local_6;
        };
        if (this.scrollY < 0)
        {
            this.scrollY = 0;
        };
        this.listHolder.scrollRect = new Rectangle(0, this.scrollY, ((_local_4) ? (this.listW - 10) : this.listW), this.listH);
        var _local_7:int = int(int((this.scrollY / _local_2)));
        var _local_8:int = int(int((((this.scrollY + this.listH) - 1) / _local_2)));
        if (_local_8 > (_local_3 - 1))
        {
            _local_8 = (_local_3 - 1);
        };
        this.tmpKeys.length = 0;
        for (_local_9 in this.activeRows)
        {
            _local_10 = int(_local_9);
            if (((_local_10 < _local_7) || (_local_10 > _local_8)))
            {
                this.tmpKeys.push(_local_10);
            };
        };
        for each (_local_10 in this.tmpKeys)
        {
            this.releaseSlot(_local_10);
        };
        _local_10 = _local_7;
        while (_local_10 <= _local_8)
        {
            _local_11 = this.view[_local_10];
            _local_12 = this.activeRows[_local_10];
            if (_local_12 == null)
            {
                _local_12 = this.acquireRow();
                this.activeRows[_local_10] = _local_12;
                this.rowIndexMap[_local_12] = _local_10;
                _local_12.rowW = this.rowW;
                _local_12.bind(_local_11, this.rootClass, ((!(this.selSet == null)) && (_local_11 in this.selSet)), this.eqOf(_local_11));
                _local_12.x = 0;
                _local_12.y = (_local_10 * _local_2);
                this.listHolder.addChild(_local_12);
            }
            else
            {
                if (_arg_1)
                {
                    _local_12.rowW = this.rowW;
                    _local_12.bind(_local_11, this.rootClass, ((!(this.selSet == null)) && (_local_11 in this.selSet)), this.eqOf(_local_11));
                };
            };
            _local_10++;
        };
        this.updateScrollbar();
    }

    /*private*/ function updateScrollbar():void
    {
        var _local_5:Graphics;
        var _local_6:Matrix;
        var _local_1:int = LPFFrameInvAQ.ROW_H;
        var _local_2:int = (this.view.length * _local_1);
        if (_local_2 <= this.listH)
        {
            this.sbTrack.visible = false;
            return;
        };
        this.sbTrack.visible = true;
        var _local_3:int = (this.listH - 4);
        var _local_4:int = int(int(((this.listH * this.listH) / _local_2)));
        if (_local_4 < 24)
        {
            _local_4 = 24;
        };
        if (_local_4 > _local_3)
        {
            _local_4 = _local_3;
        };
        if (_local_4 != this.thumbH)
        {
            this.thumbH = _local_4;
            _local_5 = this.sbThumb.graphics;
            _local_5.clear();
            _local_6 = new Matrix();
            _local_6.createGradientBox(8, this.thumbH, 0, 0, 0);
            _local_5.lineStyle(1, 13145646, 1, true);
            _local_5.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_6);
            _local_5.drawRoundRect(0, 0, 8, this.thumbH, 8, 8);
            _local_5.endFill();
        };
        this.sbThumb.y = int((((_local_3 - this.thumbH) * this.scrollY) / (_local_2 - this.listH)));
    }

    /*private*/ function onAddedHook(_arg_1:Event):void
    {
        removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
        if (((!(this.wheelStage == null)) || (stage == null)))
        {
            return;
        };
        this.wheelStage = stage;
        this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
    }

    /*private*/ function onStageWheel(_arg_1:MouseEvent):void
    {
        if (((this.wheelStage == null) || (!(visible))))
        {
            return;
        };
        if (hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
        {
            this.onWheel(_arg_1);
        };
    }

    /*private*/ function touchGetPos():Number
    {
        return (this.scrollY);
    }

    /*private*/ function touchSetPos(_arg_1:Number):void
    {
        this.scrollY = int(_arg_1);
        this.layoutRows(false);
    }

    /*private*/ function touchGetMax():Number
    {
        return (Math.max(0, ((this.view.length * LPFFrameInvAQ.ROW_H) - this.listH)));
    }

    /*private*/ function onWheel(_arg_1:MouseEvent):void
    {
        var _local_2:int = LPFFrameInvAQ.ROW_H;
        if ((this.view.length * _local_2) <= this.listH)
        {
            return;
        };
        this.scrollY = (this.scrollY - (_arg_1.delta * (_local_2 / 3)));
        this.layoutRows(false);
    }

    /*private*/ function onTrackDown(_arg_1:MouseEvent):void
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
            this.layoutRows(false);
        };
    }

    /*private*/ function onDragMove(_arg_1:MouseEvent):void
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
        this.layoutRows(false);
        _arg_1.updateAfterEvent();
    }

    /*private*/ function onDragUp(_arg_1:MouseEvent):void
    {
        this.removeDragListeners();
    }

    /*private*/ function removeDragListeners():void
    {
        if (this.dragStage != null)
        {
            this.dragStage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
            this.dragStage.removeEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
            this.dragStage = null;
        };
    }

    /*private*/ function onRowClick(_arg_1:MouseEvent):void
    {
        if (!this.clicksEnabled)
        {
            return;
        };
        var _local_2:LPFElementInvAQRow = LPFElementInvAQRow(_arg_1.currentTarget);
        if (_local_2.item == null)
        {
            return;
        };
        var _local_3:int = ((this.rowIndexMap[_local_2] != undefined) ? int(this.rowIndexMap[_local_2]) : -1);
        if (this.onItemClick != null)
        {
            this.onItemClick(_local_2.item, _local_3, _arg_1.shiftKey);
        };
    }

    /*private*/ function onRowOver(_arg_1:MouseEvent):void
    {
        LPFElementInvAQRow(_arg_1.currentTarget).setHover(true);
    }

    /*private*/ function onRowOut(_arg_1:MouseEvent):void
    {
        LPFElementInvAQRow(_arg_1.currentTarget).setHover(false);
    }

    public function destroy():void
    {
        var _local_1:String;
        var _local_2:int;
        if (this.touchScroll != null)
        {
            this.touchScroll.detach();
            this.touchScroll = null;
        };
        this.removeDragListeners();
        removeEventListener(Event.ADDED_TO_STAGE, this.onAddedHook);
        if (this.wheelStage != null)
        {
            this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
            this.wheelStage = null;
        };
        this.sbTrack.removeEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown);
        this.tmpKeys.length = 0;
        for (_local_1 in this.activeRows)
        {
            this.tmpKeys.push(int(_local_1));
        };
        for each (_local_2 in this.tmpKeys)
        {
            this.releaseSlot(_local_2);
        };
        this.activeRows = {};
        while (this.rowPool.length > 0)
        {
            this.destroyRow(this.rowPool.pop());
        };
        if (parent != null)
        {
            parent.removeChild(this);
        };
    }


}

class BankTabRow extends Sprite 
{

    /*private*/ static const KEY_W:int = 20;
    /*private*/ static const KEY_H:int = 22;
    /*private*/ static const KEY_GAP:int = 3;
    /*private*/ static const TAB_GAP:int = 2;
    /*private*/ static const PAD:int = 3;

    public var onSelect:Function;
    /*private*/ var rowH:int;
    /*private*/ var x0:int;
    /*private*/ var x1:int;
    /*private*/ var slot:int;
    /*private*/ var btnP:Sprite;
    /*private*/ var btnN:Sprite;
    /*private*/ var clip:Sprite;
    /*private*/ var touch:TouchScroll;
    /*private*/ var sprites:Array = [];
    /*private*/ var labels:Array = [];
    /*private*/ var names:Array = [];
    /*private*/ var widths:Array = [];
    /*private*/ var xs:Array = [];
    /*private*/ var stripW:int = 0;
    /*private*/ var scrollX:int = 0;
    /*private*/ var totalW:int = 0;
    /*private*/ var needReveal:Boolean = true;
    /*private*/ var selIdx:int = 0;
    /*private*/ var enabled:Array = [];
    /*private*/ var fmtName:TextFormat = MailArt.fmt(11, 0xBBBBBB, false);
    /*private*/ var fmtSel:TextFormat = MailArt.fmt(11, 0xFFFFFF, true);
    /*private*/ var fmtCount:TextFormat = MailArt.fmt(11, 0xE0B300, true);
    /*private*/ var mtx:Matrix = new Matrix();

    public function BankTabRow(_arg_1:String, _arg_2:String, _arg_3:int, _arg_4:int, _arg_5:int, _arg_6:int):void
    {
        this.rowH = _arg_3;
        this.x0 = _arg_4;
        this.x1 = _arg_5;
        this.slot = _arg_6;
        this.btnP = this.makeKeyBtn(_arg_1);
        this.btnN = this.makeKeyBtn(_arg_2);
        this.btnP.y = (this.btnN.y = Math.round(((_arg_3 - KEY_H) / 2)));
        this.clip = new Sprite();
        this.clip.scrollRect = this.tabRect();
        addChild(this.clip);
        addChild(this.btnP);
        addChild(this.btnN);
        this.touch = TouchScroll.attach(this.clip, this.getPos, this.setPos, this.getMax, true);
        this.btnP.addEventListener(MouseEvent.CLICK, this.onPrev, false, 0, true);
        this.btnN.addEventListener(MouseEvent.CLICK, this.onNext, false, 0, true);
    }

    public function destroy():void
    {
        if (this.touch != null)
        {
            this.touch.detach();
            this.touch = null;
        };
        this.onSelect = null;
    }

    public function reveal():void
    {
        this.needReveal = true;
    }

    public function setTabs(_arg_1:Array, _arg_2:Array):void
    {
        var _local_3:int;
        var _local_4:Sprite;
        var _local_5:TextField;
        var _local_6:DisplayObject;
        while (this.clip.numChildren > 0)
        {
            this.clip.removeChildAt(0);
        };
        this.sprites = [];
        this.labels = [];
        this.widths = [];
        this.xs = [];
        this.names = _arg_1;
        _local_3 = 0;
        while (_local_3 < this.names.length)
        {
            _local_4 = new Sprite();
            _local_4.name = String(_local_3);
            _local_4.buttonMode = true;
            _local_4.mouseChildren = false;
            if (((!(_arg_2 == null)) && (!(_arg_2[_local_3] == null))))
            {
                _local_6 = _arg_2[_local_3];
                _local_6.x = 5;
                _local_6.y = Math.round(((this.rowH - 14) / 2));
                _local_4.addChild(_local_6);
            };
            _local_5 = LPFElementInvAQRow.makeTF(11, 0xBBBBBB);
            _local_4.addChild(_local_5);
            this.clip.addChild(_local_4);
            this.sprites.push(_local_4);
            this.labels.push(_local_5);
            this.widths.push(0);
            this.xs.push(0);
            _local_4.addEventListener(MouseEvent.CLICK, this.onTabClick, false, 0, true);
            _local_3++;
        };
        this.scrollX = 0;
        this.needReveal = true;
    }

    public function refresh(_arg_1:int, _arg_2:Array, _arg_3:Array):void
    {
        var _local_5:int;
        var _local_6:Sprite;
        var _local_7:TextField;
        var _local_8:Boolean;
        var _local_9:int;
        var _local_12:Graphics;
        var _local_15:int;
        this.selIdx = _arg_1;
        this.enabled = ((_arg_3 != null) ? _arg_3 : []);
        var _local_4:int;
        var _local_10:int = ((this.rowH >= 24) ? 5 : 4);
        var _local_11:int = ((this.slot > 0) ? ((5 + this.slot) + 3) : 5);
        _local_5 = 0;
        while (_local_5 < this.sprites.length)
        {
            _local_6 = this.sprites[_local_5];
            _local_7 = this.labels[_local_5];
            _local_8 = (_local_5 == _arg_1);
            if (_arg_2 != null)
            {
                LPFElementInvAQRow.setRuns(_local_7, this.names[_local_5], ((_local_8) ? this.fmtSel : this.fmtName), ((" (" + _arg_2[_local_5]) + ")"), ((_local_8) ? this.fmtCount : this.fmtName));
            }
            else
            {
                LPFElementInvAQRow.setRuns(_local_7, this.names[_local_5], ((_local_8) ? this.fmtSel : this.fmtName), "", this.fmtName);
            };
            _local_9 = ((int(_local_7.textWidth) + _local_11) + 5);
            _local_12 = _local_6.graphics;
            _local_12.clear();
            this.mtx.createGradientBox(_local_9, this.rowH, (Math.PI / 2), 0, 0);
            _local_12.beginGradientFill(GradientType.LINEAR, ((_local_8) ? [7030051, 3021836] : [0x1B1B1B, 986895]), [1, 1], [0, 0xFF], this.mtx);
            _local_12.moveTo(0, this.rowH);
            _local_12.lineTo(0, _local_10);
            _local_12.curveTo(0, 0, _local_10, 0);
            _local_12.lineTo((_local_9 - _local_10), 0);
            _local_12.curveTo(_local_9, 0, _local_9, _local_10);
            _local_12.lineTo(_local_9, this.rowH);
            _local_12.lineTo(0, this.rowH);
            _local_12.endFill();
            _local_12.lineStyle(1, ((_local_8) ? 13145646 : 0x444444), 1, true);
            _local_12.moveTo(0.5, this.rowH);
            _local_12.lineTo(0.5, _local_10);
            _local_12.curveTo(0.5, 0.5, _local_10, 0.5);
            _local_12.lineTo((_local_9 - _local_10), 0.5);
            _local_12.curveTo((_local_9 - 0.5), 0.5, (_local_9 - 0.5), _local_10);
            _local_12.lineTo((_local_9 - 0.5), this.rowH);
            _local_7.x = _local_11;
            _local_7.y = Math.round(((this.rowH - _local_7.height) / 2));
            _local_6.x = _local_4;
            _local_8 = ((_local_5 >= this.enabled.length) || (this.enabled[_local_5]));
            _local_6.alpha = ((_local_8) ? 1 : 0.35);
            _local_6.buttonMode = _local_8;
            if (Mobile.active)
            {
                TouchTargets.pad(_local_6, (_local_9 + 2), Mobile.touchPx(9), new Rectangle((_local_4 - 1), -(PAD), (_local_9 + 2), (this.rowH + (PAD * 2))));
            }
            else
            {
                TouchTargets.unpad(_local_6);
            };
            this.widths[_local_5] = _local_9;
            this.xs[_local_5] = _local_4;
            _local_4 = (_local_4 + (_local_9 + TAB_GAP));
            _local_5++;
        };
        this.totalW = Math.max(0, (_local_4 - TAB_GAP));
        var _local_13:int = (this.totalW + ((KEY_W + KEY_GAP) * 2));
        var _local_14:int = (this.x1 - this.x0);
        if (_local_13 <= _local_14)
        {
            _local_15 = int((this.x0 + Math.round(((_local_14 - _local_13) / 2))));
            this.btnP.x = _local_15;
            this.clip.x = ((_local_15 + KEY_W) + KEY_GAP);
            this.stripW = this.totalW;
            this.btnN.x = ((this.clip.x + this.totalW) + KEY_GAP);
        }
        else
        {
            this.btnP.x = this.x0;
            this.clip.x = ((this.x0 + KEY_W) + KEY_GAP);
            this.btnN.x = (this.x1 - KEY_W);
            this.stripW = ((this.btnN.x - KEY_GAP) - this.clip.x);
        };
        if (this.needReveal)
        {
            this.needReveal = false;
            this.ensureVisible();
        }
        else
        {
            this.clamp();
        };
    }

    public function step(_arg_1:int):void
    {
        var _local_4:int;
        var _local_2:int = this.sprites.length;
        if (_local_2 == 0)
        {
            return;
        };
        var _local_3:int = this.selIdx;
        _local_4 = 0;
        while (_local_4 < _local_2)
        {
            _local_3 = (((_local_3 + _arg_1) + _local_2) % _local_2);
            if (((_local_3 >= this.enabled.length) || (this.enabled[_local_3]))) break;
            _local_4++;
        };
        if ((((_local_4 < _local_2) && (!(_local_3 == this.selIdx))) && (!(this.onSelect == null))))
        {
            this.onSelect(_local_3);
        };
    }

    /*private*/ function makeKeyBtn(_arg_1:String):Sprite
    {
        var _local_2:Sprite = new Sprite();
        LPFFrameBankAQ.rrect(_local_2.graphics, 0, 0, KEY_W, KEY_H, 4, 0x2A2A2A, 0x555555);
        var _local_3:TextField = LPFElementInvAQRow.makeTF(11, 0xFFFFFF, true);
        _local_3.text = _arg_1;
        _local_3.x = Math.round(((KEY_W - _local_3.width) / 2));
        _local_3.y = Math.round(((KEY_H - _local_3.height) / 2));
        _local_2.addChild(_local_3);
        _local_2.buttonMode = true;
        _local_2.mouseChildren = false;
        return (_local_2);
    }

    /*private*/ function onPrev(_arg_1:MouseEvent):void
    {
        this.step(-1);
    }

    /*private*/ function onNext(_arg_1:MouseEvent):void
    {
        this.step(1);
    }

    /*private*/ function onTabClick(_arg_1:MouseEvent):void
    {
        var _local_2:int = int(DisplayObject(_arg_1.currentTarget).name);
        if (_local_2 == this.selIdx)
        {
            return;
        };
        if (((_local_2 < this.enabled.length) && (!(this.enabled[_local_2]))))
        {
            return;
        };
        if (this.onSelect != null)
        {
            this.onSelect(_local_2);
        };
    }

    /*private*/ function clamp():void
    {
        var _local_1:int = Math.max(0, (this.totalW - this.stripW));
        if (this.scrollX > _local_1)
        {
            this.scrollX = _local_1;
        };
        if (this.scrollX < 0)
        {
            this.scrollX = 0;
        };
        this.clip.scrollRect = this.tabRect();
    }

    /*private*/ function ensureVisible():void
    {
        var _local_1:int;
        var _local_2:int;
        if (((this.selIdx >= 0) && (this.selIdx < this.sprites.length)))
        {
            _local_1 = this.xs[this.selIdx];
            _local_2 = this.widths[this.selIdx];
            if (_local_1 < this.scrollX)
            {
                this.scrollX = _local_1;
            };
            if ((_local_1 + _local_2) > (this.scrollX + this.stripW))
            {
                this.scrollX = ((_local_1 + _local_2) - this.stripW);
            };
        };
        this.clamp();
    }

    /*private*/ function tabRect():Rectangle
    {
        var _local_1:int = ((Mobile.active) ? PAD : 0);
        return (new Rectangle(this.scrollX, -(_local_1), this.stripW, (this.rowH + (_local_1 * 2))));
    }

    /*private*/ function getPos():Number
    {
        return (this.scrollX);
    }

    /*private*/ function setPos(_arg_1:Number):void
    {
        this.scrollX = int(_arg_1);
        this.clip.scrollRect = this.tabRect();
    }

    /*private*/ function getMax():Number
    {
        return (Math.max(0, (this.totalW - this.stripW)));
    }


}


