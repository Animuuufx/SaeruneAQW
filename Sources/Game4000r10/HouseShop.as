// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//HouseShop

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;

    public class HouseShop extends MovieClip 
    {

        public var bg1:MovieClip;
        public var bg2:MovieClip;
        public var btnAction:SimpleButton;
        public var btnPreview:SimpleButton;
        public var mcCoin:MovieClip;
        public var mcItemList:ItemList;
        public var mcShopList:ItemList;
        public var mcUpgrade:MovieClip;
        public var strCoins:TextField;
        public var strCost:TextField;
        public var strGold:TextField;
        public var strInfo:TextField;
        public var tabInv:MovieClip;
        public var tabShop:MovieClip;
        public var txtAction:TextField;
        public var txtTitle:TextField;
        internal var rootClass:* = MovieClip(parent.parent.parent);
        internal var bitShop:Boolean = true;

        public function HouseShop()
        {
            this.bg1.btnClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.btnPreview.addEventListener(MouseEvent.CLICK, this.onPreviewClick, false, 0, true);
            this.btnAction.addEventListener(MouseEvent.CLICK, this.onActionClick, false, 0, true);
            this.tabShop.addEventListener(MouseEvent.CLICK, this.onClickShop, false, 0, true);
            this.tabInv.addEventListener(MouseEvent.CLICK, this.onClickInv, false, 0, true);
            this.mcShopList.inventorySlot = this.rootClass.world.shopinfo.items.length;
            this.mcShopList.init(this.rootClass.world.shopinfo.items);
            this.mcItemList.inventorySlot = this.rootClass.world.myAvatar.houseitems.length;
            this.mcItemList.init(this.rootClass.world.myAvatar.houseitems);
            this.txtAction.mouseEnabled = false;
            this.updateGoldCoin();
            this.onClickShop(null);
        }

        internal function onCloseClick(_arg_1:Event):*
        {
            MovieClip(parent).onClose();
        }

        public function fClose():void
        {
            this.bg1.btnClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
            this.btnPreview.removeEventListener(MouseEvent.CLICK, this.onPreviewClick);
            this.btnAction.removeEventListener(MouseEvent.CLICK, this.onActionClick);
            this.tabShop.removeEventListener(MouseEvent.CLICK, this.onClickShop);
            this.tabInv.removeEventListener(MouseEvent.CLICK, this.onClickInv);
        }

        public function refreshDetail():void
        {
            if (this.selectedItem == null)
            {
                this.strInfo.htmlText = "Please select an item to view details.";
                this.txtAction.visible = false;
                this.btnAction.visible = false;
                this.btnPreview.visible = false;
                this.strCost.text = "";
                this.mcCoin.visible = (this.mcUpgrade.visible = false);
            }
            else
            {
                this.showItemDetail();
            };
        }

        public function get selectedItem():Object
        {
            if (this.bitShop)
            {
                return (this.mcShopList.selectedItem);
            };
            return (this.mcItemList.selectedItem);
        }

        public function showItemDetail():void
        {
            var _local_1:Object;
            var _local_2:* = "#CC9900";
            if (this.bitShop)
            {
                _local_1 = this.mcShopList.selectedItem;
                this.strInfo.htmlText = this.rootClass.getItemInfoString(_local_1);
                if ((((_local_1.bCoins == 0) && (_local_1.iCost > this.rootClass.world.myAvatar.objData.intGold)) || ((_local_1.bCoins == 1) && (_local_1.iCost > this.rootClass.world.myAvatar.objData.intCoins))))
                {
                    _local_2 = "#CC0000";
                };
                if (_local_1.bCoins == 0)
                {
                    this.strCost.htmlText = (((("<font size='14' color='" + _local_2) + "'><b>") + Number(_local_1.iCost)) + " Gold</b></font>");
                }
                else
                {
                    this.strCost.htmlText = (((("<font size='14' color='" + _local_2) + "'><b>") + Number(_local_1.iCost)) + " ACs</b></font>");
                };
                this.txtAction.text = "Buy";
                this.btnPreview.visible = true;
            }
            else
            {
                _local_1 = this.mcItemList.selectedItem;
                this.strInfo.htmlText = this.rootClass.getItemInfoString(_local_1);
                if (_local_1.bCoins == 0)
                {
                    if (this.rootClass.world.myAvatar.objData.intGold > 100000000)
                    {
                        this.strCost.htmlText = (("<font size='14' color='" + _local_2) + "'><b>0 Gold</b></font>");
                    }
                    else
                    {
                        this.strCost.htmlText = (((("<font size='14' color='" + _local_2) + "'><b>") + Math.ceil((_local_1.iCost / 4))) + " Gold</b></font>");
                    };
                }
                else
                {
                    if (_local_1.iHrs < 24)
                    {
                        this.strCost.htmlText = (((("<font size='14' color='" + _local_2) + "'><b>") + Math.ceil(((_local_1.iCost * 9) / 10))) + " ACs</b></font>");
                    }
                    else
                    {
                        this.strCost.htmlText = (((("<font size='14' color='" + _local_2) + "'><b>") + Math.ceil((_local_1.iCost / 4))) + " ACs</b></font>");
                    };
                };
                this.txtAction.text = "Sell";
                this.btnPreview.visible = false;
            };
            this.txtAction.visible = true;
            this.btnAction.visible = true;
            this.mcCoin.visible = (_local_1.bCoins == 1);
            this.mcUpgrade.visible = (_local_1.bUpg == 1);
        }

        public function updateGoldCoin():void
        {
            this.strGold.text = this.rootClass.world.myAvatar.objData.intGold;
            this.strCoins.text = this.rootClass.world.myAvatar.objData.intCoins;
        }

        internal function onClickShop(_arg_1:Event):*
        {
            this.tabShop.select();
            this.tabInv.unselect();
            this.mcShopList.visible = true;
            this.mcItemList.visible = false;
            this.txtTitle.text = "Shop";
            this.bitShop = true;
            this.refreshDetail();
        }

        internal function onClickInv(_arg_1:Event):*
        {
            this.tabShop.unselect();
            this.tabInv.select();
            this.mcShopList.visible = false;
            this.mcItemList.visible = true;
            this.txtTitle.text = "Inventory";
            this.bitShop = false;
            this.refreshDetail();
        }

        public function onActionClick(_arg_1:Event):*
        {
            if (this.bitShop)
            {
                this.onBuyClick();
            }
            else
            {
                this.onSellClick();
            };
        }

        public function onBuyClick():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:*;
            if ((((this.rootClass.world.shopinfo.bStaff == 1) || (this.mcShopList.selectedItem.bStaff == 1)) && (this.rootClass.world.myAvatar.objData.intAccessLevel < 40)))
            {
                this.rootClass.MsgBox.notify("Test Item.. cannot be purchased yet!");
            }
            else
            {
                if (((!(this.rootClass.world.shopinfo.sField == "")) && (!(this.rootClass.world.getAchievement(this.rootClass.world.shopinfo.sField, this.rootClass.world.shopinfo.iIndex) == 1))))
                {
                    this.rootClass.MsgBox.notify("Item requires special requirement!");
                }
                else
                {
                    if (((this.mcShopList.selectedItem.bUpg == 1) && (!(this.rootClass.world.myAvatar.isUpgraded()))))
                    {
                        this.rootClass.showUpgradeWindow();
                    }
                    else
                    {
                        if (((this.mcShopList.selectedItem.FactionID > 1) && (this.rootClass.world.myAvatar.getRep(this.mcShopList.selectedItem.FactionID) < this.mcShopList.selectedItem.iReqRep)))
                        {
                            this.rootClass.MsgBox.notify("Item Locked: Reputation Requirement not met.");
                        }
                        else
                        {
                            if (((this.mcShopList.selectedItem.iClass > 0) && (this.rootClass.world.myAvatar.getCPByID(this.mcShopList.selectedItem.iClass) < this.mcShopList.selectedItem.iReqCP)))
                            {
                                this.rootClass.MsgBox.notify("Item Locked: Class Requirement not met.");
                            }
                            else
                            {
                                if ((((this.rootClass.world.myAvatar.isItemInInventory(this.mcShopList.selectedItem.ItemID)) || (this.rootClass.world.myAvatar.isItemInBank(this.mcShopList.selectedItem.ItemID))) && (this.rootClass.world.myAvatar.isItemStackMaxed(this.mcShopList.selectedItem.ItemID))))
                                {
                                    _local_1 = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"];
                                    this.rootClass.MsgBox.notify((("You cannot have more than " + _local_1[this.mcShopList.selectedItem.iStk]) + " of that item!"));
                                }
                                else
                                {
                                    if ((((this.mcShopList.selectedItem.bCoins == 0) && (this.mcShopList.selectedItem.iCost > this.rootClass.world.myAvatar.objData.intGold)) || ((this.mcShopList.selectedItem.bCoins == 1) && (this.mcShopList.selectedItem.iCost > this.rootClass.world.myAvatar.objData.intCoins))))
                                    {
                                        this.rootClass.MsgBox.notify("Insufficient Funds!");
                                    }
                                    else
                                    {
                                        if (this.rootClass.world.myAvatar.houseitems.length >= this.rootClass.world.myAvatar.objData.iHouseSlots)
                                        {
                                            this.rootClass.MsgBox.notify("House Inventory Full!");
                                        }
                                        else
                                        {
                                            _local_2 = new ModalMC();
                                            _local_3 = {};
                                            _local_3.strBody = (('Are you sure you want to buy "' + this.mcShopList.selectedItem.sName) + '"?');
                                            _local_3.params = {};
                                            _local_3.params.item = this.mcShopList.selectedItem;
                                            _local_3.callback = this.buyRequest;
                                            this.rootClass.ui.ModalStack.addChild(_local_2);
                                            _local_2.init(_local_3);
                                        };
                                    };
                                };
                            };
                        };
                    };
                };
            };
        }

        public function buyRequest(_arg_1:*):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.sendBuyItemRequest(_arg_1.item);
            };
        }

        public function onSellClick():void
        {
            var _local_1:*;
            var _local_2:*;
            if (this.mcItemList.selectedItem.bEquip)
            {
                this.rootClass.MsgBox.notify("Item is currently equipped!");
            }
            else
            {
                if (this.mcItemList.selectedItem.bTemp == 0)
                {
                    _local_1 = new ModalMC();
                    _local_2 = {};
                    _local_2.strBody = (('Are you sure you want to sell "' + this.mcItemList.selectedItem.sName) + '"?');
                    _local_2.params = {};
                    _local_2.params.item = this.mcItemList.selectedItem;
                    _local_2.callback = this.sellRequest;
                    this.rootClass.ui.ModalStack.addChild(_local_1);
                    _local_1.init(_local_2);
                };
            };
        }

        public function sellRequest(_arg_1:*):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.sendSellItemRequest(_arg_1.item);
            };
        }

        public function onPreviewClick(_arg_1:Event):*
        {
            var _local_3:*;
            var _local_2:* = this.mcShopList.selectedItem;
            if ((((_local_2.sType == "Floor Item") || (_local_2.sType == "Wall Item")) || (_local_2.sType == "House")))
            {
                _local_3 = this.rootClass.attachOnModalStack("ItemPreview");
                _local_3.loadItem(_local_2);
            };
        }

        public function reset():void
        {
            this.mcItemList.inventorySlot = this.rootClass.world.myAvatar.houseitems.length;
            this.mcItemList.init(this.rootClass.world.myAvatar.houseitems);
            this.updateGoldCoin();
        }


    }
}//package 

