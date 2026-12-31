// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameEnhListAQ

package 
{
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import liteAssets.mobile.TouchScroll;
    import flash.geom.Rectangle;
    import flash.display.Stage;
    import flash.utils.Dictionary;
    import flash.text.TextFormat;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.display.Graphics;
    import flash.geom.Matrix;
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

    public class LPFFrameEnhListAQ extends LPFFrame 
    {

        private static const POOL_MAX:int = 16;
        private static const SEARCH_H:int = 22;
        private static const SEARCH_GAP:int = 4;
        private static const LVL_RESERVE:int = 34;
        private static const UNKNOWN_RANK:int = 10000;
        private static const GOLD:uint = 0xE0B300;
        private static const GREEN:uint = 0x7CFC00;
        private static const RED:uint = 16729156;
        private static const GREY:uint = 0x999999;
        private static const EMPTY:Array = [];
        private static const SORT_ORDER:Array = ["Note", "Resource", "Item", "Quest Item", "ServerUse", "Enhancement", "Sword", "Axe", "Gauntlet", "Dagger", "HandGun", "Rifle", "Gun", "Whip", "Bow", "Mace", "Polearm", "Staff", "Wand", "Class", "Armor", "Helm", "Cape", "Misc", "Earring", "Amulet", "Necklace", "Belt", "Ring", "Pet"];
        private static var sortRank:Object = null;

        private var rootClass:MovieClip;
        private var closed:Boolean = false;
        private var direction:String = "items";
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var view:Array = [];
        private var selItem:Object;
        private var bestEnh:Object;
        private var scrollY:int = 0;
        private var touchScroll:TouchScroll;
        private var listX:int = 0;
        private var listW:int = 0;
        private var listH:int = 0;
        private var rowW:int = 0;
        private var activeRows:Object = {};
        private var rowPool:Array = [];
        private var tmpKeys:Array = [];
        private var scrollRectR:Rectangle = new Rectangle();
        private var thumbH:int = 0;
        private var dragOff:Number = 0;
        private var dragStage:Stage;
        private var wheelStage:Stage;
        private var overlays:Dictionary = new Dictionary();
        private var deltaFmt:TextFormat = MailArt.fmt(11, GREY, true);
        private var starFmt:TextFormat = MailArt.sym(11, GOLD);
        private var searchBox:Sprite;
        private var tfSearch:TextField;
        private var tfPlaceholder:TextField;
        private var listArea:Sprite;
        private var listBg:Shape;
        private var listBorder:Shape;
        private var listHolder:Sprite;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var tfEmpty:TextField;

        public function LPFFrameEnhListAQ():void
        {
        }

        private static function rrect(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:uint, _arg_8:uint):void
        {
            _arg_1.lineStyle(1, _arg_8, 1, true);
            _arg_1.beginFill(_arg_7);
            _arg_1.drawRoundRect(_arg_2, _arg_3, _arg_4, _arg_5, (_arg_6 * 2), (_arg_6 * 2));
            _arg_1.endFill();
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
            eventTypes = ["refreshItems", "listItemASel", "listItemBSel", "sModeSet"];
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
            this.buildSearch();
            this.buildList();
            this.layoutList();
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
            if (((this.closed) || (this.rootClass == null)))
            {
                return;
            };
            switch (String(_arg_1.eventType))
            {
                case "listItemASel":
                    this.direction = ((getLayout().eSel != null) ? "items" : "enh");
                    this.searchQ = "";
                    if (this.tfSearch != null)
                    {
                        this.tfSearch.text = "";
                    };
                    this.setPlaceholderText();
                    this.updatePlaceholder();
                    this.scrollY = 0;
                    this.rebuild();
                    return;
                case "listItemBSel":
                    this.selItem = ((this.direction == "enh") ? getLayout().eSel : getLayout().iSel);
                    this.refreshActiveRows();
                    return;
                case "refreshItems":
                    this.rebuild();
                    return;
            };
        }

        private function playerLevel():int
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.rootClass.world.myAvatar;
                if (((!(_local_1.dataLeaf == null)) && (!(_local_1.dataLeaf.intLevel == null))))
                {
                    return (int(_local_1.dataLeaf.intLevel));
                };
                return (int(_local_1.objData.intLevel));
            }
            catch(e:Error)
            {
            };
            return (int.MAX_VALUE);
        }

        private function statVal(_arg_1:Object, _arg_2:String):int
        {
            var _local_3:* = _arg_1[("$" + _arg_2)];
            return ((_local_3 != null) ? int(_local_3) : 0);
        }

        private function statDelta(_arg_1:Object, _arg_2:Object):int
        {
            var _local_4:String;
            var _local_3:int;
            var _local_5:Object = this.rootClass.getStatsA(_arg_2, _arg_1.sES);
            var _local_6:Object = this.rootClass.getStatsA(_arg_1, _arg_1.sES);
            for each (_local_4 in this.rootClass.orderedStats)
            {
                _local_3 = (_local_3 + (this.statVal(_local_5, _local_4) - this.statVal(_local_6, _local_4)));
            };
            return (_local_3);
        }

        private function buildSearch():void
        {
            var _local_1:int = w;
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
            this.setPlaceholderText();
        }

        private function setPlaceholderText():void
        {
            this.tfPlaceholder.text = ((this.direction == "items") ? "Search items" : "Search enhancements");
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
            this.listX = 0;
            this.listW = w;
            this.listH = (h - (SEARCH_H + SEARCH_GAP));
            this.rowW = (this.listW - 10);
            this.listArea.x = this.listX;
            this.listArea.y = (SEARCH_H + SEARCH_GAP);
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

        private function rebuild():void
        {
            var _local_4:Object;
            var _local_5:int;
            var _local_12:int;
            if (this.rootClass == null)
            {
                return;
            };
            this.closeTip();
            if (sortRank == null)
            {
                sortRank = {};
                _local_12 = 0;
                while (_local_12 < SORT_ORDER.length)
                {
                    sortRank[SORT_ORDER[_local_12]] = _local_12;
                    _local_12++;
                };
            };
            var _local_1:Array = (((!(fData == null)) && (!(fData.list == null))) ? fData.list : EMPTY);
            var _local_2:Object = ((this.direction == "enh") ? getLayout().iSel : getLayout().eSel);
            this.selItem = ((this.direction == "enh") ? getLayout().eSel : getLayout().iSel);
            var _local_3:int = this.playerLevel();
            var _local_6:Object;
            var _local_7:int;
            var _local_8:Boolean;
            var _local_9:Array = [];
            if (_local_2 != null)
            {
                for each (_local_4 in _local_1)
                {
                    if (_local_4 != null)
                    {
                        if (this.direction == "enh")
                        {
                            if (((!(String(_local_4.sType).toLowerCase() == "enhancement")) || (!(_local_4.sES == _local_2.sES)))) continue;
                        }
                        else
                        {
                            if (((String(_local_4.sType).toLowerCase() == "enhancement") || (!(_local_4.sES == _local_2.sES)))) continue;
                        };
                        _local_9.push(_local_4);
                    };
                };
            };
            if (this.direction == "enh")
            {
                for each (_local_4 in _local_9)
                {
                    if (int(_local_4.iLvl) <= _local_3)
                    {
                        _local_5 = this.statDelta(_local_2, _local_4);
                        if (((!(_local_8)) || (_local_5 > _local_7)))
                        {
                            _local_6 = _local_4;
                            _local_7 = _local_5;
                            _local_8 = true;
                        };
                    };
                };
            };
            this.bestEnh = ((_local_7 > 0) ? _local_6 : null);
            var _local_10:String = this.searchQ.toLowerCase();
            var _local_11:* = (_local_10.length > 0);
            this.view = [];
            for each (_local_4 in _local_9)
            {
                if (!((_local_11) && (String(_local_4.sName).toLowerCase().indexOf(_local_10) < 0)))
                {
                    this.view.push(_local_4);
                };
            };
            this.view.sort(compareItems);
            this.updateEmpty();
            this.layoutRows(true);
        }

        private function updateEmpty():void
        {
            if (this.view.length == 0)
            {
                this.tfEmpty.text = ((this.searchQ.length > 0) ? (('No results for "' + this.searchQ) + '"') : ((this.direction == "enh") ? "No enhancements" : "No items"));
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

        private function closeTip():void
        {
            if ((((!(this.rootClass == null)) && (!(this.rootClass.ui == null))) && (!(this.rootClass.ui.ToolTip == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
        }

        private function releaseRow(_arg_1:LPFElementInvAQRow):void
        {
            if (_arg_1.locked)
            {
                this.closeTip();
            };
            _arg_1.setHover(false);
            this.clearOverlay(_arg_1);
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
            this.clearOverlay(_arg_1);
            _arg_1.destroy();
        }

        private function clearOverlay(_arg_1:LPFElementInvAQRow):void
        {
            var _local_2:TextField = this.overlays[_arg_1];
            if (_local_2 != null)
            {
                if (_local_2.parent != null)
                {
                    _local_2.parent.removeChild(_local_2);
                };
                delete this.overlays[_arg_1];
            };
        }

        private function drawDelta(_arg_1:LPFElementInvAQRow, _arg_2:Object):void
        {
            var _local_3:Object = getLayout().iSel;
            if (_local_3 == null)
            {
                this.clearOverlay(_arg_1);
                return;
            };
            var _local_4:int = this.statDelta(_local_3, _arg_2);
            var _local_5:String = ((_local_4 > 0) ? ("+" + _local_4) : ((_local_4 < 0) ? String(_local_4) : "±0"));
            var _local_6:uint = ((_local_4 > 0) ? GREEN : ((_local_4 < 0) ? RED : GREY));
            this.deltaFmt.color = _local_6;
            var _local_7:String = ((_arg_2 === this.bestEnh) ? "★ " : "");
            var _local_8:TextField = this.overlays[_arg_1];
            if (_local_8 == null)
            {
                _local_8 = LPFElementInvAQRow.makeTF(11, _local_6, true);
                _arg_1.addChild(_local_8);
                this.overlays[_arg_1] = _local_8;
            };
            LPFElementInvAQRow.setRuns(_local_8, _local_7, this.starFmt, _local_5, this.deltaFmt);
            _local_8.x = ((_arg_1.rowW - LVL_RESERVE) - _local_8.width);
            _local_8.y = Math.round(((LPFFrameInvAQ.ROW_H - _local_8.height) / 2));
        }

        private function bindRow(_arg_1:LPFElementInvAQRow, _arg_2:Object):void
        {
            _arg_1.priceText = null;
            _arg_1.priceCoins = false;
            _arg_1.limitedStock = false;
            if (_arg_1.locked)
            {
                this.closeTip();
            };
            var _local_3:Boolean = ((this.direction == "enh") && (int(_arg_2.iLvl) > this.playerLevel()));
            _arg_1.locked = _local_3;
            var _local_4:Boolean = ((this.direction == "items") && ((_arg_2.bEquip == 1) || (_arg_2.bWear == 1)));
            _arg_1.bind(_arg_2, this.rootClass, (_arg_2 === this.selItem), _local_4);
            _arg_1.alpha = ((_local_3) ? 0.45 : 1);
            _arg_1.buttonMode = (!(_local_3));
            if (this.direction == "enh")
            {
                this.drawDelta(_arg_1, _arg_2);
            }
            else
            {
                this.clearOverlay(_arg_1);
            };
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
            if (((((_local_2 == null) || (_local_2.item == null)) || (_local_2.locked)) || (this.rootClass == null)))
            {
                return;
            };
            if (this.rootClass.isGreedyModalInStack())
            {
                return;
            };
            update({
                "eventType":"listItemBSel",
                "fData":_local_2.item
            });
        }

        private function onRowOver(_arg_1:MouseEvent):void
        {
            var _local_2:LPFElementInvAQRow = (_arg_1.currentTarget as LPFElementInvAQRow);
            if (_local_2 == null)
            {
                return;
            };
            if (_local_2.locked)
            {
                if (this.rootClass != null)
                {
                    this.rootClass.ui.ToolTip.openWith({"str":"Level requirement not met"});
                };
            }
            else
            {
                _local_2.setHover(true);
            };
        }

        private function onRowOut(_arg_1:MouseEvent):void
        {
            var _local_2:LPFElementInvAQRow = (_arg_1.currentTarget as LPFElementInvAQRow);
            if (_local_2 == null)
            {
                return;
            };
            if (_local_2.locked)
            {
                if (this.rootClass != null)
                {
                    this.rootClass.ui.ToolTip.close();
                };
            }
            else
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

        public function getSelectedItems():Array
        {
            var _local_1:Object = getLayout().iSel;
            return ((_local_1 != null) ? [_local_1.ItemID] : []);
        }

        public function getSelected():int
        {
            return ((getLayout().iSel != null) ? 1 : 0);
        }


    }
}//package 

