// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcMenu_298

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;
    import flash.external.*;
    import flash.accessibility.*;
    import flash.errors.*;
    import flash.net.drm.*;
    import flash.text.ime.*;

    public dynamic class mcMenu_298 extends MovieClip 
    {

        public var btnBag:SimpleButton;
        public var btnBook:SimpleButton;
        public var btnChar:MovieClip;
        public var btnHouse:MovieClip;
        public var btnMap:SimpleButton;
        public var btnMenu:SimpleButton;
        public var btnOption:SimpleButton;
        public var btnQuest:MovieClip;
        public var btnRest:SimpleButton;
        public var menu:*;

        public function mcMenu_298()
        {
            addFrameScript(0, this.frame1);
        }

        public function onMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            if ((((!(_local_2)) || (!(_local_2.ui))) || (!(_local_2.ui.ToolTip))))
            {
                return;
            };
            var _local_3:* = _local_2.ui.ToolTip;
            switch (_arg_1.currentTarget.name)
            {
                case "btnRest":
                    _local_3.openWith({"str":"Rest"});
                    return;
                case "btnBag":
                    _local_3.openWith({"str":"Inventory"});
                    return;
                case "btnTemp":
                    _local_3.openWith({"str":"Temp Inventory"});
                    return;
                case "btnMenu":
                    _local_3.openWith({"str":"Game Menu"});
                    return;
                case "btnMap":
                    _local_3.openWith({"str":"Map"});
                    return;
                case "btnOption":
                    _local_3.openWith({"str":"Options"});
                    return;
                case "btnQuest":
                    _local_3.openWith({"str":"Quests"});
                    return;
                case "btnBook":
                    _local_3.openWith({"str":"Book of Lore"});
                    return;
                case "btnHouse":
                    _local_3.openWith({"str":"House"});
                    return;
                case "btnChar":
                    if (this.menu == null)
                    {
                        _local_3.openWith({"str":"Character"});
                    };
                    return;
            };
        }

        public function onMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            if ((((!(_local_2)) || (!(_local_2.ui))) || (!(_local_2.ui.ToolTip))))
            {
                return;
            };
            _local_2.ui.ToolTip.close();
        }

        public function onMouseClick(_arg_1:MouseEvent):*
        {
            var _local_3:*;
            var _local_4:*;
            var _local_5:MovieClip;
            var _local_2:MovieClip = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            if (!_local_2)
            {
                return;
            };
            if (((!(MovieClip(Game.root) == null)) && (!(MovieClip(Game.root).mixer == null))))
            {
                MovieClip(Game.root).mixer.playSound("Click");
            };
            if (_arg_1.currentTarget.name != "btnMenu")
            {
                if (_local_2.menuClose != null)
                {
                    _local_2.menuClose();
                };
            };
            switch (_arg_1.currentTarget.name)
            {
                case "btnRest":
                    this.handleMenu(null);
                    _local_3 = parent;
                    _local_4 = ((_local_3) ? _local_3.parent : null);
                    _local_5 = ((_local_4) ? (_local_4.parent as MovieClip) : null);
                    if ((((_local_5) && (_local_5.world)) && (!(_local_5.world.rest == null))))
                    {
                        _local_5.world.rest();
                    };
                    return;
                case "btnBag":
                    this.handleMenu(null);
                    this.toggleInventory();
                    return;
                case "btnMenu":
                    this.handleMenu(null);
                    _local_2.MenuShow();
                    return;
                case "btnMap":
                    if (((_local_2.ui) && (_local_2.ui.mcPopup)))
                    {
                        if (_local_2.ui.mcPopup.currentLabel == "Map")
                        {
                            _local_2.ui.mcPopup.onClose();
                        }
                        else
                        {
                            this.handleMenu(null);
                            _local_2.ui.mcPopup.fOpen("Map");
                        };
                    };
                    return;
                case "btnBook":
                    if (((_local_2.ui) && (_local_2.ui.mcPopup)))
                    {
                        if (_local_2.ui.mcPopup.currentLabel == "Book")
                        {
                            _local_2.ui.mcPopup.onClose();
                        }
                        else
                        {
                            this.handleMenu(null);
                            _local_2.ui.mcPopup.fOpen("Book");
                        };
                    };
                    return;
                case "btnOption":
                    if (((_local_2.ui) && (_local_2.ui.mcPopup)))
                    {
                        if (_local_2.ui.mcPopup.currentLabel == "Option")
                        {
                            _local_2.ui.mcPopup.onClose();
                        }
                        else
                        {
                            this.handleMenu(null);
                            _local_2.ui.mcPopup.fOpen("Option");
                        };
                    };
                    return;
                case "btnQuest":
                    this.handleMenu(MovieClip(_arg_1.currentTarget));
                    return;
                case "btnHouse":
                    if (_local_2.world)
                    {
                        if (((((_local_2.world.strMapName) && (_local_2.world.strMapName.toLowerCase() == "house")) && (!(_local_2.world.isMyHouse == null))) && (_local_2.world.isMyHouse())))
                        {
                            if (_local_2.world.moveToCell != null)
                            {
                                _local_2.world.moveToCell("Enter", "Spawn");
                            };
                            return;
                        };
                        if (((!(_local_2.world.isHouseEquipped == null)) && (_local_2.world.isHouseEquipped())))
                        {
                            if ((((!(_local_2.world.gotoHouse == null)) && (_local_2.sfc)) && (_local_2.sfc.myUserName)))
                            {
                                _local_2.world.gotoHouse(_local_2.sfc.myUserName);
                            };
                        }
                        else
                        {
                            if (_local_2.world.gotoTown != null)
                            {
                                _local_2.world.gotoTown("buyhouse", "Enter", "Spawn");
                            };
                        };
                    };
                    return;
                case "btnChar":
                    this.handleMenu(MovieClip(_arg_1.currentTarget));
                    return;
            };
        }

        public function handleMenu(_arg_1:MovieClip):void
        {
            var _local_2:MovieClip;
            var _local_3:MovieClip;
            var _local_4:MovieClip;
            var _local_5:MovieClip;
            if (_arg_1 == null)
            {
                if (this.menu == null)
                {
                    return;
                };
                _local_2 = MovieClip(this.getChildByName(this.menu.btnOpen));
                if (((_local_2) && (this.menu.mcMenu)))
                {
                    _local_2.removeChild(this.menu.mcMenu);
                };
                this.menu = null;
                return;
            };
            if (this.menu == null)
            {
                _local_3 = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
                if (_local_3)
                {
                    this.menu = new interfaceMenu(_arg_1.buttons, _arg_1.name, _local_3);
                    if (((this.menu) && (this.menu.mcMenu)))
                    {
                        _arg_1.addChild(this.menu.mcMenu);
                    };
                };
            }
            else
            {
                if (((_arg_1 == null) || (this.menu.btnOpen == _arg_1.name)))
                {
                    if (((this.menu) && (this.menu.mcMenu)))
                    {
                        _arg_1.removeChild(this.menu.mcMenu);
                    };
                    this.menu = null;
                }
                else
                {
                    _local_4 = MovieClip(this.getChildByName(this.menu.btnOpen));
                    if ((((_local_4) && (this.menu)) && (this.menu.mcMenu)))
                    {
                        _local_4.removeChild(this.menu.mcMenu);
                    };
                    this.menu = null;
                    _local_5 = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
                    if (_local_5)
                    {
                        this.menu = new interfaceMenu(_arg_1.buttons, _arg_1.name, _local_5);
                        if (((this.menu) && (this.menu.mcMenu)))
                        {
                            _arg_1.addChild(this.menu.mcMenu);
                        };
                    };
                };
            };
        }

        public function toggleTempInventory():void
        {
            var _local_1:MovieClip = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            if (((((!(_local_1)) || (!(_local_1.world))) || (!(_local_1.ui))) || (!(_local_1.ui.mcPopup))))
            {
                return;
            };
            if (!_local_1.world.uiLock)
            {
                if (_local_1.ui.mcPopup.currentLabel == "Temp")
                {
                    if (_local_1.ui.mcPopup.onClose != null)
                    {
                        _local_1.ui.mcPopup.onClose();
                    };
                }
                else
                {
                    if (_local_1.ui.mcPopup.fOpen != null)
                    {
                        _local_1.ui.mcPopup.fOpen("Temp");
                    };
                };
            };
        }

        public function toggleInventory():void
        {
            var _local_2:MovieClip;
            var _local_1:MovieClip = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            if (((((!(_local_1)) || (!(_local_1.world))) || (!(_local_1.ui))) || (!(_local_1.ui.mcPopup))))
            {
                return;
            };
            if (!_local_1.world.uiLock)
            {
                if (((_local_1.ui.mcPopup.currentLabel == "Inventory") || (_local_1.ui.mcPopup.currentLabel == "HouseInventory")))
                {
                    _local_2 = (_local_1.ui.mcPopup.getChildByName("mcInventory") as MovieClip);
                    if (((_local_2) && (!(_local_2.fClose == null))))
                    {
                        _local_2.fClose();
                    };
                }
                else
                {
                    if (_local_1.ui.mcPopup.fOpen != null)
                    {
                        _local_1.ui.mcPopup.fOpen("Inventory");
                    };
                };
            };
        }

        internal function frame1():*
        {
            this.btnRest.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnRest.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnBag.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnBag.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnMenu.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnMenu.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnMap.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnMap.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnOption.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnOption.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnQuest.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnQuest.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnRest.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnBag.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnMenu.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnOption.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnMap.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnQuest.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnBook.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnBook.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnBook.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnHouse.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnHouse.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnHouse.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
            this.btnChar.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnChar.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnChar.addEventListener(MouseEvent.CLICK, this.onMouseClick, false, 0, true);
        }


    }
}//package spider_fla

