// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFLayoutMergeShop

package 
{
    import flash.display.MovieClip;
    import flash.display.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class LPFLayoutMergeShop extends LPFLayout 
    {

        public var iQty:int = 1;
        private var aSel:String = "";
        private var bSel:String = "";
        public var iSel:Object;
        public var eSel:Object;
        public var itemsInv:Array;
        public var itemsShop:Array;
        public var mergePanel:MovieClip;
        public var rootClass:MovieClip;

        public function LPFLayoutMergeShop():void
        {
            x = 0;
            y = 0;
            panels = [];
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_4:Object;
            var _local_5:MovieClip;
            this.rootClass = MovieClip(stage.getChildAt(0));
            fData = _arg_1.fData;
            sMode = _arg_1.sMode;
            if (("itemsInv" in fData))
            {
                this.itemsInv = fData.itemsInv;
            };
            if (("itemsShop" in fData))
            {
                this.itemsShop = fData.itemsShop;
            };
            _local_2 = _arg_1.r;
            var _local_3:* = "";
            x = _local_2.x;
            y = _local_2.y;
            w = _local_2.w;
            h = _local_2.h;
            _local_4 = {};
            _local_4.panel = new LPFPanelMergeShop();
            _local_3 = this.rootClass.world.shopinfo.sName;
            _local_4.fData = {
                "items":this.itemsShop,
                "itemsInv":this.itemsInv,
                "sName":_local_3,
                "objData":fData.objData
            };
            _local_4.r = {
                "x":10,
                "y":80,
                "w":940,
                "h":400
            };
            _local_4.isOpen = true;
            this.mergePanel = addPanel(_local_4);
            this.updatePreviewButtons();
            this.rootClass.dropStackBoost();
        }

        override public function fClose():void
        {
            var _local_2:Object;
            var _local_3:MovieClip;
            this.rootClass.dropStackReset();
            var _local_1:Array = panels.concat();
            panels.length = 0;
            for each (_local_2 in _local_1)
            {
                try
                {
                    _local_2.mc.fClose();
                }
                catch(ce:Error)
                {
                };
            };
            if (parent != null)
            {
                _local_3 = MovieClip(parent);
                _local_3.removeChild(this);
                _local_3.onClose();
            };
        }

        override protected function handleUpdate(_arg_1:Object):Object
        {
            var _local_3:Object;
            var _local_6:Array;
            var _local_7:*;
            var _local_8:Object;
            var _local_9:String;
            var _local_10:*;
            var _local_11:*;
            var _local_12:Object;
            var _local_2:Boolean;
            var _local_4:Object = this.iSel;
            var _local_5:Object;
            if (_arg_1.eventType == "sModeSet")
            {
                if (sMode != _arg_1.sModeBroadcast)
                {
                    sMode = _arg_1.sModeBroadcast;
                    this.iSel = null;
                    this.eSel = null;
                    _arg_1.iSel = this.iSel;
                    _local_6 = this.itemsInv;
                    if (sMode == "shopBuy")
                    {
                        _local_6 = this.itemsShop;
                    };
                    _arg_1.fData = {"list":_local_6};
                };
            };
            if (_arg_1.eventType == "listItemASel")
            {
                this.iQty = 1;
                this.iSel = null;
                this.aSel = _arg_1.fData.sType.toLowerCase();
                this.iSel = _arg_1.fData;
                _arg_1.fData = {
                    "iSel":this.iSel,
                    "oSel":_arg_1.fData
                };
                if (_local_4 == this.iSel)
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "refreshItems")
            {
            };
            if (_arg_1.eventType == "buyItem")
            {
                if (!LPFFrameQtySelector.commitActive())
                {
                    return (null);
                };
                _local_7 = ((this.iSel != null) ? this.iSel : this.eSel);
                if (_local_7 != null)
                {
                    _local_8 = this.rootClass.world.myAvatar.objData;
                    if (InvCat.isQuestLocked(_local_7, this.rootClass.world))
                    {
                        this.rootClass.MsgBox.notify("Item Locked: Quest Requirement not met.");
                    }
                    else
                    {
                        if (((InvCat.isToken(_local_7)) && (InvCat.tokenHave(_local_7, this.rootClass.world) < InvCat.tokenNeed(_local_7, this.iQty))))
                        {
                            this.rootClass.MsgBox.notify((((("You need " + InvCat.tokenNeed(_local_7, this.iQty)) + " x ") + InvCat.tokenName(_local_7, this.rootClass.world)) + "."));
                        }
                        else
                        {
                            if (((this.rootClass.isHouseItem(_local_7)) && (this.rootClass.world.myAvatar.houseitems.length >= _local_8.iHouseSlots)))
                            {
                                this.rootClass.MsgBox.notify("House Inventory Full!");
                            }
                            else
                            {
                                if (((!(this.rootClass.isHouseItem(_local_7))) && (InvCat.isFullFor(this.rootClass.world.myAvatar.items, _local_7, _local_8.iBagSlots, InvCat.freedBy(this.rootClass.world.myAvatar.items, _local_7, this.iQty)))))
                                {
                                    this.rootClass.MsgBox.notify(InvCat.fullMsg(_local_7));
                                }
                                else
                                {
                                    _local_9 = (("Are you sure you want to buy '" + _local_7.sName) + "'?");
                                    if (this.iQty > 1)
                                    {
                                        _local_9 = (((("Are you sure you want to buy " + String(this.iQty)) + "x '") + _local_7.sName) + "'?");
                                    };
                                    if (InvCat.isToken(_local_7))
                                    {
                                        _local_9 = (((((_local_9.substr(0, (_local_9.length - 1)) + " for ") + InvCat.tokenNeed(_local_7, this.iQty)) + " x ") + InvCat.tokenName(_local_7, this.rootClass.world)) + "?");
                                    };
                                    _local_10 = new ModalMC();
                                    _local_11 = {};
                                    _local_11.strBody = _local_9;
                                    _local_11.params = {
                                        "iSel":_local_7,
                                        "iQty":this.iQty
                                    };
                                    _local_11.callback = this.rootClass.world.sendBuyItemRequestWithQuantity;
                                    _local_11.glow = "white,medium";
                                    _local_11.greedy = true;
                                    this.rootClass.ui.ModalStack.addChild(_local_10);
                                    _local_10.init(_local_11);
                                };
                            };
                        };
                    };
                };
            };
            if (_arg_1.eventType == "sellItem")
            {
                if (!LPFFrameQtySelector.commitActive())
                {
                    return (null);
                };
                if (((!(this.iSel == null)) && (FavStore.has(this.iSel.ItemID))))
                {
                    FavStore.notifyLocked(this.rootClass, "selling");
                }
                else
                {
                    if (this.iSel != null)
                    {
                        _local_12 = this.iSel;
                    };
                    _local_10 = new ModalMC();
                    _local_11 = {};
                    _local_11.strBody = (("Are you sure you want to sell '" + _local_12.sName) + "'?");
                    _local_11.params = {"iSel":_local_12};
                    _local_11.callback = this.onSellRequest;
                    _local_11.glow = "white,medium";
                    this.rootClass.ui.ModalStack.addChild(_local_10);
                    _local_10.init(_local_11);
                };
            };
            if (_arg_1.eventType == "buyBagSlots")
            {
                _local_2 = true;
                this.rootClass.bagBuyLabel = this.rootClass.ui.mcPopup.currentLabel;
                this.rootClass.world.loadMovieFront(this.rootClass.bagSpace, "Inline Asset");
                this.fClose();
            };
            if (_arg_1.eventType == "helpAC")
            {
                _local_2 = true;
                this.rootClass.world.loadMovieFront("interface/goldAC5.swf", "Inline Asset");
            };
            this.updatePreviewButtons(_local_5);
            _local_4 = null;
            if (!_local_2)
            {
                return (_arg_1);
            };
            return (null);
        }

        private function updatePreviewButtons(_arg_1:Object=null, _arg_2:Object=null):void
        {
            var _local_3:Object = {};
            if (((!(_arg_1 == null)) && (!(_arg_2 == null))))
            {
                _local_3 = _arg_2;
            }
            else
            {
                _local_3.eventType = "previewButton1Update";
                _local_3.fData = {};
                _local_3.fData.sText = "";
                _local_3.sMode = "grey";
                _local_3.buttonNewEventType = "";
                if (sMode == "shopBuy")
                {
                    if (this.iSel != null)
                    {
                        if (!this.canMergeItem(this.iSel))
                        {
                            _local_3.fData.sText = "Missing Materials";
                            _local_3.buttonNewEventType = "";
                            _local_3.sMode = "label";
                        }
                        else
                        {
                            _local_3.fData.sText = "Buy";
                            _local_3.buttonNewEventType = "buyItem";
                            _local_3.sMode = "red";
                        };
                    }
                    else
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                    };
                };
                if (sMode == "shopSell")
                {
                    if (this.iSel != null)
                    {
                        _local_3.fData.sText = "Sell";
                        _local_3.buttonNewEventType = "sellItem";
                        _local_3.sMode = "red";
                    }
                    else
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                    };
                };
            };
            notifyByEventType(_local_3);
        }

        private function onSellRequest(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.sendSellItemRequest(_arg_1.iSel);
            };
        }

        private function canMerge(_arg_1:Object):Boolean
        {
            var _local_2:int;
            var _local_3:Object;
            var _local_4:Object;
            if (_arg_1 == null)
            {
                return (true);
            };
            if (((InvCat.isToken(_arg_1)) && (InvCat.tokenHave(_arg_1, this.rootClass.world) < int(_arg_1.TokQty))))
            {
                return (false);
            };
            if (_arg_1.turnin == null)
            {
                return (true);
            };
            _local_2 = 0;
            while (_local_2 < _arg_1.turnin.length)
            {
                _local_3 = _arg_1.turnin[_local_2];
                _local_4 = this.rootClass.world.invTree[_local_3.ItemID];
                if (((_local_4 == null) || (int(_local_4.iQty) < int(_local_3.iQty))))
                {
                    return (false);
                };
                _local_2++;
            };
            return (true);
        }

        public function canMergeItem(_arg_1:Object):Boolean
        {
            return (this.canMerge(_arg_1));
        }

        public function getTabStates(_arg_1:Object=null):Array
        {
            var _local_3:Object;
            var _local_2:Array = [{
                "sTag":"Show All",
                "icon":"iipack",
                "state":-1,
                "filter":"*",
                "mc":{}
            }, {
                "sTag":"Show only weapons",
                "icon":"iwsword",
                "state":-1,
                "filter":"Weapon",
                "mc":{}
            }, {
                "sTag":"Show only classes",
                "icon":"iiclass",
                "state":-1,
                "filter":"cl",
                "mc":{}
            }, {
                "sTag":"Show only armor",
                "icon":"iwarmor",
                "state":-1,
                "filter":"ar",
                "mc":{}
            }, {
                "sTag":"Show only helms",
                "icon":"iihelm",
                "state":-1,
                "filter":"he",
                "mc":{}
            }, {
                "sTag":"Show only capes",
                "icon":"iicape",
                "state":-1,
                "filter":"ba",
                "mc":{}
            }, {
                "sTag":"Show only pets",
                "icon":"iipet",
                "state":-1,
                "filter":"pe",
                "mc":{}
            }, {
                "sTag":"Show only amulets",
                "icon":"iin1",
                "state":-1,
                "filter":"am",
                "mc":{}
            }, {
                "sTag":"Show only items",
                "icon":"iibag",
                "state":-1,
                "filter":"it",
                "mc":{}
            }, {
                "sTag":"Show only house items",
                "icon":"ihhouse",
                "state":-1,
                "filter":"houseitems",
                "mc":{}
            }];
            if (_arg_1 != null)
            {
                for each (_local_3 in _local_2)
                {
                    if (_local_3.filter == _arg_1.sES)
                    {
                        return ([_local_3]);
                    };
                };
                return ([_local_2[0]]);
            };
            return (_local_2);
        }


    }
}//package 

