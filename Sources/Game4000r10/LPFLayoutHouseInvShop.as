// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFLayoutHouseInvShop

package 
{
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class LPFLayoutHouseInvShop extends LPFLayout 
    {

        public var iQty:int = 1;
        private var aSel:String = "";
        private var bSel:String = "";
        public var iSel:Object;
        public var eSel:Object;
        public var shopinfo:Object;
        public var itemsInv:Array;
        public var itemsShop:Array;
        public var multiPanel:MovieClip;
        public var splitPanel:MovieClip;
        public var previewPanel:MovieClip;
        public var rootClass:MovieClip;

        public function LPFLayoutHouseInvShop():void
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
            if (("shopinfo" in fData))
            {
                this.shopinfo = fData.shopinfo;
            };
            _local_2 = _arg_1.r;
            var _local_3:* = "";
            x = _local_2.x;
            y = _local_2.y;
            w = _local_2.w;
            h = _local_2.h;
            tempFill();
            _local_4 = {};
            _local_4.panel = new LPFPanelListShopInvB();
            _local_3 = "House Inventory";
            _local_4.fData = {
                "items":this.itemsInv,
                "sName":_local_3
            };
            _local_4.r = {
                "x":322,
                "y":3,
                "w":316,
                "h":495
            };
            _local_4.closeType = "hide";
            _local_4.hideDir = "right";
            _local_4.hidePad = 3;
            _local_4.isOpen = false;
            this.splitPanel = addPanel(_local_4);
            this.splitPanel.visible = false;
            this.splitPanel.fHide();
            _local_4 = {};
            _local_4.panel = new LPFPanelHousePreview();
            _local_3 = "Preview";
            _local_4.fData = {"sName":_local_3};
            _local_4.r = {
                "x":322,
                "y":78,
                "w":316,
                "h":420
            };
            _local_4.closeType = "hide";
            _local_4.xBuffer = 3;
            _local_4.showDragonLeft = true;
            _local_4.isOpen = false;
            this.previewPanel = addPanel(_local_4);
            this.previewPanel.visible = false;
            this.previewPanel.addEventListener(Event.ENTER_FRAME, this.previewPanelEF, false, 0, true);
            _local_4 = {};
            _local_4.panel = new LPFPanelListShopInvA();
            _local_3 = ((sMode.toLowerCase().indexOf("shop") > -1) ? this.rootClass.world.shopinfo.sName : "House Inventory");
            _local_4.fData = {
                "items":((this.itemsShop != null) ? this.itemsShop : this.itemsInv),
                "itemsInv":this.itemsInv,
                "objData":fData.objData,
                "sName":_local_3
            };
            if (this.shopinfo != null)
            {
                _local_4.fData.shopinfo = this.shopinfo;
            };
            _local_4.r = {
                "x":641,
                "y":3,
                "w":316,
                "h":495
            };
            _local_4.closeType = "close";
            _local_4.showDragonRight = true;
            _local_4.isOpen = true;
            this.multiPanel = addPanel(_local_4);
            this.updatePreviewButtons();
            this.rootClass.dropStackBoost();
        }

        override public function fClose():void
        {
            var _local_2:Object;
            var _local_3:MovieClip;
            this.rootClass.dropStackReset();
            this.previewPanel.removeEventListener(Event.ENTER_FRAME, this.previewPanelEF);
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
            var _local_8:Array;
            var _local_9:*;
            var _local_10:Object;
            var _local_11:String;
            var _local_12:*;
            var _local_13:*;
            var _local_14:Object;
            var _local_2:Boolean;
            var _local_4:Object = this.iSel;
            var _local_5:Object = this.eSel;
            var _local_6:Object;
            var _local_7:Object;
            if (((!(this.iSel == null)) && (!(this.eSel == null))))
            {
                this.previewPanel.bg.tTitle.text = "Create";
            }
            else
            {
                this.previewPanel.bg.tTitle.text = "Preview";
            };
            if (_arg_1.eventType == "equipHouse")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    if (this.iSel != null)
                    {
                        this.rootClass.world.equipHouse(this.iSel);
                        this.splitPanel.fHide();
                        this.previewPanel.fHide();
                    };
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "sModeSet")
            {
                if (sMode != _arg_1.sModeBroadcast)
                {
                    sMode = _arg_1.sModeBroadcast;
                    this.iSel = null;
                    this.eSel = null;
                    _arg_1.iSel = this.iSel;
                    _local_8 = this.itemsInv;
                    if (sMode == "shopBuy")
                    {
                        _local_8 = this.itemsShop;
                    };
                    _arg_1.fData = {"list":_local_8};
                    this.splitPanel.fHide();
                    this.previewPanel.fHide();
                };
            };
            if (_arg_1.eventType == "listItemASel")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    this.iQty = 1;
                    this.eSel = null;
                    this.iSel = _arg_1.fData;
                    this.aSel = _arg_1.fData.sType.toLowerCase();
                    this.bSel = "";
                    _arg_1.fData = {
                        "iSel":this.iSel,
                        "eSel":this.eSel,
                        "oSel":_arg_1.fData
                    };
                    this.previewPanel.fShow();
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "listItemBSel")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    _local_3 = this.rootClass.copyObj(_arg_1);
                    _local_3.eventType = "listItemBSolo";
                    _local_3.fData = {
                        "iSel":_local_3.fData,
                        "eSel":null
                    };
                    this.iSel = null;
                    this.bSel = _arg_1.fData.sType.toLowerCase();
                    this.iSel = _arg_1.fData;
                    _arg_1.fData = {
                        "iSel":this.iSel,
                        "eSel":this.eSel
                    };
                    if (((!(_local_4 == this.iSel)) || (!(_local_5 == this.eSel))))
                    {
                        notifyByEventType(_local_3);
                    };
                    this.previewPanel.fShow();
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "refreshItems")
            {
                if (this.itemsInv.indexOf(this.iSel) == -1)
                {
                    this.iSel = null;
                };
                if (this.itemsInv.indexOf(this.eSel) == -1)
                {
                    this.eSel = null;
                };
                _arg_1.fData = {
                    "iSel":this.iSel,
                    "eSel":this.eSel
                };
                if (("sInstruction" in _arg_1))
                {
                    if (_arg_1.sInstruction == "closeWindows")
                    {
                        this.splitPanel.fHide();
                        this.previewPanel.fHide();
                    };
                    if (_arg_1.sInstruction == "previewEquipOnly")
                    {
                        this.splitPanel.fHide();
                        if (((!(this.iSel == null)) && (!(this.iSel.bEquip == 1))))
                        {
                            _local_6 = {};
                            _local_6.eventType = "previewButton1Update";
                            _local_6.fData = {};
                            _local_6.fData.sText = "Equip";
                            _local_6.sMode = "red";
                            _local_6.r = {
                                "x":-1,
                                "y":-40,
                                "w":-1,
                                "h":-1
                            };
                            _local_6.buttonNewEventType = "equipItem";
                            _local_7 = {};
                            _local_7.eventType = "previewButton2Update";
                            _local_7.fData = {};
                            _local_7.fData.sText = "";
                            _local_7.sMode = "grey";
                            _local_7.r = {
                                "x":173,
                                "y":-40,
                                "w":-1,
                                "h":-1
                            };
                        }
                        else
                        {
                            this.previewPanel.fHide();
                        };
                    };
                };
                if (((this.iSel == null) && (this.eSel == null)))
                {
                    this.splitPanel.fHide();
                    this.previewPanel.fHide();
                };
            };
            if (_arg_1.eventType == "refreshShop")
            {
                this.rootClass.world.sendReloadShopRequest(this.shopinfo.ShopID);
                _local_2 = true;
            };
            if (_arg_1.eventType == "showItemListB")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    this.splitPanel.fShow();
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "showItemListBNoBtns")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    _local_6 = {};
                    _local_6.eventType = "previewButton1Update";
                    _local_6.fData = {};
                    _local_6.fData.sText = "";
                    _local_7 = {};
                    _arg_1.eventType = "showItemListB";
                    this.splitPanel.fShow();
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "buyItem")
            {
                if (!LPFFrameQtySelector.commitActive())
                {
                    return (null);
                };
                _local_9 = ((this.iSel != null) ? this.iSel : this.eSel);
                if (_local_9 != null)
                {
                    if (_local_9.iCost <= 0)
                    {
                        _local_10 = {
                            "accept":true,
                            "iSel":_local_9,
                            "iQty":this.iQty
                        };
                        this.rootClass.world.sendBuyItemRequestWithQuantity(_local_10);
                    }
                    else
                    {
                        _local_11 = (("Are you sure you want to buy '" + _local_9.sName) + "'?");
                        if (this.iQty > 1)
                        {
                            _local_11 = (((("Are you sure you want to buy " + String(this.iQty)) + "x '") + _local_9.sName) + "'?");
                        };
                        _local_12 = new ModalMC();
                        _local_13 = {};
                        _local_13.strBody = _local_11;
                        _local_13.params = {
                            "iSel":_local_9,
                            "iQty":this.iQty
                        };
                        _local_13.callback = this.rootClass.world.sendBuyItemRequestWithQuantity;
                        _local_13.glow = "white,medium";
                        _local_13.greedy = false;
                        this.rootClass.ui.ModalStack.addChild(_local_12);
                        _local_12.init(_local_13);
                    };
                };
            };
            if (_arg_1.eventType == "sellItem")
            {
                if (!LPFFrameQtySelector.commitActive())
                {
                    return (null);
                };
                if (this.iSel != null)
                {
                    _local_14 = this.iSel;
                }
                else
                {
                    if (this.eSel != null)
                    {
                        _local_14 = this.eSel;
                    };
                };
                if (((!(_local_14 == null)) && (FavStore.has(_local_14.ItemID))))
                {
                    FavStore.notifyLocked(this.rootClass, "selling");
                }
                else
                {
                    if (((((_local_14.bEquip) && (!(_local_14.sType == "Floor Item"))) && (!(_local_14.sType == "Wall Item"))) || (_local_14.bEquip >= _local_14.iQty)))
                    {
                        if (((_local_14.sType == "Floor Item") || (_local_14.sType == "Wall Item")))
                        {
                            this.rootClass.MsgBox.notify("Item is currently placed in your house!");
                        }
                        else
                        {
                            this.rootClass.MsgBox.notify("Item is currently equipped!");
                        };
                    }
                    else
                    {
                        if (((((_local_14.bCoins == 1) && (_local_14.iHrs == null)) && (!(_local_14.ItemID == 8939))) && (!(_local_14.iCost == 0))))
                        {
                            this.rootClass.MsgBox.notify("Cannot be sold, free storage in your bank!");
                        }
                        else
                        {
                            if ((((_local_14) && (_local_14.hasOwnProperty("sMeta"))) && (_local_14.sMeta.toString().indexOf("NoSell") > -1)))
                            {
                                this.rootClass.MsgBox.notify("This item cannot be sold!");
                            }
                            else
                            {
                                _local_11 = (("Are you sure you want to sell '" + _local_14.sName) + "'?");
                                if (this.iQty > 1)
                                {
                                    _local_11 = (((("Are you sure you want to sell " + String(this.iQty)) + "x '") + _local_14.sName) + "'?");
                                };
                                _local_12 = new ModalMC();
                                _local_13 = {};
                                _local_13.strBody = _local_11;
                                _local_13.params = {
                                    "iSel":_local_14,
                                    "iQty":this.iQty
                                };
                                _local_13.callback = this.rootClass.world.sendSellItemRequestWithQuantity;
                                _local_13.glow = "white,medium";
                                _local_13.greedy = false;
                                this.rootClass.ui.ModalStack.addChild(_local_12);
                                _local_12.init(_local_13);
                            };
                        };
                    };
                };
            };
            if (_arg_1.eventType == "buyBagSlots")
            {
                _local_2 = true;
                this.rootClass.bagBuyLabel = this.rootClass.ui.mcPopup.currentLabel;
                this.rootClass.world.loadMovieFront(this.rootClass.bagSpace, "Inline Asset");
                this.fClose();
            };
            if (_arg_1.eventType == "toggleHouseInventory")
            {
                if (!this.rootClass.world.uiLock)
                {
                    this.rootClass.ui.mcPopup.fOpen("Inventory");
                };
            };
            if (_arg_1.eventType == "helpAC")
            {
                _local_2 = true;
                this.rootClass.world.loadMovieFront("interface/goldAC5.swf", "Inline Asset");
            };
            this.updatePreviewButtons(_local_6, _local_7);
            _local_4 = null;
            _local_5 = null;
            if (!_local_2)
            {
                return (_arg_1);
            };
            return (null);
        }

        private function updatePreviewButtons(_arg_1:Object=null, _arg_2:Object=null):void
        {
            var _local_3:Object = {};
            var _local_4:Object = {};
            if (((!(_arg_1 == null)) && (!(_arg_2 == null))))
            {
                _local_3 = _arg_1;
                _local_4 = _arg_2;
            }
            else
            {
                _local_3.eventType = "previewButton1Update";
                _local_3.fData = {};
                _local_3.fData.sText = "";
                _local_3.sMode = "grey";
                _local_3.r = {
                    "x":46,
                    "y":-40,
                    "w":-1,
                    "h":-1
                };
                _local_3.buttonNewEventType = "";
                _local_4.eventType = "previewButton2Update";
                _local_4.fData = {};
                _local_4.fData.sText = "";
                _local_4.sMode = "grey";
                _local_4.r = {
                    "x":173,
                    "y":-40,
                    "w":-1,
                    "h":-1
                };
                _local_4.buttonNewEventType = "";
                if (sMode == "inventory")
                {
                    if (((this.iSel == null) && (this.eSel == null)))
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                        _local_4.fData.sText = "";
                        _local_4.buttonNewEventType = "";
                    }
                    else
                    {
                        if (this.iSel != null)
                        {
                            if (this.iSel.sES == "ho")
                            {
                                if (this.iSel.bEquip != 1)
                                {
                                    _local_4.fData.sText = "Equip";
                                    _local_4.buttonNewEventType = "equipHouse";
                                };
                                _local_4.sMode = "red";
                            };
                        };
                    };
                };
                if (sMode == "shopBuy")
                {
                    if (((this.iSel == null) && (this.eSel == null)))
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                        _local_4.fData.sText = "";
                        _local_4.buttonNewEventType = "";
                    }
                    else
                    {
                        if (((!(this.iSel == null)) && (!(this.eSel == null))))
                        {
                            _local_3.fData.sText = "";
                            _local_3.buttonNewEventType = "";
                            _local_4.fData.sText = "Enhance!";
                            _local_4.buttonNewEventType = "enhanceItem";
                            _local_4.sMode = "red";
                        }
                        else
                        {
                            if (this.eSel != null)
                            {
                                _local_3.fData.sText = "Buy and Hold";
                                _local_3.buttonNewEventType = "buyItem";
                                _local_4.fData.sText = "Apply Now";
                                _local_4.buttonNewEventType = "showItemListBNoBtns";
                                _local_4.sMode = "red";
                            }
                            else
                            {
                                if (this.iSel != null)
                                {
                                    if (((("bLimited" in this.shopinfo) && (this.shopinfo.bLimited)) && (this.iSel.iQtyRemain <= 0)))
                                    {
                                        _local_3.fData.sText = "";
                                        _local_3.buttonNewEventType = "";
                                        _local_4.fData.sText = "Sold Out!";
                                        _local_4.buttonNewEventType = "none";
                                        _local_4.sMode = "grey";
                                    }
                                    else
                                    {
                                        _local_3.fData.sText = "";
                                        _local_3.buttonNewEventType = "";
                                        _local_4.fData.sText = "Buy";
                                        _local_4.buttonNewEventType = "buyItem";
                                        _local_4.sMode = "red";
                                    };
                                };
                            };
                        };
                    };
                };
                if (sMode == "shopSell")
                {
                    if (((this.iSel == null) && (this.eSel == null)))
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                        _local_4.fData.sText = "";
                        _local_4.buttonNewEventType = "";
                    }
                    else
                    {
                        _local_3.fData.sText = "";
                        _local_3.buttonNewEventType = "";
                        _local_4.fData.sText = "Sell";
                        _local_4.buttonNewEventType = "sellItem";
                        _local_4.sMode = "red";
                    };
                };
            };
            notifyByEventType(_local_3);
            notifyByEventType(_local_4);
        }

        private function onSellRequest(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.sendSellItemRequest(_arg_1.iSel);
            };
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
                "sTag":"Show only houses",
                "icon":"ihhouse",
                "state":-1,
                "filter":"House",
                "mc":{}
            }, {
                "sTag":"Show only walls",
                "icon":"ihwall",
                "state":-1,
                "filter":"Wall Item",
                "mc":{}
            }, {
                "sTag":"Show only floors",
                "icon":"ihfloor",
                "state":-1,
                "filter":"Floor Item",
                "mc":{}
            }];
            if (_arg_1 != null)
            {
                for each (_local_3 in _local_2)
                {
                    if (_local_3.filter == _arg_1.sType)
                    {
                        return ([_local_3]);
                    };
                };
                return ([_local_2[0]]);
            };
            return (_local_2);
        }

        private function previewPanelEF(_arg_1:Event):void
        {
            var _local_2:Number = this.previewPanel.x;
            var _local_3:Number = ((this.splitPanel.x - this.previewPanel.w) - this.previewPanel.xBuffer);
            var _local_4:Number = (_local_3 - _local_2);
            if (((_local_4 > 20) || (this.splitPanel.visible)))
            {
                this.previewPanel.x = ((this.splitPanel.x - this.previewPanel.w) - this.previewPanel.xBuffer);
            };
        }


    }
}//package 

