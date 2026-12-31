// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//OFrameMC

package 
{
    import flash.display.MovieClip;
    import liteAssets.mobile.TouchScroll;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.utils.*;

    public class OFrameMC extends MovieClip 
    {

        public var bg:MovieClip;
        public var cntMask:MovieClip;
        public var t1:MovieClip;
        internal var world:MovieClip;
        internal var rootClass:MovieClip;
        public var fData:Object = null;
        internal var uli:int;
        internal var isOpen:Boolean = false;
        internal var mc:MovieClip;
        internal var tcnt:MovieClip;
        internal var mDown:Boolean = false;
        internal var hRun:int = 0;
        internal var dRun:int = 0;
        internal var mbY:int = 0;
        internal var mhY:int = 0;
        internal var mbD:int = 0;
        private var touch:TouchScroll;

        public function OFrameMC()
        {
            addFrameScript(0, this.frame1, 5, this.frame6, 9, this.frame10);
            this.mc = MovieClip(this);
            if (stage)
            {
                this.rootClass = (stage.getChildAt(0) as MovieClip);
            }
            else
            {
                addEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage, false, 0, true);
            };
        }

        private function onAddedToStage(_arg_1:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage);
            this.rootClass = (stage.getChildAt(0) as MovieClip);
        }

        public function fOpenWith(_arg_1:*):*
        {
            this.fData = _arg_1;
            this.isOpen = true;
            this.clearCnt();
            if (this.mc.currentLabel != "Idle")
            {
                this.mc.gotoAndPlay("Open");
            }
            else
            {
                this.update();
            };
        }

        public function fClose():*
        {
            var _local_2:*;
            var _local_3:*;
            this.isOpen = false;
            this.fData = {};
            this.detachTouch();
            var _local_1:* = this.mc.getChildByName("cnt");
            if (_local_1 != null)
            {
                _local_2 = _local_1.scr;
                _local_3 = _local_1.cnt;
                if (((_local_2) && (_local_2.hit)))
                {
                    _local_2.hit.removeEventListener(MouseEvent.MOUSE_DOWN, this.scrDown);
                };
                if (((_local_2) && (_local_2.h)))
                {
                    _local_2.h.removeEventListener(Event.ENTER_FRAME, this.hEF);
                };
                if (_local_3)
                {
                    _local_3.removeEventListener(Event.ENTER_FRAME, this.dEF);
                };
            };
            if (stage)
            {
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
            };
            this.clearCnt();
            if (this.mc.currentLabel != "Init")
            {
                if (this.mc.currentLabel == "Idle")
                {
                    this.mc.gotoAndPlay("Close");
                }
                else
                {
                    this.mc.gotoAndStop("Init");
                };
            };
        }

        public function update():*
        {
            var _local_1:String;
            var _local_2:Class;
            var _local_3:MovieClip;
            var _local_4:Class;
            var _local_5:Object;
            var _local_8:String;
            var _local_9:MovieClip;
            var _local_10:MovieClip;
            var _local_11:MovieClip;
            this.clearCnt();
            var _local_6:int;
            var _local_7:int;
            switch (this.fData.typ)
            {
                case "userListA":
                    _local_1 = "mcUListA";
                    if (!ApplicationDomain.currentDomain.hasDefinition(_local_1))
                    {
                        trace(((("[Load] ERR missing linkage " + _local_1) + " OFrameMC ") + this.fData.typ));
                        return;
                    };
                    _local_2 = (getDefinitionByName(_local_1) as Class);
                    _local_3 = (this.mc.addChild(new (_local_2)()) as MovieClip);
                    _local_3.name = "cnt";
                    _local_3.x = 10;
                    _local_3.y = ((this.t1.y + this.t1.height) + 4);
                    _local_3.mask = this.cntMask;
                    _local_3.scr.buttonMode = true;
                    this.t1.txtTitle.text = "Users in your area";
                    this.t1.txtSubTitle.text = "/who";
                    _local_6 = 0;
                    this.tcnt = MovieClip(this.mc.getChildByName("cnt"));
                    this.tcnt.strMeta.text = "Class";
                    for (_local_8 in this.fData.ul)
                    {
                        _local_5 = this.tcnt.cnt.addChild(new mcUListAItem());
                        _local_5.ID = this.fData.ul[_local_8].ID;
                        _local_5.txtName.text = this.fData.ul[_local_8].sName;
                        _local_5.txtMeta.text = this.fData.ul[_local_8].sClass;
                        _local_5.txtLevel.text = this.fData.ul[_local_8].iLvl;
                        _local_5.addEventListener(MouseEvent.CLICK, this.uNameClick, false, 0, true);
                        _local_5.buttonMode = true;
                        _local_5.y = (_local_6 * 20);
                        _local_6++;
                    };
                    _local_9 = this.tcnt.scr;
                    if (this.tcnt.cnt.height < this.tcnt.cntMask.height)
                    {
                        _local_9.visible = false;
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.cntMask.width / 2)));
                        };
                    }
                    else
                    {
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.width / 2)));
                        };
                        _local_10 = this.tcnt.cntMask;
                        _local_11 = this.tcnt.cnt;
                        _local_9.visible = true;
                        _local_9.h.height = int(((_local_10.height / _local_11.height) * _local_9.b.height));
                        this.hRun = (_local_9.b.height - _local_9.h.height);
                        this.dRun = ((_local_11.height - _local_10.height) + 5);
                        _local_9.h.y = 0;
                        _local_11.oy = (_local_11.y = _local_9.y);
                        _local_9.visible = false;
                        _local_9.hit.alpha = 0;
                        this.mDown = false;
                        if (_local_11.height > _local_9.b.height)
                        {
                            _local_9.visible = true;
                            _local_9.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                            _local_9.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                            _local_11.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                            this.attachTouch();
                        };
                    };
                    this.tcnt.cnt.iproto.visible = false;
                    break;
                case "userListFriends":
                    _local_1 = "mcUListA";
                    if (!ApplicationDomain.currentDomain.hasDefinition(_local_1))
                    {
                        trace(((("[Load] ERR missing linkage " + _local_1) + " OFrameMC ") + this.fData.typ));
                        return;
                    };
                    _local_2 = (getDefinitionByName(_local_1) as Class);
                    _local_3 = (this.mc.addChild(new (_local_2)()) as MovieClip);
                    _local_3.name = "cnt";
                    _local_3.x = 10;
                    _local_3.y = ((this.t1.y + this.t1.height) + 4);
                    _local_3.mask = this.cntMask;
                    _local_3.scr.buttonMode = true;
                    this.t1.txtTitle.text = ((("Friends List - " + this.fData.ul.length) + "/") + String(this.rootClass.iMaxFriends));
                    this.t1.txtSubTitle.text = "/friends";
                    _local_6 = 0;
                    this.tcnt = MovieClip(this.mc.getChildByName("cnt"));
                    this.tcnt.strMeta.text = "Server";
                    _local_7 = 0;
                    while (_local_7 < this.fData.ul.length)
                    {
                        _local_5 = this.tcnt.cnt.addChild(new mcUListAItem());
                        _local_5.ID = this.fData.ul[_local_7].ID;
                        _local_5.txtName.text = this.fData.ul[_local_7].sName;
                        _local_5.txtMeta.text = this.fData.ul[_local_7].sServer;
                        _local_5.txtLevel.text = this.fData.ul[_local_7].iLvl;
                        _local_5.addEventListener(MouseEvent.CLICK, this.uNameClick, false, 0, true);
                        _local_5.buttonMode = true;
                        _local_5.y = (_local_6 * 20);
                        _local_6++;
                        if (this.fData.ul[_local_7].sServer == "Offline")
                        {
                            _local_5.transform.colorTransform = new ColorTransform(1, 1, 1, 1, -100, -100, -100, 0);
                        };
                        _local_7++;
                    };
                    _local_9 = this.tcnt.scr;
                    if (this.tcnt.cnt.height < this.tcnt.cntMask.height)
                    {
                        _local_9.visible = false;
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.cntMask.width / 2)));
                        };
                    }
                    else
                    {
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.width / 2)));
                        };
                        _local_10 = this.tcnt.cntMask;
                        _local_11 = this.tcnt.cnt;
                        _local_9.visible = true;
                        _local_9.h.height = int(((_local_10.height / _local_11.height) * _local_9.b.height));
                        this.hRun = (_local_9.b.height - _local_9.h.height);
                        this.dRun = ((_local_11.height - _local_10.height) + 5);
                        _local_9.h.y = 0;
                        _local_11.oy = (_local_11.y = _local_9.y);
                        _local_9.visible = false;
                        _local_9.hit.alpha = 0;
                        this.mDown = false;
                        if (_local_11.height > _local_9.b.height)
                        {
                            _local_9.visible = true;
                            _local_9.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                            _local_9.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                            _local_11.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                            this.attachTouch();
                        };
                    };
                    this.tcnt.cnt.iproto.visible = false;
                    break;
                case "userListGuild":
                    _local_1 = "mcUListA";
                    if (!ApplicationDomain.currentDomain.hasDefinition(_local_1))
                    {
                        trace(((("[Load] ERR missing linkage " + _local_1) + " OFrameMC ") + this.fData.typ));
                        return;
                    };
                    _local_2 = (getDefinitionByName(_local_1) as Class);
                    _local_3 = (this.mc.addChild(new (_local_2)()) as MovieClip);
                    _local_3.name = "cnt";
                    _local_3.x = 10;
                    _local_3.y = ((this.t1.y + this.t1.height) + 4);
                    _local_3.mask = this.cntMask;
                    _local_3.scr.buttonMode = true;
                    this.t1.txtTitle.text = "Guild Members";
                    this.t1.txtSubTitle.text = "/guild";
                    _local_6 = 0;
                    this.tcnt = MovieClip(this.mc.getChildByName("cnt"));
                    this.tcnt.strMeta.text = "Server";
                    _local_7 = 0;
                    while (_local_7 < this.fData.ul.length)
                    {
                        _local_5 = this.tcnt.cnt.addChild(new mcUListAItem());
                        _local_5.ID = this.fData.ul[_local_7].ID;
                        _local_5.txtName.text = this.fData.ul[_local_7].userName;
                        _local_5.txtMeta.text = this.fData.ul[_local_7].Server;
                        _local_5.txtLevel.text = this.fData.ul[_local_7].Level;
                        _local_5.addEventListener(MouseEvent.CLICK, this.uNameClick, false, 0, true);
                        _local_5.buttonMode = true;
                        _local_5.y = (_local_6 * 20);
                        _local_6++;
                        if (this.fData.ul[_local_7].sServer == "Offline")
                        {
                            _local_5.transform.colorTransform = new ColorTransform(1, 1, 1, 1, -100, -100, -100, 0);
                        };
                        _local_7++;
                    };
                    _local_9 = this.tcnt.scr;
                    if (this.tcnt.cnt.height < this.tcnt.cntMask.height)
                    {
                        _local_9.visible = false;
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.cntMask.width / 2)));
                        };
                    }
                    else
                    {
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.width / 2)));
                        };
                        _local_10 = this.tcnt.cntMask;
                        _local_11 = this.tcnt.cnt;
                        _local_9.visible = true;
                        _local_9.h.height = int(((_local_10.height / _local_11.height) * _local_9.b.height));
                        this.hRun = (_local_9.b.height - _local_9.h.height);
                        this.dRun = ((_local_11.height - _local_10.height) + 5);
                        _local_9.h.y = 0;
                        _local_11.oy = (_local_11.y = _local_9.y);
                        _local_9.visible = false;
                        _local_9.hit.alpha = 0;
                        this.mDown = false;
                        if (_local_11.height > _local_9.b.height)
                        {
                            _local_9.visible = true;
                            _local_9.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                            _local_9.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                            _local_11.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                            this.attachTouch();
                        };
                    };
                    this.tcnt.cnt.iproto.visible = false;
                    break;
                case "userListIgnore":
                    _local_1 = "mcUListB";
                    if (!ApplicationDomain.currentDomain.hasDefinition(_local_1))
                    {
                        trace(((("[Load] ERR missing linkage " + _local_1) + " OFrameMC ") + this.fData.typ));
                        return;
                    };
                    _local_2 = (getDefinitionByName(_local_1) as Class);
                    _local_3 = (this.mc.addChild(new (_local_2)()) as MovieClip);
                    _local_3.name = "cnt";
                    _local_3.x = 10;
                    _local_3.y = ((this.t1.y + this.t1.height) + 4);
                    _local_3.mask = this.cntMask;
                    _local_3.scr.buttonMode = true;
                    this.t1.txtTitle.text = "Ignore List";
                    this.t1.txtSubTitle.text = "";
                    _local_6 = 0;
                    this.tcnt = MovieClip(this.mc.getChildByName("cnt"));
                    this.fData.ul = [];
                    for each (_local_8 in this.rootClass.chatF.ignoreList.data.users)
                    {
                        this.fData.ul.push({"sName":_local_8});
                    };
                    _local_7 = 0;
                    while (_local_7 < this.fData.ul.length)
                    {
                        _local_5 = this.tcnt.cnt.addChild(new mcUListBItem());
                        _local_5.txtName.text = this.fData.ul[_local_7].sName;
                        _local_5.addEventListener(MouseEvent.CLICK, this.uNameClick, false, 0, true);
                        _local_5.buttonMode = true;
                        _local_5.y = (_local_6 * 20);
                        _local_6++;
                        _local_7++;
                    };
                    _local_9 = this.tcnt.scr;
                    if (this.tcnt.cnt.height < this.tcnt.cntMask.height)
                    {
                        _local_9.visible = false;
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.cntMask.width / 2)));
                        };
                    }
                    else
                    {
                        if (this.mc.bg)
                        {
                            _local_3.x = int(((this.mc.bg.x + (this.mc.bg.width / 2)) - (_local_3.width / 2)));
                        };
                        _local_10 = this.tcnt.cntMask;
                        _local_11 = this.tcnt.cnt;
                        _local_9.visible = true;
                        _local_9.h.height = int(((_local_10.height / _local_11.height) * _local_9.b.height));
                        this.hRun = (_local_9.b.height - _local_9.h.height);
                        this.dRun = ((_local_11.height - _local_10.height) + 5);
                        _local_9.h.y = 0;
                        _local_11.oy = (_local_11.y = _local_9.y);
                        _local_9.visible = false;
                        _local_9.hit.alpha = 0;
                        this.mDown = false;
                        if (_local_11.height > _local_9.b.height)
                        {
                            _local_9.visible = true;
                            _local_9.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                            _local_9.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                            _local_11.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                            this.attachTouch();
                        };
                    };
                    this.tcnt.cnt.iproto.visible = false;
                    break;
            };
            if (this.mc.bg.btnClose)
            {
                this.mc.bg.btnClose.addEventListener(MouseEvent.CLICK, this.closeClick, false, 0, true);
            };
            if (this.mc.bg)
            {
                if (this.mc.bg.fx)
                {
                    this.mc.bg.fx.visible = false;
                };
                if (this.mc.bg.btnWiki)
                {
                    this.mc.bg.btnWiki.visible = false;
                };
                if (this.mc.bg.btnPin)
                {
                    this.mc.bg.btnPin.visible = false;
                };
                if (this.mc.bg.btnTry)
                {
                    this.mc.bg.btnTry.visible = false;
                };
            };
        }

        private function detachTouch():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
        }

        private function attachTouch():void
        {
            this.detachTouch();
            this.touch = TouchScroll.attach(this.tcnt, this.touchGet, this.touchSet, this.touchMax);
        }

        private function touchMax():Number
        {
            if (((this.hRun <= 0) || (this.dRun <= 0)))
            {
                return (0);
            };
            return (this.dRun);
        }

        private function touchGet():Number
        {
            if (this.hRun <= 0)
            {
                return (0);
            };
            return ((this.tcnt.scr.h.y / this.hRun) * this.dRun);
        }

        private function touchSet(_arg_1:Number):void
        {
            if ((((this.mDown) || (this.hRun <= 0)) || (this.dRun <= 0)))
            {
                return;
            };
            this.tcnt.scr.h.y = ((_arg_1 / this.dRun) * this.hRun);
        }

        private function clearCnt():*
        {
            this.detachTouch();
            var _local_1:* = this.mc.getChildByName("cnt");
            if (_local_1 != null)
            {
                this.mc.removeChild(_local_1);
            };
        }

        private function closeClick(_arg_1:MouseEvent):*
        {
            this.fClose();
        }

        private function uNameClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.rootClass.debugMessage(("User clicked: " + _local_2.txtName.text));
            var _local_3:* = {};
            if (("ID" in _local_2))
            {
                _local_3.ID = _local_2.ID;
            };
            _local_3.strUsername = _local_2.txtName.text;
            if (((this.fData.typ == "userListFriends") && (!(_local_2.txtMeta.text == this.rootClass.objServerInfo.sName))))
            {
                this.rootClass.ui.cMenu.fOpenWith("offline", _local_3);
            }
            else
            {
                if (((this.fData.typ == "userListFriends") && (_local_2.txtMeta.text == this.rootClass.objServerInfo.sName)))
                {
                    this.rootClass.ui.cMenu.fOpenWith("friend", _local_3);
                }
                else
                {
                    if (this.fData.typ == "userListIgnore")
                    {
                        this.rootClass.ui.cMenu.fOpenWith("ignored", _local_3);
                    }
                    else
                    {
                        this.rootClass.ui.cMenu.fOpenWith("user", _local_3);
                    };
                };
            };
        }

        private function scrUp(_arg_1:MouseEvent):*
        {
            this.mDown = false;
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
        }

        private function scrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(this.tcnt.scr.h.y);
            this.mDown = true;
            stage.addEventListener(MouseEvent.MOUSE_UP, this.scrUp);
        }

        private function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = this.tcnt.scr;
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
                {
                    _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
                };
                if (_local_2.h.y < 0)
                {
                    _local_2.h.y = 0;
                };
            };
        }

        private function dEF(_arg_1:Event):*
        {
            var _local_2:* = this.tcnt.scr;
            var _local_3:* = MovieClip(_arg_1.currentTarget);
            var _local_4:* = (-(_local_2.h.y) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + _local_3.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }

        internal function frame1():*
        {
            stop();
        }

        internal function frame6():*
        {
            this.update();
        }

        internal function frame10():*
        {
            stop();
        }


    }
}//package 

