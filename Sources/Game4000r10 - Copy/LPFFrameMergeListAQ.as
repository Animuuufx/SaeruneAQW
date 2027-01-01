// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameMergeListAQ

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
    import flash.display.Graphics;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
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

    public class LPFFrameMergeListAQ extends LPFFrame 
    {

        private static const POOL_MAX:int = 16;
        private static const SEARCH_H:int = 22;
        private static const CHIP_W:int = 72;
        private static const CHIP_GAP:int = 4;
        private static const STRIP_W:int = 26;
        private static const STRIP_GAP:int = 4;
        private static const BTN_SIZE:int = 22;
        private static const BTN_GAP:int = 4;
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
            "houseitems":["House", "Wall Item", "Floor Item"]
        };
        private static var sortRank:Object = null;
        private static const ROW_FILL_MTX:Matrix = new Matrix();

        private var rootClass:MovieClip;
        private var closed:Boolean = false;
        private var filterDefs:Array;
        private var subIdx:int = 0;
        private var subEnabled:Array = [];
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var onlyMergeable:Boolean = false;
        private var view:Array = [];
        private var selItem:Object;
        private var scrollY:int = 0;
        private var touchScroll:TouchScroll;
        private var listX:int = 0;
        private var listW:int = 0;
        private var listH:int = 0;
        private var rowW:int = 0;
        private var searchW:int = 0;
        private var activeRows:Object = {};
        private var rowPool:Array = [];
        private var tmpKeys:Array = [];
        private var scrollRectR:Rectangle = new Rectangle();
        private var thumbH:int = 0;
        private var dragOff:Number = 0;
        private var dragStage:Stage;
        private var wheelStage:Stage;
        private var searchBox:Sprite;
        private var tfSearch:TextField;
        private var tfPlaceholder:TextField;
        private var chipMerge:Sprite;
        private var tfChip:TextField;
        private var subStrip:Sprite;
        private var subBtns:Array = [];
        private var listArea:Sprite;
        private var listBg:Shape;
        private var listBorder:Shape;
        private var listHolder:Sprite;
        private var footer:LPFListFooter;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var tfEmpty:TextField;

        public function LPFFrameMergeListAQ():void
        {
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
            if (_arg_2 == "*")
            {
                return (true);
            };
            var _local_3:Array = (FILTER_MAP[_arg_2] as Array);
            return (((!(_local_3 == null)) && (_local_3.indexOf(_arg_1.sType) > -1)) || ((_arg_1.sType == "Enhancement") && (String(_arg_1.sES).indexOf(_arg_2) > -1)));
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
            eventTypes = ["refreshItems", "listItemASel", "refreshCoins", "refreshSlots"];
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
            this.filterDefs = MovieClip(getLayout()).getTabStates();
            this.searchW = ((w - CHIP_W) - CHIP_GAP);
            this.buildSearch();
            this.buildMergeChip();
            this.subStrip = new Sprite();
            this.subStrip.x = 0;
            this.subStrip.y = (SEARCH_H + STRIP_GAP);
            addChild(this.subStrip);
            this.buildSubStrip();
            this.buildList();
            this.layoutList();
            this.rebuild();
            this.footer = new LPFListFooter(this.rootClass, w, this.onFooterPlus);
            this.footer.y = (h + 4);
            addChild(this.footer);
            this.footer.drawPills();
            this.footer.drawSlots();
        }

        private function onFooterPlus():void
        {
            update({"eventType":"buyBagSlots"});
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
            if (this.footer != null)
            {
                this.footer.destroy();
                this.footer = null;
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
                    this.rebuild();
                    if (this.footer != null)
                    {
                        this.footer.drawSlots();
                    };
                    return;
                case "refreshCoins":
                    if (this.footer != null)
                    {
                        this.footer.drawPills();
                    };
                    return;
                case "refreshSlots":
                    if (this.footer != null)
                    {
                        this.footer.drawSlots();
                    };
                    return;
                case "listItemASel":
                    _local_2 = ((_arg_1.fData != null) ? ((_arg_1.fData.oSel) || (_arg_1.fData.iSel)) : null);
                    if (_local_2 != null)
                    {
                        this.selItem = _local_2;
                    };
                    this.refreshActiveRows();
                    return;
            };
        }

        private function isMergeable(_arg_1:Object):Boolean
        {
            return (Boolean(getLayout().canMergeItem(_arg_1)));
        }

        private function isHiddenLocked(_arg_1:Object):Boolean
        {
            return ((int(_arg_1.bHide) == 1) && (InvCat.isQuestLocked(_arg_1, this.rootClass.world)));
        }

        private function isSilhouetted(_arg_1:Object):Boolean
        {
            return ((int(_arg_1.bSilhouette) == 1) && (InvCat.isQuestLocked(_arg_1, this.rootClass.world)));
        }

        private function buildSearch():void
        {
            var _local_1:int;
            _local_1 = this.searchW;
            this.searchBox = new Sprite();
            this.searchBox.x = 0;
            this.searchBox.y = 0;
            var _local_2:Graphics = this.searchBox.graphics;
            rrect(_local_2, 0, 0, _local_1, SEARCH_H, 6, 855309, 0x3A3A3A);
            var _local_3:Number = (_local_1 - 14);
            var _local_4:Number = (SEARCH_H / 2);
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
            this.tfSearch.defaultTextFormat = MailArt.fmt(11, 0xFFFFFF);
            this.tfSearch.text = "Wg";
            var _local_5:Number = (this.tfSearch.textHeight + 4);
            this.tfSearch.text = "";
            this.tfSearch.width = ((_local_1 - 8) - 20);
            this.tfSearch.height = _local_5;
            this.tfSearch.x = 8;
            this.tfSearch.y = Math.round(((SEARCH_H - _local_5) / 2));
            this.tfPlaceholder = LPFElementInvAQRow.makeTF(11, 0x777777);
            this.tfPlaceholder.text = "Search merges";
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
            SearchAssist.attach(this.rootClass, this.searchBox, this.tfSearch, this.tfPlaceholder, _local_1, SEARCH_H, 855309);
            this.searchTimer = new Timer(150, 1);
            this.searchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer);
        }

        private function buildMergeChip():void
        {
            this.chipMerge = new Sprite();
            this.chipMerge.buttonMode = true;
            this.chipMerge.mouseChildren = false;
            this.chipMerge.x = (this.searchW + CHIP_GAP);
            this.chipMerge.y = 0;
            this.tfChip = LPFElementInvAQRow.makeTF(10, 0xBBBBBB, true);
            this.tfChip.text = "Can merge";
            this.chipMerge.addChild(this.tfChip);
            this.chipMerge.addEventListener(MouseEvent.CLICK, this.onChipClick, false, 0, true);
            addChild(this.chipMerge);
            this.drawChip();
        }

        private function drawChip():void
        {
            var _local_1:Graphics = this.chipMerge.graphics;
            _local_1.clear();
            if (this.onlyMergeable)
            {
                rrect(_local_1, 0, 0, CHIP_W, SEARCH_H, (SEARCH_H / 2), 1980948, 0x7CFC00);
            }
            else
            {
                rrectRow(_local_1, 0, 0, CHIP_W, SEARCH_H, (SEARCH_H / 2), 0x3A3A3A);
            };
            this.tfChip.textColor = ((this.onlyMergeable) ? 0x7CFC00 : 0xBBBBBB);
            this.tfChip.x = Math.round(((CHIP_W - this.tfChip.width) / 2));
            this.tfChip.y = Math.round(((SEARCH_H - this.tfChip.height) / 2));
        }

        private function onChipClick(_arg_1:MouseEvent):void
        {
            this.onlyMergeable = (!(this.onlyMergeable));
            this.drawChip();
            this.scrollY = 0;
            this.rebuild();
        }

        private function buildSubStrip():void
        {
            var _local_1:int;
            var _local_2:Sprite;
            var _local_3:int = int(Math.min((BTN_SIZE + BTN_GAP), int(((((h - SEARCH_H) - STRIP_GAP) - BTN_SIZE) / Math.max(1, (this.filterDefs.length - 1))))));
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
                    s = ((BTN_SIZE - 4) / bh);
                    if ((bw * s) > (BTN_SIZE - 2))
                    {
                        s = ((BTN_SIZE - 2) / bw);
                    };
                    d.scaleX = (d.scaleY = s);
                };
                LPFElementInvAQRow.centerAt(d, (BTN_SIZE / 2), (BTN_SIZE / 2));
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
                    rrect(_local_2, 0, 0, BTN_SIZE, BTN_SIZE, 5, 4862488, 13145646);
                }
                else
                {
                    rrectRow(_local_2, 0, 0, BTN_SIZE, BTN_SIZE, 5, 0x3A3A3A);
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
            this.listX = (STRIP_W + STRIP_GAP);
            this.listW = (w - this.listX);
            this.listH = (h - (SEARCH_H + STRIP_GAP));
            this.rowW = (this.listW - 10);
            this.listArea.x = this.listX;
            this.listArea.y = (SEARCH_H + STRIP_GAP);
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

        private function rebuild():void
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_9:int;
            if (this.rootClass == null)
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
            var _local_1:Array = (((!(fData == null)) && (!(fData.list == null))) ? fData.list : EMPTY);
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
                    if (itemMatchesFilter(_local_4, _local_6))
                    {
                        if (!((_local_8) && (String(_local_4.sName).toLowerCase().indexOf(_local_7) < 0)))
                        {
                            if (!((this.onlyMergeable) && (!(this.isMergeable(_local_4)))))
                            {
                                this.view.push(_local_4);
                            };
                        };
                    };
                };
            };
            if (!_local_5)
            {
                this.selItem = null;
            };
            this.view.sort(compareItems);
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
            _arg_1.lvlLabel = false;
            var _local_3:Boolean = this.isSilhouetted(_arg_2);
            _arg_1.locked = _local_3;
            _arg_1.silhouette = _local_3;
            var _local_4:Object = this.rootClass.world.shopinfo;
            _arg_1.limitedStock = ((!(_local_4 == null)) && (Boolean(_local_4.bLimited)));
            _arg_1.markCheck = ((!(_local_3)) && (InvCat.isOwned(_arg_2, this.rootClass.world)));
            _arg_1.bind(_arg_2, this.rootClass, (_arg_2 === this.selItem), false);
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
            if (((!(this.closed)) && (!(this.rootClass == null))))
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

