// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//TempInventory

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;

    public class TempInventory extends MovieClip 
    {

        public var bg1:MovieClip;
        public var btnEquip:SimpleButton;
        public var mcItemList:ItemList;
        public var strCoins:TextField;
        public var strGold:TextField;
        public var strInfo:TextField;
        public var txtEquip:TextField;
        internal var rootClass:MovieClip = MovieClip(parent.parent.parent);

        public function TempInventory()
        {
            this.bg1.btnClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.btnEquip.addEventListener(MouseEvent.CLICK, this.onEquipClick, false, 0, true);
            this.txtEquip.mouseEnabled = false;
            this.init();
        }

        public function onDeleteClick(_arg_1:Event):void
        {
        }

        public function onEquipClick(_arg_1:Event):*
        {
            this.rootClass.mixer.playSound("Click");
            var _local_2:* = this.rootClass.world.getUoLeafById(this.rootClass.world.myAvatar.uid);
            if (_local_2.intState != 1)
            {
                this.rootClass.MsgBox.notify("Action cannot be performed during combat!");
            }
            else
            {
                if (this.mcItemList.selectedItem.bEquip == 1)
                {
                    if (((this.mcItemList.selectedItem.sES == "Weapon") || (this.mcItemList.selectedItem.sES == "ar")))
                    {
                        this.rootClass.MsgBox.notify("Selected Item cannot be unequipped!");
                    }
                    else
                    {
                        this.rootClass.world.sendUnequipItemRequest(this.mcItemList.selectedItem);
                    };
                }
                else
                {
                    if (((this.mcItemList.selectedItem.bUpg == 1) && (!(this.rootClass.world.myAvatar.isUpgraded()))))
                    {
                        this.rootClass.showUpgradeWindow();
                    }
                    else
                    {
                        if (int(this.mcItemList.selectedItem.iEnhLvl) > int(this.rootClass.world.myAvatar.objData.intLevel))
                        {
                            this.rootClass.MsgBox.notify("Level requirement not met!");
                        }
                        else
                        {
                            if ((((!(this.mcItemList.selectedItem.sES == "mi")) && (!(this.mcItemList.selectedItem.sES == "co"))) && (!(this.mcItemList.selectedItem.EnhID > 0))))
                            {
                                this.rootClass.MsgBox.notify("Selected item requires enhancement!");
                            }
                            else
                            {
                                this.rootClass.world.sendEquipItemRequest(this.mcItemList.selectedItem);
                            };
                        };
                    };
                };
            };
        }

        internal function onCloseClick(_arg_1:Event):*
        {
            MovieClip(parent).onClose();
        }

        public function fClose():void
        {
            this.bg1.btnClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
            this.btnEquip.removeEventListener(MouseEvent.CLICK, this.onEquipClick);
        }

        public function toggleInventory():void
        {
            this.visible = (!(this.visible));
        }

        public function refreshDetail():void
        {
            if (this.selectedItem == null)
            {
                this.strInfo.htmlText = "Please select an item to view details.";
                this.btnEquip.visible = (this.txtEquip.visible = false);
            }
            else
            {
                if (this.selectedItem.bEquip == 1)
                {
                    this.txtEquip.text = "Unequip";
                }
                else
                {
                    this.txtEquip.text = "Equip";
                };
                this.btnEquip.visible = (this.txtEquip.visible = (this.selectedItem.sES == "co"));
                this.strInfo.htmlText = this.getItemInfoString(this.selectedItem);
            };
        }

        public function get selectedItem():Object
        {
            return (this.mcItemList.selectedItem);
        }

        public function init():void
        {
            this.mcItemList.init(MovieClip(parent.parent.parent).world.myAvatar.tempitems);
            this.updateGold();
            this.refreshDetail();
        }

        public function updateGold():void
        {
            this.strGold.text = MovieClip(parent.parent.parent).world.myAvatar.objData.intGold;
            this.strCoins.text = MovieClip(parent.parent.parent).world.myAvatar.objData.intCoins;
        }

        internal function getItemInfoString(_arg_1:Object):String
        {
            var _local_4:Number;
            var _local_2:* = (("<font size='14'><b>" + _arg_1.sName) + "</b></font><br>");
            var _local_3:* = "#009900";
            _local_2 = (_local_2 + ((("<font color='" + _local_3) + "'><b>") + _arg_1.sType));
            if (_arg_1.iStk > 1)
            {
                _local_2 = (_local_2 + (((" - " + _arg_1.iQty) + "/") + _arg_1.iStk));
            };
            if (_arg_1.sES == "Weapon")
            {
                if (_arg_1.iEnh > 0)
                {
                    _local_2 = (_local_2 + ((", Lvl " + _arg_1.iLvl) + "<br>"));
                    _local_4 = (((Math.sqrt(_arg_1.iLvl) * 20) * _arg_1.iDPS) / 100);
                    _local_2 = (_local_2 + ((((Math.ceil(((_local_4 * (100 - Number(_arg_1.iRng))) / 100)) + " - ") + Math.ceil(((_local_4 * (100 + Number(_arg_1.iRng))) / 100))) + " ") + _arg_1.sElmt));
                }
                else
                {
                    _local_2 = (_local_2 + " Design");
                };
            };
            return (_local_2 + (("</b></font><br>" + _arg_1.sDesc) + "<br>"));
        }


    }
}//package 

