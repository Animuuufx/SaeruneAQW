// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameCostDisplay

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class LPFFrameCostDisplay extends LPFFrame 
    {

        public var bg:MovieClip;
        public var mcCoins:MovieClip;
        public var mcGold:MovieClip;
        private var rootClass:MovieClip;
        private var r:Object;
        private var tfToken:TextField;

        public function LPFFrameCostDisplay():void
        {
            x = 0;
            y = 0;
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.tfToken = LPFElementInvAQRow.makeTF(11, 0xFFFFFF);
            this.tfToken.multiline = true;
            this.tfToken.wordWrap = true;
            this.tfToken.visible = false;
            addChild(this.tfToken);
            fData = _arg_1.fData;
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if (("r" in _arg_1))
            {
                this.r = _arg_1.r;
            };
            this.fDraw();
            this.positionBy(this.r);
            if (this.tfToken.visible)
            {
                this.drawToken();
            };
            getLayout().registerForEvents(this, eventTypes);
            this.mcCoins.addEventListener(MouseEvent.MOUSE_OVER, this.onCoinsTTOver, false, 0, true);
            this.mcCoins.addEventListener(MouseEvent.MOUSE_OUT, this.onTTOut, false, 0, true);
            this.mcGold.addEventListener(MouseEvent.MOUSE_OVER, this.onGoldTTOver, false, 0, true);
            this.mcGold.addEventListener(MouseEvent.MOUSE_OUT, this.onTTOut, false, 0, true);
            this.mcGold.hit.alpha = 0;
            this.mcCoins.hit.alpha = 0;
        }

        override public function fClose():void
        {
            this.mcCoins.removeEventListener(MouseEvent.MOUSE_OVER, this.onCoinsTTOver);
            this.mcCoins.removeEventListener(MouseEvent.MOUSE_OUT, this.onTTOut);
            this.mcGold.removeEventListener(MouseEvent.MOUSE_OVER, this.onGoldTTOver);
            this.mcGold.removeEventListener(MouseEvent.MOUSE_OUT, this.onTTOut);
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function get qty_parent():*
        {
            return ((MovieClip(MovieClip(parent).parent).iQty) ? MovieClip(MovieClip(parent).parent) : MovieClip(parent));
        }

        private function fDraw():void
        {
            var _local_1:Boolean;
            var _local_4:Boolean;
            var _local_5:int;
            var _local_6:*;
            visible = false;
            _local_1 = (getLayout().sMode == "shopSell");
            var _local_2:Number = 0;
            var _local_3:* = "#FFFFFF";
            if (((getLayout().sMode.indexOf("shop") > -1) && (!(fData == null))))
            {
                visible = true;
                this.mcGold.visible = false;
                this.mcCoins.visible = false;
                this.mcGold.x = 0;
                this.mcCoins.x = 0;
                this.mcGold.ti.text = "";
                this.mcCoins.ti.text = "";
                this.tfToken.visible = false;
                this.bg.visible = true;
                _local_2 = Number(fData.iCost);
                if ((((!(this.qty_parent.eSel == null)) && (getLayout().sMode == "shopBuy")) && (getLayout().hasOwnProperty("splitPanel"))))
                {
                    if (getLayout().splitPanel.visible)
                    {
                        _local_5 = getLayout().splitPanel.frames[2].mc.getSelected();
                        if (_local_5 > 1)
                        {
                            _local_2 = (_local_2 * _local_5);
                        };
                    };
                }
                else
                {
                    if (((((getLayout().sMode.indexOf("shop") > -1) && (this.qty_parent)) && (this.hasSlider())) && (this.qty_parent.iQty > 1)))
                    {
                        if (fData.sES != "ar")
                        {
                            _local_2 = (_local_2 * this.qty_parent.iQty);
                        };
                    };
                };
                _local_4 = (((!(_local_1)) && (!(this.rootClass.ui.mcPopup.currentLabel == "MergeShop"))) && (InvCat.isToken(fData)));
                if (((_local_2 > 0) || (_local_4)))
                {
                    if (_local_2 > 0)
                    {
                        if ((("bCoins" in fData) && (fData.bCoins == 1)))
                        {
                            if (_local_1)
                            {
                                _local_6 = new Date().getTime();
                                fData.iHrs = ((_local_6 - fData.tPurchase) / ((1000 * 60) * 60));
                                if (fData.ItemID == 8939)
                                {
                                    _local_2 = Math.ceil((_local_2 / 4));
                                }
                                else
                                {
                                    if (fData.iHrs < 24)
                                    {
                                        _local_2 = Math.ceil(((_local_2 * 9) / 10));
                                    }
                                    else
                                    {
                                        _local_2 = Math.ceil((_local_2 / 4));
                                    };
                                };
                            }
                            else
                            {
                                if (_local_2 > this.rootClass.world.myAvatar.objData.intCoins)
                                {
                                    _local_3 = "#FF0000";
                                };
                            };
                            this.mcCoins.ti.htmlText = (((("<font color='" + _local_3) + "'>") + this.rootClass.strNumWithCommas(_local_2)) + "</font>");
                            this.mcCoins.visible = true;
                        }
                        else
                        {
                            if (_local_1)
                            {
                                _local_2 = Math.ceil((_local_2 / 4));
                            }
                            else
                            {
                                if (_local_2 > this.rootClass.world.myAvatar.objData.intGold)
                                {
                                    _local_3 = "#FF0000";
                                };
                            };
                            this.mcGold.ti.htmlText = (((("<font color='" + _local_3) + "'>") + this.rootClass.strNumWithCommas(_local_2)) + "</font>");
                            this.mcGold.visible = true;
                        };
                        this.mcGold.hit.width = ((this.mcGold.ti.x + this.mcGold.ti.textWidth) + 2);
                        this.mcCoins.hit.width = ((this.mcCoins.ti.x + this.mcCoins.ti.textWidth) + 2);
                    };
                    this.bg.visible = ((this.mcGold.visible) || (this.mcCoins.visible));
                    if (((_local_4) && (!(this.rootClass.ui.mcPopup.currentLabel == "MergeShop"))))
                    {
                        this.drawToken();
                    };
                    if (this.rootClass.ui.mcPopup.currentLabel == "MergeShop")
                    {
                        this.positionBy(this.r);
                    };
                    visible = true;
                }
                else
                {
                    visible = false;
                };
            };
        }

        private function drawToken():void
        {
            var _local_6:Object;
            var _local_1:int = (((this.qty_parent) && (this.qty_parent.iQty > 0)) ? int(this.qty_parent.iQty) : 1);
            var _local_2:int = InvCat.tokenNeed(fData, _local_1);
            var _local_3:int = InvCat.tokenHave(fData, this.rootClass.world);
            var _local_4:* = (((("<font color='#BBBBBB'>Requires:</font> <b>" + _local_2) + " x ") + InvCat.tokenName(fData, this.rootClass.world)) + "</b><br>");
            if (_local_3 >= _local_2)
            {
                _local_4 = (_local_4 + (("<font color='#7CFC00'>You have " + _local_3) + "</font>"));
            }
            else
            {
                _local_4 = (_local_4 + (("<font color='#FF4444'>You have " + _local_3) + "</font>"));
                _local_6 = this.rootClass.world.bankinfo;
                if (((!(_local_6 == null)) && (_local_6.isItemInBank(fData.TokID))))
                {
                    _local_4 = (_local_4 + (("<font color='#999999'> (+" + _local_6.getBankItem(fData.TokID).iQty) + " in bank)</font>"));
                };
            };
            var _local_5:Number = ((this.bg.visible) ? (x - 8) : (fParent.w - 22));
            this.tfToken.width = Math.max(60, (_local_5 - 22));
            this.tfToken.htmlText = _local_4;
            this.tfToken.x = (22 - x);
            this.tfToken.y = ((359 - this.tfToken.height) - y);
            this.tfToken.visible = true;
        }

        private function hasSlider():Boolean
        {
            if (((getLayout().sMode == "shopBuy") && ((this.rootClass.world.maximumShopBuys(fData) < 2) || ((fData.bCoins == 1) && (fData.iCost > 0)))))
            {
                return (false);
            };
            if (((getLayout().sMode == "shopSell") && (this.rootClass.world.maximumShopSells(fData) < 2)))
            {
                return (false);
            };
            return (true);
        }

        override protected function positionBy(_arg_1:Object):*
        {
            var _local_3:int;
            var _local_2:int;
            if (this.mcGold.visible)
            {
                this.bg.width = (((this.mcGold.x + this.mcGold.ti.x) + this.mcGold.ti.textWidth) + 10);
                w = this.bg.width;
                _local_2 = 1;
            }
            else
            {
                this.bg.width = (((this.mcCoins.x + this.mcCoins.ti.x) + this.mcCoins.ti.textWidth) + 10);
                w = this.bg.width;
            };
            if (((!(_arg_1 == null)) && ("xPosRule" in _arg_1)))
            {
                if (_arg_1.xPosRule == "centerOnX")
                {
                    x = (int((_arg_1.x - (w / 2))) + _local_2);
                };
            }
            else
            {
                if (_arg_1.x > -1)
                {
                    x = _arg_1.x;
                }
                else
                {
                    x = (int(((fParent.w / 2) - (w / 2))) + _local_2);
                };
            };
            if (_arg_1.y > -1)
            {
                y = _arg_1.y;
            }
            else
            {
                if (_arg_1.y == -1)
                {
                    _local_3 = fParent.numChildren;
                    if (_local_3 > 1)
                    {
                        y = ((fParent.getChildAt((_local_3 - 2)).y + fParent.getChildAt((_local_3 - 2)).height) + 10);
                    }
                    else
                    {
                        y = 10;
                    };
                }
                else
                {
                    y = (fParent.h + _arg_1.y);
                };
            };
        }

        override public function notify(_arg_1:Object):void
        {
            if (((_arg_1.eventType == "listItemASel") || (_arg_1.eventType == "listItemBSel")))
            {
                if (((!(_arg_1.fData == null)) && (!(_arg_1.fData.oSel == null))))
                {
                    fData = _arg_1.fData.oSel;
                };
                this.fDraw();
            };
            if (_arg_1.eventType == "updateQtyValue")
            {
                this.fDraw();
            };
        }

        private function onCoinsTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Adventure Coins"});
        }

        private function onGoldTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Gold"});
        }

        private function onTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }


    }
}//package 

