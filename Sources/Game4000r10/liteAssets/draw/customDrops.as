// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.customDrops

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.filters.ColorMatrixFilter;
    import fl.motion.AdjustColor;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import fl.data.DataProvider;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.utils.*;
    import fl.motion.*;
    import fl.data.*;
    import flash.filters.*;

    public class customDrops extends MovieClip 
    {

        public var inner_menu:MovieClip;
        internal var rootClass:MovieClip;
        public var mcDraggable:draggableDrops;
        private var inactive:ColorMatrixFilter;
        private var isOpen:Boolean = false;
        public var itemCount:Object;
        public var invTree:Array;

        public function customDrops(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.itemCount = {};
            this.invTree = [];
            var _local_2:AdjustColor = new AdjustColor();
            _local_2.saturation = -100;
            _local_2.brightness = -100;
            _local_2.contrast = 0;
            _local_2.hue = 0;
            this.inactive = new ColorMatrixFilter(_local_2.CalculateFinalFlatArray());
            this.name = "customDrops";
            this.rootClass.ui.mcPortrait.iconDrops.visible = true;
            this.visible = true;
            this.onChange(this.rootClass.litePreference.data.dOptions["dragMode"]);
            Mobile.events.addEventListener(Event.CHANGE, this.onMobile, false, 0, true);
            if (Mobile.useDropTray)
            {
                this.applyMobile();
            };
        }

        public function onChange(_arg_1:Boolean):void
        {
            if (_arg_1)
            {
                if (this.numChildren > 1)
                {
                    while (this.numChildren > 1)
                    {
                        this.removeChildAt(1);
                    };
                };
                this.inner_menu.visible = false;
                if (this.inner_menu.hasEventListener(MouseEvent.CLICK))
                {
                    this.inner_menu.removeEventListener(MouseEvent.ROLL_OVER, this.onRollOverAttached);
                    this.inner_menu.removeEventListener(MouseEvent.ROLL_OUT, this.onRollOutAttached);
                    this.inner_menu.removeEventListener(MouseEvent.CLICK, this.onToggleAttached);
                };
                if (this.rootClass.ui.mcInterface.getChildByName("customDrops"))
                {
                    this.rootClass.ui.mcInterface.removeChild(this);
                };
                this.rootClass.ui.addChild(this);
                this.rootClass.ui.setChildIndex(this.rootClass.ui.getChildByName("customDrops"), (this.rootClass.ui.numChildren - 1));
                this.x = 0;
                this.y = 0;
                this.mcDraggable = new draggableDrops();
                this.addChild(this.mcDraggable);
                if (this.rootClass.litePreference.data.dmtPos)
                {
                    this.mcDraggable.x = this.rootClass.litePreference.data.dmtPos.x;
                    this.mcDraggable.y = this.rootClass.litePreference.data.dmtPos.y;
                };
                this.mcDraggable.visible = true;
                this.mcDraggable.txtQty.mouseEnabled = false;
                this.mcDraggable.menuBar.addEventListener(MouseEvent.CLICK, this.onToggleMenu, false, 0, true);
                this.mcDraggable.menuBar.addEventListener(MouseEvent.MOUSE_DOWN, this.onHold, false, 0, true);
                this.mcDraggable.menuBar.addEventListener(MouseEvent.MOUSE_UP, this.onMouseRelease, false, 0, true);
                this.mcDraggable.menu.visible = this.rootClass.litePreference.data.dOptions["openMenu"];
                this.lockMode();
                this.reDraw();
            }
            else
            {
                if (this.mcDraggable)
                {
                    while (this.mcDraggable.menu.numChildren > 1)
                    {
                        this.mcDraggable.menu.removeChildAt(1);
                    };
                    this.mcDraggable.menuBar.removeEventListener(MouseEvent.CLICK, this.onToggleMenu);
                    this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHold);
                    this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_UP, this.onMouseRelease);
                    this.removeChild(this.mcDraggable);
                    this.mcDraggable = null;
                    this.rootClass.ui.removeChild(this);
                };
                this.rootClass.ui.mcInterface.addChild(this);
                this.rootClass.ui.mcInterface.setChildIndex(this.rootClass.ui.mcInterface.getChildByName("customDrops"), 0);
                this.x = 352;
                this.y = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? -530 : -19);
                this.inner_menu.visible = true;
                this.inner_menu.height = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? 42.8 : 157.7);
                this.inner_menu.addEventListener(MouseEvent.ROLL_OVER, this.onRollOverAttached, false, 0, true);
                this.inner_menu.addEventListener(MouseEvent.ROLL_OUT, this.onRollOutAttached, false, 0, true);
                this.inner_menu.addEventListener(MouseEvent.CLICK, this.onToggleAttached, false, 0, true);
                if (this.rootClass.litePreference.data.dOptions["openMenu"])
                {
                    this.isOpen = true;
                    this.reDraw();
                }
                else
                {
                    this.inner_menu.filters = [this.inactive];
                };
            };
        }

        public function lockMode():void
        {
            if (!this.mcDraggable)
            {
                return;
            };
            if (!this.rootClass.litePreference.data.dOptions["lockMode"])
            {
                this.mcDraggable.menuBar.addEventListener(MouseEvent.MOUSE_DOWN, this.onHold, false, 0, true);
                this.mcDraggable.menuBar.addEventListener(MouseEvent.MOUSE_UP, this.onMouseRelease, false, 0, true);
            }
            else
            {
                this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHold);
                this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_UP, this.onMouseRelease);
            };
        }

        public function resetPos():void
        {
            if (this.mcDraggable)
            {
                this.mcDraggable.x = 0;
                this.mcDraggable.y = 0;
            };
            this.rootClass.litePreference.data.dmtPos.x = 0;
            this.rootClass.litePreference.data.dmtPos.y = 0;
        }

        public function onToggleMenu(_arg_1:MouseEvent):void
        {
            this.mcDraggable.menu.visible = (!(this.mcDraggable.menu.visible));
            if (this.mcDraggable.menu.visible)
            {
                this.reDraw();
            };
        }

        private function onHold(_arg_1:MouseEvent):void
        {
            this.mcDraggable.startDrag();
        }

        private function onMouseRelease(_arg_1:MouseEvent):void
        {
            this.mcDraggable.stopDrag();
            this.rootClass.litePreference.data.dmtPos = {
                "x":this.mcDraggable.x,
                "y":this.mcDraggable.y
            };
            this.rootClass.litePreference.flush();
        }

        public function cleanup():void
        {
            if (this.mcDraggable)
            {
                this.mcDraggable.menuBar.removeEventListener(MouseEvent.CLICK, this.onToggleMenu);
                this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHold);
                this.mcDraggable.menuBar.removeEventListener(MouseEvent.MOUSE_UP, this.onMouseRelease);
            }
            else
            {
                this.inner_menu.removeEventListener(MouseEvent.ROLL_OVER, this.onRollOverAttached);
                this.inner_menu.removeEventListener(MouseEvent.ROLL_OUT, this.onRollOutAttached);
                this.inner_menu.removeEventListener(MouseEvent.CLICK, this.onToggleAttached);
            };
            Mobile.events.removeEventListener(Event.CHANGE, this.onMobile);
            DropTray.close(this);
            this.rootClass.cDropsUI = null;
            this.rootClass.ui.mcPortrait.iconDrops.visible = false;
            parent.removeChild(this);
        }

        public function isMenuOpen():Boolean
        {
            return ((this.mcDraggable) ? this.mcDraggable.visible : this.isOpen);
        }

        public function onRollOverAttached(_arg_1:MouseEvent):void
        {
            if (this.isOpen)
            {
                return;
            };
            this.y = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? -521 : -28);
        }

        public function onRollOutAttached(_arg_1:MouseEvent):void
        {
            if (this.isOpen)
            {
                return;
            };
            this.y = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? -530 : -19);
        }

        public function onToggleAttached(_arg_1:MouseEvent):void
        {
            this.isOpen = (!(this.isOpen));
            if (!this.isOpen)
            {
                this.inner_menu.filters = [this.inactive];
                while (this.numChildren > 1)
                {
                    this.removeChildAt(1);
                };
                this.inner_menu.height = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? 42.8 : 157.7);
                this.inner_menu.y = 0;
                this.y = ((this.rootClass.litePreference.data.dOptions["invertMenu"]) ? -530 : -19);
            }
            else
            {
                this.inner_menu.filters = [];
                this.reDraw();
            };
        }

        public function onShow():void
        {
            if (this.mcDraggable)
            {
                this.mcDraggable.visible = (!(this.mcDraggable.visible));
            }
            else
            {
                this.inner_menu.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }

        public function onUpdate():*
        {
            this.itemCount = {};
            this.invTree.length = 0;
            if ((((this.isOpen) || (this.mcDraggable)) || (Mobile.useDropTray)))
            {
                this.reDraw();
            };
        }

        public function onBtNo(_arg_1:*):void
        {
            var _local_2:int = (this.invTree.length - 1);
            while (_local_2 >= 0)
            {
                if (this.invTree[_local_2].ItemID == _arg_1.ItemID)
                {
                    this.itemCount[this.invTree[_local_2].dID] = null;
                    this.invTree.splice(_local_2, 1);
                };
                _local_2--;
            };
            if ((((this.isOpen) || (this.mcDraggable)) || (Mobile.useDropTray)))
            {
                this.reDraw();
            };
        }

        public function isBlacklisted(_arg_1:String):Boolean
        {
            return (false);
        }

        public function cleanDSUI():void
        {
            var _local_2:MovieClip;
            var _local_3:MovieClip;
            var _local_1:* = this.rootClass.ui.getChildByName("dsUI").numChildren;
            _local_1 = (_local_1 - 2);
            while (_local_1 > -1)
            {
                _local_2 = (this.rootClass.ui.getChildByName("dsUI").getChildAt(_local_1) as MovieClip);
                _local_3 = (this.rootClass.ui.getChildByName("dsUI").getChildAt((_local_1 + 1)) as MovieClip);
                _local_2.fY = (_local_2.y = (_local_3.fY - (_local_3.fHeight + 8)));
                _local_1--;
            };
        }

        public function showItem(_arg_1:Object):void
        {
            if (this.isBlacklisted(_arg_1.sName.toUpperCase()))
            {
                return;
            };
            if (this.itemCount[_arg_1.dID] == null)
            {
                this.itemCount[_arg_1.dID] = int(_arg_1.dQty);
                this.invTree.push(_arg_1);
            }
            else
            {
                this.itemCount[_arg_1.dID] = (this.itemCount[_arg_1.dID] + int(_arg_1.dQty));
            };
            if (((Mobile.useDropTray) && (!(this.rootClass.litePreference.data.dOptions["lootFeedOff"] == true))))
            {
                LootFeed.push(this.rootClass, _arg_1, int(_arg_1.dQty));
            };
            if (Mobile.useDropTray)
            {
                this.reDraw();
                return;
            };
            if (this.mcDraggable)
            {
                this.reDraw();
                if (!this.mcDraggable.visible)
                {
                    this.rootClass.ui.mcPortrait.iconDrops.onAlert();
                };
                return;
            };
            if (this.isOpen)
            {
                this.reDraw();
            }
            else
            {
                this.rootClass.ui.mcPortrait.iconDrops.onAlert();
            };
        }

        public function acceptDrop(_arg_1:Object):void
        {
            var _local_2:int = (this.invTree.length - 1);
            while (_local_2 >= 0)
            {
                if (this.invTree[_local_2].ItemID == _arg_1.ItemID)
                {
                    this.itemCount[this.invTree[_local_2].dID] = null;
                    this.invTree.splice(_local_2, 1);
                };
                _local_2--;
            };
            if ((((this.isOpen) || (this.mcDraggable)) || (Mobile.useDropTray)))
            {
                this.reDraw();
            };
        }

        public function reDraw():void
        {
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            if (Mobile.useDropTray)
            {
                if (this.rootClass.litePreference.data.dOptions["termsAgree"])
                {
                    for each (_local_5 in this.invTree)
                    {
                        if ((this.itemCount[_local_5.dID] % ((_local_5.ItemID == 6521) ? 1000 : 100)) == 0)
                        {
                            this.qtyWarning();
                            break;
                        };
                    };
                };
                DropTray.sync(this);
                return;
            };
            var _local_1:int;
            while (((this.mcDraggable) ? this.mcDraggable.menu : this).numChildren > 1)
            {
                ((this.mcDraggable) ? this.mcDraggable.menu : this).removeChildAt(1);
            };
            var _local_2:Boolean;
            var _local_3:int;
            for each (_local_4 in this.invTree)
            {
                if ((this.itemCount[_local_4.dID] % 100) == 0)
                {
                    if (((_local_4.ItemID == 6521) && ((this.itemCount[_local_4.dID] % 1000) == 0)))
                    {
                        _local_2 = true;
                    }
                    else
                    {
                        if (_local_4.ItemID != 6521)
                        {
                            _local_2 = true;
                        };
                    };
                };
                _local_6 = new dEntry(this.rootClass, _local_4, this.itemCount[_local_4.dID]);
                if (this.rootClass.litePreference.data.dOptions["invertMenu"])
                {
                    _local_6.x = 1.5;
                    _local_6.y = ((this.mcDraggable) ? (161 + (21.5 * _local_3)) : ((24 + (21.5 * _local_3)) - 0.5));
                }
                else
                {
                    _local_6.x = 1.5;
                    _local_6.y = ((this.mcDraggable) ? (108 - (21.5 * _local_3)) : ((-16 - (21.5 * _local_3)) + 0.5));
                };
                _local_6.name = _local_4.sName;
                ((this.mcDraggable) ? this.mcDraggable.menu : this).addChild(_local_6);
                _local_1 = (_local_1 + this.itemCount[_local_4.dID]);
                _local_3++;
            };
            if (((_local_2) && (this.rootClass.litePreference.data.dOptions["termsAgree"])))
            {
                this.qtyWarning();
            };
            if (this.mcDraggable)
            {
                this.mcDraggable.txtQty.text = (" x " + _local_1);
                if (this.rootClass.litePreference.data.dOptions["invertMenu"])
                {
                    this.mcDraggable.menu.menuBG.y = 158;
                    this.mcDraggable.menu.menuBG.height = ((21.5 * _local_3) + 6);
                }
                else
                {
                    this.mcDraggable.menu.menuBG.y = ((108 - (21.5 * (_local_3 - 1))) - 3);
                    this.mcDraggable.menu.menuBG.height = ((21.5 * _local_3) + 6);
                };
            }
            else
            {
                if (this.rootClass.litePreference.data.dOptions["invertMenu"])
                {
                    this.inner_menu.y = 0;
                    this.inner_menu.height = ((_local_3 == 0) ? 47.5 : (47.5 + (21.5 * (_local_3 - 1))));
                    this.y = -521;
                }
                else
                {
                    this.inner_menu.y = (4 - (21.5 * _local_3));
                    this.inner_menu.height = ((_local_3 == 0) ? 157.7 : (157.7 + (21.5 * (_local_3 - 1))));
                    this.y = -28;
                };
            };
        }

        private function qtyWarning():void
        {
            var _local_1:* = new ModalMC();
            var _local_2:* = {};
            _local_2.strBody = "You have an item that's over the 100x quantity threshold! Please pick up your drops before you bug out!";
            _local_2.callback = null;
            _local_2.btns = "mono";
            _local_2.glow = "red,medium";
            this.rootClass.ui.ModalStack.addChild(_local_1);
            _local_1.init(_local_2);
        }

        private function onMobile(_arg_1:Event):void
        {
            this.applyMobile();
        }

        public function refreshMode():void
        {
            this.applyMobile();
        }

        private function applyMobile():void
        {
            var _local_1:Boolean;
            _local_1 = Mobile.useDropTray;
            this.visible = (!(_local_1));
            this.rootClass.ui.mcPortrait.iconDrops.visible = (!(_local_1));
            if (_local_1)
            {
                DropTray.sync(this);
                return;
            };
            DropTray.close(this);
            if (((this.isOpen) || (this.mcDraggable)))
            {
                this.reDraw();
            };
            if (((this.invTree.length > 0) && ((this.mcDraggable) ? (!(this.mcDraggable.visible)) : (!(this.isOpen)))))
            {
                this.rootClass.ui.mcPortrait.iconDrops.onAlert();
            };
        }

        public function requestDrop(_arg_1:Object, _arg_2:Boolean=true):Boolean
        {
            var _local_3:* = this.rootClass.world.myAvatar;
            var _local_4:String;
            if (this.rootClass.isHouseItem(_arg_1))
            {
                if (_local_3.houseitems.length >= _local_3.objData.iHouseSlots)
                {
                    _local_4 = "House Inventory Full!";
                };
            }
            else
            {
                if (InvCat.isFullFor(_local_3.items, _arg_1, _local_3.objData.iBagSlots))
                {
                    _local_4 = ((InvCat.isMisc(_arg_1)) ? "Misc Inventory Full!" : "Item Inventory Full!");
                };
            };
            this.rootClass.stage.focus = null;
            if (_local_4 != null)
            {
                if (_arg_2)
                {
                    this.rootClass.MsgBox.notify(_local_4);
                };
                return (false);
            };
            this.rootClass.sfc.sendXtMessage("zm", "getDrop", [_arg_1.ItemID], "str", this.rootClass.world.curRoom);
            return (true);
        }

        public function declineDrop(_arg_1:Object):void
        {
            this.rootClass.stage.focus = null;
            if (!this.rootClass.litePreference.data.dOptions["warnDecline"])
            {
                this.onBtNo(_arg_1);
                return;
            };
            var _local_2:* = new ModalMC();
            var _local_3:* = {};
            _local_3.strBody = (("Are you sure you want to decline the drop for " + _arg_1.sName) + "?");
            _local_3.callback = this.onDeclineConfirm;
            _local_3.params = {
                "sName":_arg_1.sName,
                "ItemID":_arg_1.ItemID
            };
            _local_3.glow = "red,medium";
            _local_3.btns = "dual";
            this.rootClass.stage.addChild(_local_2);
            _local_2.init(_local_3);
        }

        private function onDeclineConfirm(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.onBtNo(_arg_1);
            };
            this.rootClass.stage.focus = null;
        }

        public function previewDrop(_arg_1:Object):void
        {
            if (this.rootClass.ui.getChildByName("qRewardPrev"))
            {
                this.rootClass.ui.getChildByName("qRewardPrev").fClose();
            };
            var _local_2:* = this.rootClass.ui.addChild(new qRewardPrev(_arg_1));
            _local_2.world = this.rootClass.world;
            _local_2.rootClass = this.rootClass;
            _local_2.isDropPreview();
            _local_2.open();
            this.rootClass.stage.focus = null;
        }

        public function blacklist(_arg_1:Object):void
        {
            var _local_2:* = new ModalMC();
            var _local_3:* = {};
            _local_3.glow = "red,medium";
            if (_arg_1.sName.indexOf("Item of Digital Awesomeness.") > -1)
            {
                _local_3.strBody = "You can NOT block IoDAs!";
                _local_3.callback = null;
                _local_3.btns = "mono";
            }
            else
            {
                _local_3.strBody = (("Are you sure you want to add " + _arg_1.sName) + " to the item block list?");
                _local_3.callback = this.onBlacklistConfirm;
                _local_3.params = {
                    "sName":_arg_1.sName,
                    "ItemID":_arg_1.ItemID
                };
                _local_3.btns = "dual";
            };
            this.rootClass.stage.addChild(_local_2);
            _local_2.init(_local_3);
        }

        private function onBlacklistConfirm(_arg_1:Object):void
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
                this.onBtNo(_arg_1);
            };
            this.rootClass.stage.focus = null;
        }


    }
}//package liteAssets.draw

