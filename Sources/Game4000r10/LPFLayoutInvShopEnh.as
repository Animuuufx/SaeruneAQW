// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFLayoutInvShopEnh

package 
{
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class LPFLayoutInvShopEnh extends LPFLayout 
    {

        private var aSel:String = "";
        private var bSel:String = "";
        public var iQty:int = 1;
        public var iSel:Object;
        public var eSel:Object;
        public var shopinfo:Object;
        public var itemsInv:Array;
        public var itemsShop:Array;
        public var multiPanel:MovieClip;
        public var splitPanel:MovieClip;
        public var previewPanel:MovieClip;
        public var rootClass:MovieClip;

        public function LPFLayoutInvShopEnh():void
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
            var _local_6:DisplayObject;
            if (((!(stage == null)) && (stage.numChildren > 0)))
            {
                this.rootClass = MovieClip(stage.getChildAt(0));
            }
            else
            {
                if (parent != null)
                {
                    _local_6 = parent;
                    while (((!(_local_6 == null)) && (!(_local_6.parent == null))))
                    {
                        _local_6 = _local_6.parent;
                    };
                    this.rootClass = (_local_6 as MovieClip);
                };
            };
            if (this.rootClass == null)
            {
                trace(((("[UI] ERR LPFLayoutInvShopEnh.fOpen: cannot find rootClass, stage: " + (!(stage == null))) + ", parent: ") + (!(parent == null))));
                return;
            };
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
            _local_3 = "EnhInventory";
            _local_4.fData = {
                "items":this.itemsInv,
                "sName":_local_3
            };
            _local_4.r = {
                "x":((957 - LPFFrameInvAQ.LIST_W) - 319),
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
            _local_4.panel = new LPFPanelPreview();
            _local_3 = "Preview";
            _local_4.fData = {"sName":_local_3};
            _local_4.r = {
                "x":((957 - LPFFrameInvAQ.LIST_W) - 319),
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
            _local_4.panel = ((sMode == "inventory") ? new LPFPanelInvAQ() : new LPFPanelShopAQ());
            _local_3 = ((((sMode.toLowerCase().indexOf("shop") > -1) && (!(this.rootClass.world == null))) && (!(this.rootClass.world.shopinfo == null))) ? this.rootClass.world.shopinfo.sName : "Inventory");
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
                "x":(957 - LPFFrameInvAQ.LIST_W),
                "y":3,
                "w":LPFFrameInvAQ.LIST_W,
                "h":495
            };
            _local_4.closeType = "close";
            _local_4.showDragonRight = true;
            _local_4.isOpen = true;
            this.multiPanel = addPanel(_local_4);
            this.updatePreviewButtons();
            if (((!(this.rootClass == null)) && (!(this.rootClass.dropStackBoost == null))))
            {
                this.rootClass.dropStackBoost();
            };
        }

        override public function fClose():void
        {
            var _local_2:Object;
            var _local_3:MovieClip;
            if (this.rootClass != null)
            {
                this.rootClass.dropStackReset();
            };
            if (this.previewPanel != null)
            {
                this.previewPanel.removeEventListener(Event.ENTER_FRAME, this.previewPanelEF);
            };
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
            var _local_10:Boolean;
            var _local_11:Object;
            var _local_12:String;
            var _local_13:*;
            var _local_14:*;
            var _local_15:String;
            var _local_16:int;
            var _local_17:String;
            var _local_18:Object;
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
                    this.iSel = null;
                    this.aSel = _arg_1.fData.sType.toLowerCase();
                    this.bSel = "";
                    if (this.aSel == "enhancement")
                    {
                        this.eSel = _arg_1.fData;
                    }
                    else
                    {
                        this.iSel = _arg_1.fData;
                    };
                    if (_arg_1.fData.sType.toLowerCase() == "enhancement")
                    {
                        _arg_1.tabStates = this.getTabStates(_arg_1.fData);
                    }
                    else
                    {
                        _arg_1.tabStates = this.getTabStates({"sES":"enh"});
                    };
                    _arg_1.fData = {
                        "iSel":this.iSel,
                        "eSel":this.eSel,
                        "oSel":_arg_1.fData
                    };
                    this.splitPanel.fHide();
                    this.previewPanel.fShow();
                    if (((!(this.iSel == null)) && (this.eSel == null)))
                    {
                        this.splitPanel.bg.tTitle.text = "Select Enhancement to Apply";
                    };
                    if (((this.iSel == null) && (!(this.eSel == null))))
                    {
                        this.splitPanel.bg.tTitle.text = ((sMode == "shopBuy") ? "Select Items to Enhance" : "Select Item to Enhance");
                    };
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
                    if (_arg_1.fData.sType.toLowerCase() == "enhancement")
                    {
                        _local_3.fData = {
                            "iSel":null,
                            "eSel":_local_3.fData
                        };
                    }
                    else
                    {
                        _local_3.fData = {
                            "iSel":_local_3.fData,
                            "eSel":null
                        };
                    };
                    if (this.bSel == "enhancement")
                    {
                        this.eSel = null;
                    }
                    else
                    {
                        if (this.bSel != "")
                        {
                            this.iSel = null;
                        };
                    };
                    this.bSel = _arg_1.fData.sType.toLowerCase();
                    if (this.bSel == "enhancement")
                    {
                        this.eSel = _arg_1.fData;
                    }
                    else
                    {
                        this.iSel = _arg_1.fData;
                    };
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
                if (((this.itemsInv.indexOf(this.iSel) == -1) && (!((((!(this.rootClass.world == null)) && (!(this.rootClass.world.myAvatar == null))) && (!(this.rootClass.world.myAvatar.houseitems == null))) && (this.rootClass.world.myAvatar.houseitems.indexOf(this.iSel) > -1)))))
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
            if (_arg_1.eventType == "showEnhListForItem")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    this.splitPanel.bg.tTitle.text = "Choose an Enhancement";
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
            if (((_arg_1.eventType == "equipItem") || (_arg_1.eventType == "unequipItem")))
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    if (this.iSel != null)
                    {
                        if (((this.iSel.sES == "Weapon") && (_arg_1.eventType == "unequipItem")))
                        {
                            if (this.rootClass.world.myAvatar.getItemByID(156) != null)
                            {
                                this.rootClass.toggleItemEquip(this.rootClass.world.myAvatar.getItemByID(156));
                                this.splitPanel.fHide();
                                this.previewPanel.fHide();
                            }
                            else
                            {
                                this.rootClass.MsgBox.notify("Selected Item cannot be unequipped!");
                            };
                        }
                        else
                        {
                            if (((this.rootClass.toggleItemEquip(this.iSel)) && (_arg_1.eventType == "equipItem")))
                            {
                                this.splitPanel.fHide();
                                this.previewPanel.fHide();
                            };
                        };
                    };
                }
                else
                {
                    _local_2 = true;
                };
            };
            if (_arg_1.eventType == "consumePotion")
            {
                if (((this.iSel.bEquip == 1) || (this.rootClass.toggleItemEquip(this.iSel))))
                {
                    this.rootClass.equipPotionOnSeia = true;
                    this.splitPanel.fHide();
                    this.previewPanel.fHide();
                };
            };
            if (_arg_1.eventType == "enhanceItem")
            {
                if (!this.rootClass.isGreedyModalInStack())
                {
                    if (((!(this.iSel == null)) && (!(this.eSel == null))))
                    {
                        this.rootClass.tryEnhance(this.splitPanel.frames[2].mc.getSelectedItems(), this.eSel, (sMode == "shopBuy"));
                    };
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
                    _local_10 = InvCat.isToken(_local_9);
                    if (InvCat.isQuestLocked(_local_9, this.rootClass.world))
                    {
                        this.rootClass.MsgBox.notify("Item Locked: Quest Requirement not met.");
                    }
                    else
                    {
                        if (((_local_10) && (InvCat.tokenHave(_local_9, this.rootClass.world) < InvCat.tokenNeed(_local_9, this.iQty))))
                        {
                            this.rootClass.MsgBox.notify((((("You need " + InvCat.tokenNeed(_local_9, this.iQty)) + " x ") + InvCat.tokenName(_local_9, this.rootClass.world)) + "."));
                        }
                        else
                        {
                            if (((_local_9.iCost <= 0) && (!(_local_10))))
                            {
                                _local_11 = {
                                    "accept":true,
                                    "iSel":_local_9,
                                    "iQty":this.iQty
                                };
                                this.rootClass.world.sendBuyItemRequestWithQuantity(_local_11);
                            }
                            else
                            {
                                _local_12 = (("Are you sure you want to buy '" + _local_9.sName) + "'?");
                                if (this.iQty > 1)
                                {
                                    _local_12 = (((("Are you sure you want to buy " + String(this.iQty)) + "x '") + _local_9.sName) + "'?");
                                };
                                if (_local_10)
                                {
                                    _local_15 = InvCat.tokenName(_local_9, this.rootClass.world);
                                    _local_16 = InvCat.tokenNeed(_local_9, this.iQty);
                                    _local_12 = ((((("Are you sure you want to buy '" + _local_9.sName) + "' for ") + _local_16) + " x ") + _local_15);
                                    if (this.iQty > 1)
                                    {
                                        _local_12 = ((((((("Are you sure you want to buy " + String(this.iQty)) + "x '") + _local_9.sName) + "' for ") + _local_16) + " x ") + _local_15);
                                    };
                                    if (_local_9.iCost > 0)
                                    {
                                        _local_12 = (_local_12 + ((" and " + this.rootClass.strNumWithCommas(((_local_9.bCoins == 1) ? _local_9.iCost : Math.ceil(((_local_9.iCost / Math.max(1, Number(_local_9.iQty))) * this.iQty))))) + ((_local_9.bCoins == 1) ? " AC" : " gold")));
                                    };
                                    _local_12 = (_local_12 + "?");
                                };
                                _local_13 = new ModalMC();
                                _local_14 = {};
                                _local_14.strBody = _local_12;
                                _local_14.params = {
                                    "iSel":_local_9,
                                    "iQty":this.iQty
                                };
                                _local_14.callback = this.rootClass.world.sendBuyItemRequestWithQuantity;
                                _local_14.glow = "white,medium";
                                _local_14.greedy = false;
                                this.rootClass.ui.ModalStack.addChild(_local_13);
                                _local_13.init(_local_14);
                            };
                        };
                    };
                };
            };
            if (_arg_1.eventType == "useItem")
            {
                if (this.iSel != null)
                {
                    _local_17 = String(this.iSel.sLink).toLowerCase();
                    if (((_local_17 == "elixir") || (_local_17 == "tonic")))
                    {
                        this.rootClass.world.sendUseItemRequest(this.iSel);
                        this.rootClass.mixer.playSound("Good");
                    }
                    else
                    {
                        this.rootClass.world.tryUseItem(this.iSel);
                    };
                    this.splitPanel.fHide();
                    this.previewPanel.fHide();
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
                    _local_18 = this.iSel;
                }
                else
                {
                    if (this.eSel != null)
                    {
                        _local_18 = this.eSel;
                    };
                };
                if (((!(_local_18 == null)) && (FavStore.has(_local_18.ItemID))))
                {
                    FavStore.notifyLocked(this.rootClass, "selling");
                }
                else
                {
                    if (((((_local_18.bEquip) && (!(_local_18.sType == "Floor Item"))) && (!(_local_18.sType == "Wall Item"))) || (_local_18.bEquip >= _local_18.iQty)))
                    {
                        if (((_local_18.sType == "Floor Item") || (_local_18.sType == "Wall Item")))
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
                        if (((((_local_18.bCoins == 1) && (_local_18.iHrs == null)) && (!(_local_18.ItemID == 8939))) && (!(_local_18.iCost == 0))))
                        {
                            this.rootClass.MsgBox.notify("Cannot be sold, free storage in your bank!");
                        }
                        else
                        {
                            if ((((_local_18) && (_local_18.hasOwnProperty("sMeta"))) && (_local_18.sMeta.toString().indexOf("NoSell") > -1)))
                            {
                                this.rootClass.MsgBox.notify("This item cannot be sold!");
                            }
                            else
                            {
                                _local_12 = (("Are you sure you want to sell '" + _local_18.sName) + "'?");
                                if (this.iQty > 1)
                                {
                                    _local_12 = (((("Are you sure you want to sell " + String(this.iQty)) + "x '") + _local_18.sName) + "'?");
                                };
                                _local_13 = new ModalMC();
                                _local_14 = {};
                                _local_14.strBody = _local_12;
                                _local_14.params = {
                                    "iSel":_local_18,
                                    "iQty":this.iQty
                                };
                                _local_14.callback = this.rootClass.world.sendSellItemRequestWithQuantity;
                                _local_14.glow = "white,medium";
                                _local_14.greedy = false;
                                this.rootClass.ui.ModalStack.addChild(_local_13);
                                _local_13.init(_local_14);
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
                    this.rootClass.ui.mcPopup.fOpen("HouseInventory");
                };
            };
            if (_arg_1.eventType == "helpAC")
            {
                _local_2 = true;
                this.rootClass.world.loadMovieFront("interface/goldAC5.swf", "Inline Asset");
            };
            if (_arg_1.eventType == "hideItem")
            {
                if (this.rootClass.world.coolDown("unwearItem"))
                {
                    this.rootClass.sfc.sendXtMessage("zm", "unwearItem", [this.iSel.sES], "str", this.rootClass.world.curRoom);
                };
                this.splitPanel.fHide();
                this.previewPanel.fHide();
            };
            if (_arg_1.eventType == "showItem")
            {
                if (((this.iSel.bUpg == 1) && (!(this.rootClass.world.myAvatar.isUpgraded()))))
                {
                    this.rootClass.showUpgradeWindow();
                }
                else
                {
                    if (this.rootClass.world.coolDown("wearItem"))
                    {
                        this.rootClass.sfc.sendXtMessage("zm", "wearItem", [this.iSel.ItemID], "str", this.rootClass.world.curRoom);
                    };
                    this.splitPanel.fHide();
                    this.previewPanel.fHide();
                };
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
            var _local_6:Object;
            var _local_8:String;
            var _local_9:String;
            var _local_10:Boolean;
            var _local_3:Object = {};
            var _local_4:Object = {};
            var _local_5:Object = {};
            var _local_7:Boolean;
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
                        if (((!(this.iSel == null)) && (!(this.eSel == null))))
                        {
                            _local_3.fData.sText = "Enhance!";
                            _local_3.buttonNewEventType = "enhanceItem";
                            _local_3.sMode = "red";
                            if (this.iSel.bEquip == 1)
                            {
                                _local_4.fData.sText = "Unequip";
                                _local_4.buttonNewEventType = "unequipItem";
                            }
                            else
                            {
                                _local_4.fData.sText = "Equip";
                                _local_4.buttonNewEventType = "equipItem";
                                if (_local_3.sMode != "red")
                                {
                                    _local_4.sMode = "red";
                                };
                            };
                        }
                        else
                        {
                            if (this.eSel != null)
                            {
                                _local_3.fData.sText = "";
                                _local_3.buttonNewEventType = "";
                                _local_4.fData.sText = "Apply Now";
                                _local_4.buttonNewEventType = "showItemListB";
                                _local_4.sMode = "red";
                            }
                            else
                            {
                                if (this.iSel != null)
                                {
                                    if (["Weapon", "he", "ar", "ba"].indexOf(this.iSel.sES) > -1)
                                    {
                                        if ((((this.iSel.bUpg == 1) && (this.rootClass.world.myAvatar.isUpgraded())) || (this.iSel.bUpg == 0)))
                                        {
                                            if (this.iSel.sES != "ar")
                                            {
                                                if (this.iSel.bWear)
                                                {
                                                    _local_3.fData.sText = "Hide";
                                                    _local_3.buttonNewEventType = "hideItem";
                                                }
                                                else
                                                {
                                                    _local_3.fData.sText = "Show";
                                                    _local_3.buttonNewEventType = "showItem";
                                                };
                                            };
                                        };
                                        if (!("EnhLvl" in this.iSel))
                                        {
                                            _local_3.sMode = "red";
                                        }
                                        else
                                        {
                                            _local_4.sMode = "red";
                                        };
                                        if (this.iSel.bEquip == 1)
                                        {
                                            _local_4.fData.sText = "Unequip";
                                            _local_4.buttonNewEventType = "unequipItem";
                                        }
                                        else
                                        {
                                            _local_4.fData.sText = "Equip";
                                            _local_4.buttonNewEventType = "equipItem";
                                        };
                                        _local_3.sMode = "red";
                                    }
                                    else
                                    {
                                        _local_8 = String(this.iSel.sLink).toLowerCase();
                                        _local_9 = String(this.iSel.sType).toLowerCase();
                                        _local_10 = (((_local_9 == "item") && (_local_8.length > 0)) && (!(_local_8 == "none")));
                                        if ((((((this.iSel.sType.toLowerCase() == "pet") || (_local_10)) || (this.iSel.sES == "co")) || (this.iSel.sES == "am")) || (this.iSel.sES == "mi")))
                                        {
                                            if ((((this.iSel.bUpg == 1) && (this.rootClass.world.myAvatar.isUpgraded())) || (this.iSel.bUpg == 0)))
                                            {
                                                if (this.iSel.sES == "co")
                                                {
                                                    if (this.iSel.bWear)
                                                    {
                                                        _local_3.fData.sText = "Hide";
                                                        _local_3.buttonNewEventType = "hideItem";
                                                    }
                                                    else
                                                    {
                                                        _local_3.fData.sText = "Show";
                                                        _local_3.buttonNewEventType = "showItem";
                                                    };
                                                    _local_3.sMode = "red";
                                                };
                                                if ((((((this.iSel.sType.toLowerCase() == "item") && (!(this.iSel.sName == "Treasure Potion"))) && (this.iSel.sName.indexOf(" Item of Digital Awesomeness") == -1)) && (!(_local_8 == "elixir"))) && (!(_local_8 == "tonic"))))
                                                {
                                                    _local_3.fData.sText = "Consume";
                                                    _local_3.buttonNewEventType = "consumePotion";
                                                    _local_3.sMode = "red";
                                                };
                                            };
                                            if (this.iSel.sName.indexOf(" Item of Digital Awesomeness") == -1)
                                            {
                                                _local_4.sMode = "red";
                                                if (((_local_8 == "elixir") || (_local_8 == "tonic")))
                                                {
                                                    _local_4.fData.sText = "Use";
                                                    _local_4.buttonNewEventType = "useItem";
                                                }
                                                else
                                                {
                                                    if (this.iSel.bEquip == 1)
                                                    {
                                                        _local_4.fData.sText = "Unequip";
                                                        _local_4.buttonNewEventType = "unequipItem";
                                                    }
                                                    else
                                                    {
                                                        _local_4.fData.sText = "Equip";
                                                        _local_4.buttonNewEventType = "equipItem";
                                                    };
                                                };
                                            };
                                        };
                                        if (((this.iSel.sType.toLowerCase() == "serveruse") || (this.iSel.sType.toLowerCase() == "clientuse")))
                                        {
                                            _local_4.sMode = "red";
                                            _local_4.fData.sText = "Use";
                                            _local_4.buttonNewEventType = "useItem";
                                        };
                                        if (((this.iSel.sES == "ho") && (!(this.iSel.bEquip == 1))))
                                        {
                                            _local_4.sMode = "red";
                                            _local_4.fData.sText = "Equip";
                                            _local_4.buttonNewEventType = "equipHouse";
                                        };
                                    };
                                };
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
            _local_5.eventType = "previewButton3Update";
            _local_5.fData = {};
            _local_5.fData.sText = "";
            _local_5.sMode = "grey";
            _local_5.r = {
                "x":-1,
                "y":-80,
                "w":-1,
                "h":-1,
                "center":true
            };
            _local_5.buttonNewEventType = "";
            if ((((((sMode == "inventory") && (!(this.iSel == null))) && (this.eSel == null)) && (int(this.iSel.EnhID) <= 0)) && (["Weapon", "he", "ar", "ba"].indexOf(this.iSel.sES) > -1)))
            {
                for each (_local_6 in this.itemsInv)
                {
                    if (((((!(_local_6 == null)) && (!(_local_6.sType == null))) && (_local_6.sType.toLowerCase() == "enhancement")) && (_local_6.sES == this.iSel.sES)))
                    {
                        _local_7 = true;
                        break;
                    };
                };
                if (_local_7)
                {
                    _local_5.fData.sText = "Enhance";
                    _local_5.buttonNewEventType = "showEnhListForItem";
                    _local_5.sMode = "red";
                };
            };
            notifyByEventType(_local_3);
            notifyByEventType(_local_4);
            notifyByEventType(_local_5);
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
            var _local_2:Array;
            var _local_3:Object;
            var _local_4:String;
            var _local_5:Object;
            if (((!(this.shopinfo == null)) && (this.shopinfo.bHouse == 1)))
            {
                _local_2 = [{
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
                        if (_local_3.filter == _arg_1.sES)
                        {
                            return ([_local_3]);
                        };
                    };
                    return ([_local_2[0]]);
                };
                return (_local_2);
            };
            _local_2 = [{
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
            }];
            if (this.itemsShop == null)
            {
                _local_2.push({
                    "sTag":"Show only potions & elixirs",
                    "icon":"ich1",
                    "state":-1,
                    "filter":"pots",
                    "mc":{}
                });
            }
            else
            {
                _local_2.push({
                    "sTag":"Show only house items",
                    "icon":"ihhouse",
                    "state":-1,
                    "filter":"houseitems",
                    "mc":{}
                });
            };
            if (_arg_1 != null)
            {
                _local_4 = ((_arg_1.sES == "ar") ? "cl" : _arg_1.sES);
                for each (_local_5 in _local_2)
                {
                    if (_local_5.filter == _local_4)
                    {
                        return ([_local_5]);
                    };
                };
                return ([_local_2[0]]);
            };
            return (_local_2);
        }

        private function previewPanelEF(_arg_1:Event):void
        {
            var _local_2:Number;
            if (this.splitPanel.visible)
            {
                _local_2 = ((5 + this.previewPanel.w) + this.previewPanel.xBuffer);
                if (this.splitPanel.x != _local_2)
                {
                    this.splitPanel.x = _local_2;
                    if (this.splitPanel.parent == this)
                    {
                        setChildIndex(this.splitPanel, (numChildren - 1));
                    };
                };
                this.previewPanel.x = 5;
            }
            else
            {
                if (this.previewPanel.x != this.previewPanel.xo)
                {
                    this.previewPanel.x = this.previewPanel.xo;
                };
            };
        }


    }
}//package 

