// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameListViewTabbed

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.utils.Timer;
    import flash.display.Sprite;
    import flash.utils.Dictionary;
    import flash.display.DisplayObject;
    import flash.events.MouseEvent;
    import flash.geom.Rectangle;
    import flash.display.Graphics;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.FocusEvent;
    import flash.events.TimerEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class LPFFrameListViewTabbed extends LPFFrame 
    {

        private static const SEARCH_X:int = 34;
        private static const SEARCH_H:int = 20;

        public var bgList:MovieClip;
        public var bgTabs:MovieClip;
        public var iList:MovieClip;
        public var listMask:MovieClip;
        public var scr:LPFElementScrollBar;
        public var tMsg:TextField;
        public var tabs:MovieClip;
        private var listA:Array = [];
        private var aSel:Array = [];
        private var iSel:Object;
        private var tSel:Object;
        private var tabStates:Array = [];
        private var filterMap:Object = {};
        private var itemEventType:String;
        private var tabEventType:String;
        private var sortOrder:Array = [];
        private var filter:String = "";
        private var allowDesel:Boolean = false;
        private var onDemand:Boolean = false;
        private var openBlank:Boolean = false;
        private var refreshTabs:Boolean = false;
        private var bLimited:Boolean = false;
        private var multiSelect:Boolean = false;
        private var excludeTypes:Array = [];
        private var search:Boolean = false;
        private var searchQ:String = "";
        private var searchFocused:Boolean = false;
        private var searchTimer:Timer;
        private var searchBox:Sprite;
        private var tfSearch:TextField;
        private var tfPlaceholder:TextField;
        private var tfNone:TextField;
        private var held:Dictionary = new Dictionary();
        private var closed:Boolean = false;
        private var shadeO:Object;
        private var itemList:Array;

        public function LPFFrameListViewTabbed():void
        {
            x = 0;
            y = 0;
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            fData = _arg_1.fData;
            this.itemList = fData.list;
            positionBy(_arg_1.r);
            this.drawBG();
            if (("tabStates" in _arg_1))
            {
                this.tabStates = _arg_1.tabStates;
            };
            if (("filterMap" in _arg_1))
            {
                this.filterMap = _arg_1.filterMap;
            };
            if (("sortOrder" in _arg_1))
            {
                this.sortOrder = _arg_1.sortOrder;
            };
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if (("filter" in _arg_1))
            {
                this.filter = _arg_1.filter;
            };
            if (("itemEventType" in _arg_1))
            {
                this.itemEventType = _arg_1.itemEventType;
            };
            if (("tabEventType" in _arg_1))
            {
                this.tabEventType = _arg_1.tabEventType;
            };
            if (("sName" in _arg_1))
            {
                sName = _arg_1.sName;
            };
            if (("allowDesel" in _arg_1))
            {
                this.allowDesel = (_arg_1.allowDesel == true);
            };
            if (("openBlank" in _arg_1))
            {
                this.openBlank = (_arg_1.openBlank == true);
            };
            if (("onDemand" in _arg_1))
            {
                this.onDemand = (_arg_1.onDemand == true);
            };
            if (("refreshTabs" in _arg_1))
            {
                this.refreshTabs = (_arg_1.refreshTabs == true);
            };
            if (("multiSelect" in _arg_1))
            {
                this.multiSelect = (_arg_1.multiSelect == true);
            };
            if (("excludeTypes" in _arg_1))
            {
                this.excludeTypes = _arg_1.excludeTypes;
            };
            if (("search" in _arg_1))
            {
                this.search = (_arg_1.search == true);
            };
            if (this.search)
            {
                this.buildSearch();
            };
            if (("bLimited" in fData))
            {
                this.bLimited = (_arg_1.fData.bLimited == true);
            };
            if (!this.openBlank)
            {
                if (this.iSel == null)
                {
                    this.tSel = this.getTabByFilter("*");
                }
                else
                {
                    this.tSel = this.getTabByFilter(this.iSel.sType);
                };
            };
            this.initTabs();
            this.fDraw();
            getLayout().registerForEvents(this, eventTypes);
        }

        private function fRefresh(_arg_1:Object):void
        {
            if (("tabStates" in _arg_1))
            {
                this.tabStates = _arg_1.tabStates;
            };
            if (("filterMap" in _arg_1))
            {
                this.filterMap = _arg_1.filterMap;
            };
            if (("sortOrder" in _arg_1))
            {
                this.sortOrder = _arg_1.sortOrder;
            };
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if (("filter" in _arg_1))
            {
                this.filter = _arg_1.filter;
            };
            if (("itemEventType" in _arg_1))
            {
                this.itemEventType = _arg_1.itemEventType;
            };
            if (("tabEventType" in _arg_1))
            {
                this.tabEventType = _arg_1.tabEventType;
            };
            if (("sName" in _arg_1))
            {
                sName = _arg_1.sName;
            };
            this.iSel = null;
            this.shadeO = null;
            this.resetSearch();
            this.tSel = this.getTabByFilter("*");
            if (fData.list != null)
            {
                this.itemList = fData.list;
            };
            this.initTabs();
            this.fDraw();
        }

        private function initTabs():void
        {
            var _local_3:Object;
            var _local_6:MovieClip;
            var _local_7:Object;
            var _local_8:DisplayObject;
            var _local_9:String;
            var _local_1:int;
            var _local_2:int;
            _local_3 = {};
            var _local_4:Array = [];
            var _local_5:* = "";
            while (this.tabs.numChildren > 0)
            {
                this.tabs.removeChildAt(0);
            };
            this.bgTabs.graphics.clear();
            _local_2 = 0;
            while (_local_2 < this.tabStates.length)
            {
                if (this.onDemand)
                {
                    this.tabStates[_local_2].state = 0;
                }
                else
                {
                    this.tabStates[_local_2].state = -1;
                    for each (_local_3 in fData.list)
                    {
                        for (_local_9 in this.filterMap)
                        {
                            if (((this.filterMap[_local_9].indexOf(_local_3.sType) > -1) || ((_local_3.sType == "Enhancement") && (_local_3.sES == _local_9))))
                            {
                                if (this.tabStates[_local_2].filter == _local_9)
                                {
                                    this.tabStates[_local_2].state = 0;
                                };
                            };
                        };
                    };
                };
                _local_2++;
            };
            _local_4 = [];
            _local_1 = 0;
            while (_local_1 < this.tabStates.length)
            {
                _local_3 = this.tabStates[_local_1];
                _local_6 = (this.tabs.addChild(new LPFElementListViewTab()) as MovieClip);
                _local_7 = getLayout().rootClass.world.getClass(_local_3.icon);
                _local_8 = _local_6.icon.addChild(new (_local_7)());
                _local_8.scaleX = (_local_8.scaleY = (16 / _local_8.height));
                _local_8.x = (_local_8.x - (_local_8.width / 2));
                _local_8.y = 2;
                _local_6.icon.mouseEnabled = false;
                _local_6.icon.mouseChildren = false;
                _local_6.o = _local_3;
                _local_3.mc = _local_6;
                _local_6.bg2.visible = false;
                if (_local_3 == this.tSel)
                {
                    _local_3.state = 1;
                };
                if (_local_3.state == -1)
                {
                    _local_6.icon.alpha = 0.3;
                    _local_6.bg3.visible = true;
                    _local_6.bg2.visible = false;
                    _local_6.bg.visible = false;
                    _local_6.mouseEnabled = false;
                    _local_6.mouseChildren = false;
                }
                else
                {
                    _local_6.bg3.visible = false;
                    _local_6.buttonMode = true;
                    if (_local_3.state == 1)
                    {
                        _local_6.bg.visible = false;
                        _local_6.bg2.visible = true;
                    };
                    _local_6.addEventListener(MouseEvent.MOUSE_DOWN, this.tabClick, false, 0, true);
                };
                _local_6.x = (int(((_local_6.width + 3) * _local_1)) + 1);
                _local_4.push(_local_6.getBounds(this.bgTabs));
                _local_1++;
            };
            this.drawTabBG();
            this.layoutSearch();
        }

        private function fDraw(_arg_1:Boolean=true, _arg_2:Boolean=false):void
        {
            var _local_9:String;
            var _local_11:MovieClip;
            var _local_12:LPFElementListItemItem;
            var _local_14:DisplayObject;
            var _local_15:DisplayObject;
            this.listA = [];
            var _local_3:Array = [];
            var _local_4:Array = [];
            var _local_5:Array = [];
            var _local_6:Array = [];
            var _local_7:int;
            var _local_8:int;
            var _local_10:Object = {};
            _arg_2 = ((_arg_2) && (this.multiSelect));
            if (_arg_2)
            {
                _local_7 = 0;
                while (_local_7 < this.iList.numChildren)
                {
                    _local_11 = MovieClip(this.iList.getChildAt(_local_7));
                    if (_local_11.sel)
                    {
                        this.held[_local_11.fData] = true;
                    }
                    else
                    {
                        delete this.held[_local_11.fData];
                    };
                    _local_7++;
                };
            }
            else
            {
                this.held = new Dictionary();
                this.shadeO = null;
            };
            if (this.tfNone != null)
            {
                this.tfNone.visible = false;
            };
            while (this.iList.numChildren > 0)
            {
                LPFElementListItem(this.iList.getChildAt(0)).fClose();
            };
            if (_arg_1)
            {
                this.iList.y = (this.bgTabs.height - 1);
            };
            if (this.tSel == null)
            {
                this.setMessage("No Tab Selected");
                this.scr.fOpen({
                    "subject":this.iList,
                    "subjectMask":this.listMask,
                    "reset":_arg_1
                });
                return;
            };
            this.setMessage("");
            if (this.tSel.filter != "*")
            {
                for each (_local_10 in this.itemList)
                {
                    if (this.excludeTypes.indexOf(_local_10.sType) <= -1)
                    {
                        if (((this.filterMap[this.tSel.filter].indexOf(_local_10.sType) > -1) || ((_local_10.sType == "Enhancement") && (_local_10.sES.indexOf(this.tSel.filter) > -1))))
                        {
                            if (!((this.tSel.filter == "pots") && ((((!(_local_10.sLink == "potion")) && (!(_local_10.sLink == "elixir"))) && (!(_local_10.sLink == "tonic"))) && (!(_local_10.sLink == "scroll")))))
                            {
                                _local_6.push(_local_10);
                            };
                        };
                    };
                };
            }
            else
            {
                if (this.excludeTypes.length > 0)
                {
                    _local_6 = [];
                    for each (_local_10 in this.itemList)
                    {
                        if (this.excludeTypes.indexOf(_local_10.sType) <= -1)
                        {
                            _local_6.push(_local_10);
                        };
                    };
                }
                else
                {
                    _local_6 = this.itemList;
                };
            };
            if (this.searchQ.length > 0)
            {
                _local_9 = this.searchQ.toLowerCase();
                _local_3 = [];
                for each (_local_10 in _local_6)
                {
                    if (((!(_local_10 == null)) && (String(_local_10.sName).toLowerCase().indexOf(_local_9) > -1)))
                    {
                        _local_3.push(_local_10);
                    };
                };
                _local_6 = _local_3;
                if (_local_3.length == 0)
                {
                    this.showNone();
                };
            };
            if (((this.onDemand) && (_local_6.length == 0)))
            {
                this.setMessage("No items of this type");
                this.scr.fOpen({
                    "subject":this.iList,
                    "subjectMask":this.listMask,
                    "reset":_arg_1
                });
                return;
            };
            _local_7 = 0;
            while (_local_7 < this.sortOrder.length)
            {
                _local_3 = [];
                for each (_local_10 in _local_6)
                {
                    if (_local_10.sType == this.sortOrder[_local_7])
                    {
                        _local_3.push(_local_10);
                    };
                };
                if (_local_3.length > 0)
                {
                    _local_3.sortOn(["sName", "iLvl"], [undefined, (Array.DESCENDING | Array.NUMERIC)]);
                    this.listA = this.listA.concat(_local_3);
                };
                _local_7++;
            };
            _local_3 = [];
            for each (_local_10 in _local_6)
            {
                if (this.listA.indexOf(_local_10) == -1)
                {
                    _local_3.push(_local_10);
                };
            };
            if (_local_3.length > 0)
            {
                _local_3.sortOn(["sType", "sName"]);
                this.listA = this.listA.concat(_local_3);
            };
            var _local_13:Object = {};
            _local_13.eventType = this.itemEventType;
            _local_13.allowDesel = this.allowDesel;
            _local_13.multiSelect = this.multiSelect;
            _local_13.bLimited = ((this.bLimited) && (getLayout().sMode == "shopBuy"));
            _local_7 = 0;
            while (_local_7 < this.listA.length)
            {
                _local_13.fData = this.listA[_local_7];
                _local_12 = new LPFElementListItemItem();
                _local_14 = this.iList.addChild(_local_12);
                _local_12.subscribeTo(this);
                _local_12.fOpen(_local_13);
                if (_arg_2)
                {
                    if (this.held[_local_12.fData] == true)
                    {
                        _local_12.select();
                    };
                    delete this.held[_local_12.fData];
                }
                else
                {
                    if (_local_12.fData == this.iSel)
                    {
                        _local_12.select();
                    };
                };
                if (_local_7 > 0)
                {
                    _local_15 = this.iList.getChildAt((_local_7 - 1));
                    _local_14.y = (_local_15.y + _local_15.height);
                };
                _local_7++;
            };
            this.scr.fOpen({
                "subject":this.iList,
                "subjectMask":this.listMask,
                "reset":_arg_1
            });
        }

        private function getTabByFilter(_arg_1:String):Object
        {
            var _local_2:Object;
            var _local_3:int;
            while (_local_3 < this.tabStates.length)
            {
                _local_2 = this.tabStates[_local_3];
                if (_local_2.filter == _arg_1)
                {
                    return (_local_2);
                };
                _local_3++;
            };
            if (((this.tabStates.length > 0) && (!(_arg_1 == "none"))))
            {
                return (this.tabStates[0]);
            };
            return (null);
        }

        private function tabClick(_arg_1:MouseEvent):void
        {
            var _local_3:Object;
            var _local_2:Object = MovieClip(_arg_1.currentTarget).o;
            if (this.tSel != null)
            {
                this.tSel.mc.bg.visible = true;
                this.tSel.mc.bg2.visible = false;
                this.tSel.state = 0;
            };
            this.tSel = _local_2;
            this.tSel.mc.bg.visible = false;
            this.tSel.mc.bg2.visible = true;
            this.tSel.state = 1;
            this.drawTabBG();
            if (this.onDemand)
            {
                _local_3 = {
                    "fData":{"types":this.filterMap[this.tSel.filter]},
                    "eventType":this.tabEventType,
                    "fCaller":sName
                };
                while (this.iList.numChildren > 0)
                {
                    LPFElementListItem(this.iList.getChildAt(0)).fClose();
                };
                this.iList.y = (this.bgTabs.height - 1);
                this.update(_local_3);
            }
            else
            {
                this.fDraw();
            };
        }

        private function drawTabBG():void
        {
            var _local_1:Rectangle;
            var _local_2:Rectangle;
            var _local_5:MovieClip;
            var _local_3:Graphics = this.bgTabs.graphics;
            var _local_4:int = (this.bgTabs.bg.height - 1);
            _local_3.clear();
            _local_3.lineStyle(0, 0x666666, 1);
            _local_3.moveTo(0, _local_4);
            if (this.tSel != null)
            {
                _local_5 = this.tSel.mc;
                if (_local_5.x > 1)
                {
                    _local_3.lineTo(this.tSel.mc.x, _local_4);
                };
                _local_3.moveTo((this.tSel.mc.x + this.tSel.mc.width), _local_4);
                _local_3.lineTo(this.bgList.width, _local_4);
                this.tSel.mc.x--;
                this.bgTabs.bg.visible = true;
            }
            else
            {
                _local_3.lineTo(this.bgList.width, _local_4);
                this.bgTabs.bg.visible = false;
            };
        }

        private function setMessage(_arg_1:String):void
        {
            if (((!(_arg_1 == null)) && (_arg_1.length > 0)))
            {
                this.tMsg.text = _arg_1;
                this.tMsg.visible = true;
            }
            else
            {
                this.tMsg.text = "";
                this.tMsg.visible = false;
            };
        }

        override public function update(_arg_1:Object):void
        {
            if (_arg_1.eventType == this.itemEventType)
            {
                this.iSel = _arg_1.fData;
            };
            if (_arg_1.eventType == this.tabEventType)
            {
                this.iSel = null;
            };
            getLayout().update(_arg_1);
        }

        override public function notify(_arg_1:Object):void
        {
            if (_arg_1.eventType == "sModeSet")
            {
                fData = _arg_1.fData;
                this.fRefresh(_arg_1);
            };
            if (_arg_1.eventType == "refreshItems")
            {
                if (fData.isBank)
                {
                    this.itemList = getLayout().rootClass.world.bankinfo.items;
                };
                if (this.itemList.indexOf(this.iSel) == -1)
                {
                    this.iSel = null;
                };
                this.fDraw(false);
                if (this.refreshTabs)
                {
                    this.initTabs();
                };
            };
            if (_arg_1.eventType == "refreshInv")
            {
                this.itemList = getLayout().rootClass.world.myAvatar.filtered_inventory;
                this.fDraw(true);
            };
            if (_arg_1.eventType == "refreshBank")
            {
                if (fData.isBank)
                {
                    this.itemList = getLayout().rootClass.world.bankinfo.items;
                };
                this.fDraw((!(fData.isBank == null)));
            };
            if (_arg_1.eventType == "listItemASel")
            {
                this.fRefresh(_arg_1);
                if (this.filter != "")
                {
                    this.shadeO = _arg_1.fData;
                    this.shadeListByTypeFilter(_arg_1.fData);
                };
            };
            if (((_arg_1.eventType == this.tabEventType) && (!(_arg_1.fData == null))))
            {
                if (("loadPending" in _arg_1.fData))
                {
                    if (("msg" in _arg_1.fData))
                    {
                        this.setMessage(_arg_1.fData.msg);
                    };
                };
            };
        }

        private function shadeListByTypeFilter(_arg_1:Object):void
        {
            var _local_2:MovieClip;
            var _local_3:Object;
            var _local_4:int;
            if (_arg_1.eSel != null)
            {
                _local_3 = _arg_1.eSel;
            };
            if (_arg_1.iSel != null)
            {
                _local_3 = _arg_1.iSel;
            };
            if (_local_3 != null)
            {
                _local_4 = 0;
                while (_local_4 < this.iList.numChildren)
                {
                    _local_2 = (this.iList.getChildAt(_local_4) as MovieClip);
                    if (((_local_2.fData[this.filter] == _local_3[this.filter]) && (!(_local_2.fData.sType == _local_3.sType))))
                    {
                        _local_2.alpha = 1;
                        _local_2.mouseEnabled = true;
                        _local_2.mouseChildren = true;
                    }
                    else
                    {
                        _local_2.alpha = 0.3;
                        _local_2.mouseEnabled = false;
                        _local_2.mouseChildren = false;
                    };
                    _local_4++;
                };
            };
        }

        public function getListItemByiSel():MovieClip
        {
            var _local_2:MovieClip;
            var _local_1:int;
            _local_1 = 0;
            while (_local_1 < this.iList.numChildren)
            {
                _local_2 = MovieClip(this.iList.getChildAt(_local_1));
                if (_local_2.fData == this.iSel)
                {
                    return (_local_2);
                };
                _local_1++;
            };
            return (null);
        }

        public function getSelected():int
        {
            var _local_2:MovieClip;
            var _local_4:*;
            var _local_1:int;
            var _local_3:* = 0;
            while (_local_3 < this.iList.numChildren)
            {
                _local_2 = MovieClip(this.iList.getChildAt(_local_3));
                if (_local_2.sel)
                {
                    _local_1 = (_local_1 + 1);
                };
                _local_3++;
            };
            for (_local_4 in this.held)
            {
                _local_1 = (_local_1 + 1);
            };
            return (_local_1);
        }

        public function getSelectedItems():Array
        {
            var _local_2:MovieClip;
            var _local_4:*;
            var _local_1:Array = [];
            var _local_3:* = 0;
            while (_local_3 < this.iList.numChildren)
            {
                _local_2 = MovieClip(this.iList.getChildAt(_local_3));
                if (_local_2.sel)
                {
                    _local_1.push(_local_2.fData.ItemID);
                };
                _local_3++;
            };
            for (_local_4 in this.held)
            {
                _local_1.push(_local_4.ItemID);
            };
            return (_local_1);
        }

        override public function fClose():void
        {
            if (!this.closed)
            {
                this.closed = true;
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
                this.held = new Dictionary();
            };
            super.fClose();
        }

        private function buildSearch():void
        {
            if (this.searchBox != null)
            {
                return;
            };
            var _local_1:int = ((w - SEARCH_X) - 1);
            this.searchBox = new Sprite();
            this.searchBox.x = SEARCH_X;
            this.searchBox.y = 1;
            var _local_2:Graphics = this.searchBox.graphics;
            _local_2.lineStyle(1, 0x3A3A3A, 1, true);
            _local_2.beginFill(855309);
            _local_2.drawRoundRect(0, 0, _local_1, SEARCH_H, 12, 12);
            _local_2.endFill();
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
            this.tfSearch.multiline = false;
            this.tfSearch.wordWrap = false;
            this.tfSearch.maxChars = 40;
            this.tfSearch.defaultTextFormat = MailArt.fmt(11, 0xFFFFFF);
            this.tfSearch.text = "Wg";
            var _local_5:Number = (this.tfSearch.textHeight + 4);
            this.tfSearch.text = "";
            this.tfSearch.width = ((_local_1 - 8) - 20);
            this.tfSearch.height = _local_5;
            this.tfSearch.x = 8;
            this.tfSearch.y = Math.round(((SEARCH_H - _local_5) / 2));
            this.tfPlaceholder = MailArt.tf(11, 0x777777);
            this.tfPlaceholder.text = "Search items";
            this.tfPlaceholder.x = 8;
            this.tfPlaceholder.y = this.tfSearch.y;
            this.searchBox.addChild(this.tfSearch);
            this.searchBox.addChild(this.tfPlaceholder);
            addChild(this.searchBox);
            this.tfNone = MailArt.tf(12, 0x999999);
            this.tfNone.mouseEnabled = false;
            this.tfNone.visible = false;
            addChild(this.tfNone);
            this.tfSearch.addEventListener(Event.CHANGE, this.onSearchChange, false, 0, true);
            this.tfSearch.addEventListener(KeyboardEvent.KEY_DOWN, this.onSearchKey, false, 0, true);
            this.tfSearch.addEventListener(KeyboardEvent.KEY_UP, this.onSearchKey, false, 0, true);
            this.tfSearch.addEventListener(FocusEvent.FOCUS_IN, this.onSearchFocus, false, 0, true);
            this.tfSearch.addEventListener(FocusEvent.FOCUS_OUT, this.onSearchFocus, false, 0, true);
            SearchAssist.attach(getLayout().rootClass, this.searchBox, this.tfSearch, this.tfPlaceholder, _local_1, SEARCH_H, 855309);
            this.searchTimer = new Timer(150, 1);
            this.searchTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onSearchTimer, false, 0, true);
        }

        private function layoutSearch():void
        {
            if (this.searchBox == null)
            {
                return;
            };
            this.searchBox.visible = (this.tabs.numChildren <= 1);
            if (!this.searchBox.visible)
            {
                this.resetSearch();
            };
        }

        private function resetSearch():void
        {
            if (this.searchBox == null)
            {
                return;
            };
            if (this.searchTimer != null)
            {
                this.searchTimer.reset();
            };
            this.searchQ = "";
            if (this.tfSearch.length > 0)
            {
                this.tfSearch.text = "";
                this.tfSearch.dispatchEvent(new Event(Event.CHANGE));
            };
            this.updatePlaceholder();
        }

        private function showNone():void
        {
            if (this.tfNone == null)
            {
                return;
            };
            this.tfNone.text = (('No results for "' + this.searchQ) + '"');
            MailArt.cover(this.tfNone);
            MailArt.fit(this.tfNone, (w - 20));
            this.tfNone.x = Math.round(((w - this.tfNone.width) / 2));
            this.tfNone.y = Math.round((this.bgList.y + 30));
            this.tfNone.visible = true;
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

        private function onSearchFocus(_arg_1:FocusEvent):void
        {
            this.searchFocused = (_arg_1.type == FocusEvent.FOCUS_IN);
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
            this.fDraw(true, true);
            if (this.shadeO != null)
            {
                this.shadeListByTypeFilter(this.shadeO);
            };
        }

        private function drawBG():void
        {
            this.bgList.width = w;
            this.bgList.height = ((h - this.listMask.y) + 3);
            this.bgList.y = this.listMask.y;
            this.listMask.width = w;
            this.listMask.height = ((h - this.listMask.y) - 0);
            this.scr.b.height = ((this.listMask.height - (2 * this.scr.a2.height)) + 1);
            this.scr.hit.height = this.scr.b.height;
            this.scr.hit.alpha = 0;
            this.scr.a2.y = ((this.scr.b.y + this.scr.b.height) + this.scr.a2.height);
            this.scr.x = (w + 2);
            this.tMsg.x = Math.round(((this.bgList.width / 2) - (this.tMsg.width / 2)));
            this.tMsg.y = Math.round((this.bgList.y + ((this.bgList.height / 2) - (this.tMsg.height / 2))));
        }


    }
}//package 

