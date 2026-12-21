// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.dEntry

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.display.Shape;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import fl.data.DataProvider;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.utils.*;
    import fl.data.*;

    public class dEntry extends MovieClip 
    {

        internal static const HOLD_MS:int = 500;
        internal static const HOLD_SLOP:int = 8;

        public var btNo:MovieClip;
        public var btPreview:MovieClip;
        public var btYes:MovieClip;
        public var entryBar:MovieClip;
        public var icon:MovieClip;
        public var iconAC:MovieClip;
        public var overEntryBar:MovieClip;
        public var txtDrop:TextField;
        public var itemObj:Object;
        internal var format:TextFormat = new TextFormat();
        internal var rootClass:MovieClip;
        internal var holdFill:Shape;
        internal var holdLabel:TextField;
        internal var holdStart:int;
        internal var holdX:Number;
        internal var holdY:Number;
        internal var allowPass:Boolean = false;

        public function dEntry(r:MovieClip, resObj:Object, relQty:int):void
        {
            var AssetClass:Class;
            var mcIcon:* = undefined;
            var check:detailedCheck;
            var lb:Rectangle;
            var ib:Rectangle;
            var gb:Rectangle;
            super();
            this.rootClass = r;
            this.allowPass = false;
            this.gotoAndStop("idle");
            this.btYes.visible = false;
            this.btNo.visible = false;
            this.btPreview.visible = false;
            this.itemObj = resObj;
            this.iconAC.visible = (resObj.bCoins == 1);
            this.txtDrop.text = "";
            this.txtDrop.htmlText = "";
            if (resObj.bUpg == 1)
            {
                this.txtDrop.htmlText = (((("<font color='#FCC749'>" + resObj.sName) + " x ") + relQty) + "</font>");
            }
            else
            {
                this.txtDrop.text = ((resObj.sName + " x ") + relQty);
            };
            this.txtDrop.autoSize = TextFieldAutoSize.LEFT;
            if (this.txtDrop.width > ((this.entryBar.width - this.txtDrop.x) - 20))
            {
                this.txtDrop.autoSize = TextFieldAutoSize.NONE;
                this.txtDrop.width = (((this.entryBar.width - this.txtDrop.x) - 20) - ((this.iconAC.visible) ? this.iconAC.width : 0));
            };
            if (this.iconAC.visible)
            {
                this.iconAC.x = (this.txtDrop.x + this.txtDrop.width);
            };
            var sIcon:String = "";
            if (resObj.sType.toLowerCase() == "enhancement")
            {
                sIcon = this.rootClass.getIconBySlot(resObj.sES);
            }
            else
            {
                if (((resObj.sType.toLowerCase() == "serveruse") || (resObj.sType.toLowerCase() == "clientuse")))
                {
                    if (((("sFile" in resObj) && (resObj.sFile.length > 0)) && (!(this.rootClass.world.getClass(resObj.sFile) == null))))
                    {
                        sIcon = resObj.sFile;
                    }
                    else
                    {
                        sIcon = resObj.sIcon;
                    };
                }
                else
                {
                    if ((((resObj.sIcon == null) || (resObj.sIcon == "")) || (resObj.sIcon == "none")))
                    {
                        if (resObj.sLink.toLowerCase() != "none")
                        {
                            sIcon = "iidesign";
                        }
                        else
                        {
                            sIcon = "iibag";
                        };
                    }
                    else
                    {
                        sIcon = resObj.sIcon;
                    };
                };
            };
            try
            {
                AssetClass = (this.rootClass.world.getClass(sIcon) as Class);
                mcIcon = this.icon.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
                AssetClass = (rootClass.world.getClass("iibag") as Class);
                mcIcon = this.icon.addChild(new (AssetClass)());
            };
            mcIcon.scaleX = (mcIcon.scaleY = (16 / mcIcon.height));
            if (this.isOwned(resObj.bHouse, resObj.ItemID))
            {
                check = new detailedCheck();
                this.icon.addChild(check);
                lb = check.getBounds(check);
                ib = mcIcon.getBounds(this.icon);
                if (lb.height > 0)
                {
                    check.scaleX = (check.scaleY = (ib.height / lb.height));
                };
                gb = check.getBounds(this.icon);
                check.x = (check.x + (((ib.x + (ib.width / 2)) - (gb.x + (gb.width / 2))) + (ib.height / 2)));
                check.y = (check.y + ((ib.y + (ib.height / 2)) - (gb.y + (gb.height / 2))));
            };
            this.addEventListener(MouseEvent.ROLL_OVER, this.onHighlight, false, 0, true);
            this.addEventListener(MouseEvent.ROLL_OUT, this.onDeHighlight, false, 0, true);
            this.addEventListener(MouseEvent.CLICK, this.onShiftClick, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_DOWN, this.onHoldDown, false, 0, true);
            this.btYes.addEventListener(MouseEvent.CLICK, this.onBtYes, false, 0, true);
            this.btNo.addEventListener(MouseEvent.CLICK, this.onBtNo, false, 0, true);
            this.btPreview.addEventListener(MouseEvent.CLICK, this.onBtPreview, false, 0, true);
        }

        internal function onShiftClick(_arg_1:MouseEvent):void
        {
            if (_arg_1.shiftKey)
            {
                this.confirmBlock();
            };
        }

        internal function isControl(_arg_1:DisplayObject):Boolean
        {
            while (((!(_arg_1 == null)) && (!(_arg_1 == this))))
            {
                if ((((_arg_1 == this.btYes) || (_arg_1 == this.btNo)) || (_arg_1 == this.btPreview)))
                {
                    return (true);
                };
                _arg_1 = _arg_1.parent;
            };
            return (false);
        }

        internal function onHoldDown(_arg_1:MouseEvent):void
        {
            var _local_2:Rectangle;
            if (((_arg_1.shiftKey) || (this.isControl((_arg_1.target as DisplayObject)))))
            {
                return;
            };
            this.cancelHold();
            _local_2 = this.entryBar.getBounds(this);
            this.holdFill = new Shape();
            this.holdFill.graphics.beginFill(0xCC0000, 0.45);
            this.holdFill.graphics.drawRect(0, 0, _local_2.width, _local_2.height);
            this.holdFill.graphics.endFill();
            this.holdFill.x = _local_2.x;
            this.holdFill.y = _local_2.y;
            this.holdFill.scaleX = 0;
            this.addChildAt(this.holdFill, (this.getChildIndex(this.entryBar) + 1));
            this.holdLabel = MailArt.tf(10, 0xFFFFFF, true);
            this.holdLabel.mouseEnabled = false;
            this.holdLabel.text = ("Hold to block" + String.fromCharCode(8230));
            var _local_3:Number = (_local_2.right - 4);
            if (this.btYes.visible)
            {
                _local_3 = (Math.min(this.btYes.x, this.btNo.x, this.btPreview.x) - 4);
            };
            this.holdLabel.x = (_local_3 - this.holdLabel.width);
            this.holdLabel.y = (_local_2.y + ((_local_2.height - this.holdLabel.height) / 2));
            this.addChild(this.holdLabel);
            this.holdStart = getTimer();
            this.holdX = _arg_1.stageX;
            this.holdY = _arg_1.stageY;
            this.addEventListener(Event.ENTER_FRAME, this.onHoldFrame, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_MOVE, this.onHoldMove, false, 0, true);
            this.addEventListener(MouseEvent.ROLL_OUT, this.cancelHold, false, 0, true);
            this.addEventListener(Event.REMOVED_FROM_STAGE, this.cancelHold, false, 0, true);
            this.stage.addEventListener(MouseEvent.MOUSE_UP, this.cancelHold, false, 0, true);
        }

        internal function onHoldFrame(_arg_1:Event):void
        {
            var _local_2:Number = ((getTimer() - this.holdStart) / HOLD_MS);
            if (_local_2 < 1)
            {
                this.holdFill.scaleX = _local_2;
                return;
            };
            this.cancelHold();
            this.confirmBlock();
        }

        internal function onHoldMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = (_arg_1.stageX - this.holdX);
            var _local_3:Number = (_arg_1.stageY - this.holdY);
            if (((_local_2 * _local_2) + (_local_3 * _local_3)) > (HOLD_SLOP * HOLD_SLOP))
            {
                this.cancelHold();
            };
        }

        internal function cancelHold(_arg_1:Event=null):void
        {
            if (this.holdFill == null)
            {
                return;
            };
            this.removeEventListener(Event.ENTER_FRAME, this.onHoldFrame);
            this.removeEventListener(MouseEvent.MOUSE_MOVE, this.onHoldMove);
            this.removeEventListener(MouseEvent.ROLL_OUT, this.cancelHold);
            this.removeEventListener(Event.REMOVED_FROM_STAGE, this.cancelHold);
            if (this.stage != null)
            {
                this.stage.removeEventListener(MouseEvent.MOUSE_UP, this.cancelHold);
            };
            if (this.holdFill.parent != null)
            {
                this.holdFill.parent.removeChild(this.holdFill);
            };
            if (this.holdLabel.parent != null)
            {
                this.holdLabel.parent.removeChild(this.holdLabel);
            };
            this.holdFill = null;
            this.holdLabel = null;
        }

        internal function confirmBlock():void
        {
            var _local_1:Class;
            var _local_2:*;
            var _local_3:*;
            if (this.itemObj.sName.indexOf("Item of Digital Awesomeness.") > -1)
            {
                _local_1 = this.rootClass.world.getClass("ModalMC");
                _local_2 = new (_local_1)();
                _local_3 = {};
                _local_3.strBody = "You can NOT block IoDAs!";
                _local_3.callback = null;
                _local_3.glow = "red,medium";
                _local_3.btns = "mono";
                this.rootClass.stage.addChild(_local_2);
                _local_2.init(_local_3);
                return;
            };
            _local_1 = this.rootClass.world.getClass("ModalMC");
            _local_2 = new (_local_1)();
            _local_3 = {};
            _local_3.strBody = (("Are you sure you want to add " + this.itemObj.sName) + " to the item block list?");
            _local_3.callback = this.onModifyBlacklist;
            _local_3.params = {
                "sName":this.itemObj.sName,
                "ItemID":this.itemObj.ItemID
            };
            _local_3.glow = "red,medium";
            _local_3.btns = "dual";
            this.rootClass.stage.addChild(_local_2);
            _local_2.init(_local_3);
        }

        internal function onModifyBlacklist(_arg_1:Object):void
        {
            var _local_2:DataProvider;
            if (_arg_1.accept)
            {
                _local_2 = new DataProvider(this.rootClass.litePreference.data.blackList);
                _local_2.addItem({
                    "label":_arg_1.sName.toUpperCase(),
                    "value":_arg_1.ItemID
                });
                this.rootClass.litePreference.data.blackList = _local_2.toArray();
                this.rootClass.litePreference.flush();
                this.btNo.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
            this.rootClass.stage.focus = null;
        }

        internal function isOwned(_arg_1:Boolean, _arg_2:*):Boolean
        {
            var _local_3:*;
            for each (_local_3 in ((_arg_1) ? this.rootClass.world.myAvatar.houseitems : this.rootClass.world.myAvatar.items))
            {
                if (_local_3.ItemID == _arg_2)
                {
                    return (true);
                };
            };
            if (this.rootClass.world.bankinfo.isItemInBank(_arg_2))
            {
                return (true);
            };
            return (false);
        }

        internal function updateFormat(_arg_1:int):void
        {
            this.format.size = _arg_1;
            this.txtDrop.setTextFormat(this.format);
        }

        internal function onBtYes(_arg_1:MouseEvent):void
        {
            var _local_2:Boolean = InvCat.isFullFor(this.rootClass.world.myAvatar.items, this.itemObj, this.rootClass.world.myAvatar.objData.iBagSlots);
            if (((this.rootClass.isHouseItem(this.itemObj)) && (this.rootClass.world.myAvatar.houseitems.length >= this.rootClass.world.myAvatar.objData.iHouseSlots)))
            {
                this.rootClass.MsgBox.notify("House Inventory Full!");
            }
            else
            {
                if (((!(this.rootClass.isHouseItem(this.itemObj))) && (_local_2)))
                {
                    this.rootClass.MsgBox.notify(((InvCat.isMisc(this.itemObj)) ? "Misc Inventory Full!" : "Item Inventory Full!"));
                }
                else
                {
                    this.rootClass.sfc.sendXtMessage("zm", "getDrop", [this.itemObj.ItemID], "str", this.rootClass.world.curRoom);
                };
            };
            this.rootClass.stage.focus = null;
        }

        internal function onDeclineDrop(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.allowPass = true;
                this.btNo.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }

        internal function onBtNo(_arg_1:MouseEvent):void
        {
            var _local_2:Class;
            var _local_3:*;
            var _local_4:*;
            if (this.rootClass.litePreference.data.dOptions["warnDecline"])
            {
                if (!this.allowPass)
                {
                    _local_2 = this.rootClass.world.getClass("ModalMC");
                    _local_3 = new (_local_2)();
                    _local_4 = {};
                    _local_4.strBody = (("Are you sure you want to decline the drop for " + this.itemObj.sName) + "?");
                    _local_4.callback = this.onDeclineDrop;
                    _local_4.params = {"sName":this.itemObj.sName};
                    _local_4.glow = "red,medium";
                    _local_4.btns = "dual";
                    this.rootClass.stage.addChild(_local_3);
                    _local_3.init(_local_4);
                    return;
                };
            };
            this.rootClass.cDropsUI.onBtNo(this.itemObj);
            this.allowPass = false;
            this.rootClass.stage.focus = null;
        }

        internal function onBtPreview(_arg_1:MouseEvent):void
        {
            if (this.rootClass.ui.getChildByName("qRewardPrev"))
            {
                this.rootClass.ui.getChildByName("qRewardPrev").fClose();
            };
            var _local_2:* = this.rootClass.ui.addChild(new qRewardPrev(this.itemObj));
            _local_2.world = this.rootClass.world;
            _local_2.rootClass = this.rootClass;
            _local_2.isDropPreview();
            _local_2.open();
            this.rootClass.stage.focus = null;
        }

        internal function onHighlight(_arg_1:MouseEvent):void
        {
            this.gotoAndStop("hover");
            this.btYes.visible = true;
            this.btNo.visible = true;
            this.btPreview.visible = true;
        }

        internal function onDeHighlight(_arg_1:MouseEvent):void
        {
            this.gotoAndStop("idle");
            this.btYes.visible = false;
            this.btNo.visible = false;
            this.btPreview.visible = false;
        }


    }
}//package liteAssets.draw

