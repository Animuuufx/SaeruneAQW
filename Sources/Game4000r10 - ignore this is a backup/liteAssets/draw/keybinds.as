// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.keybinds

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import liteAssets.mobile.TouchScroll;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
    import flash.display.Stage;
    import flash.events.Event;
    import fl.controls.*;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.utils.*;
    import liteAssets.listOptionsItem.*;

    public class keybinds extends MovieClip 
    {

        public var SBar:MovieClip;
        public var a1:MovieClip;
        public var a2:MovieClip;
        public var bg:MovieClip;
        public var btnClose:SimpleButton;
        public var btnReset:SimpleButton;
        public var cntMask:MovieClip;
        public var frame:MovieClip;
        public var txtSearch:TextField;
        public var optObj:*;
        public var optItem:*;
        public var Len:*;
        public var optionList:*;
        public var hRun:Number;
        public var dRun:Number;
        public var oy:Number;
        public var mDown:Boolean;
        public var mbY:int;
        public var mbD:int;
        public var mhY:int;
        public var pos:int;
        public var i:int;
        public var optionGet:Array;
        private var toolTip:*;
        private var touch:TouchScroll;
        internal var r:MovieClip;
        internal var sDown:Boolean;

        public function keybinds(_arg_1:MovieClip)
        {
            this.r = _arg_1;
            this.x = 480.3;
            this.y = 259.35;
            this.toolTip = _arg_1.ui.ToolTip;
            this.initOptions();
            this.redraw(this.optionGet);
            this.SBar.h.addEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_UP, this.onScrUp, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
            this.touch = TouchScroll.attach(this, this.touchGet, this.touchSet, this.touchMax);
            this.txtSearch.addEventListener(Event.CHANGE, this.onSearch, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onClose, false, 0, true);
            this.btnReset.addEventListener(MouseEvent.CLICK, this.onReset, false, 0, true);
        }

        public function onReset(_arg_1:MouseEvent):void
        {
            var _local_3:*;
            this.r.initKeybindPref(true);
            var _local_2:int;
            while (_local_2 < 6)
            {
                _local_3 = this.r.ui.mcInterface.getChildByName(("keyA" + _local_2));
                _local_3.text = (_local_2 + 1).toString();
                _local_3.mouseEnabled = false;
                _local_2++;
            };
            this.cleanup();
            this.parent.removeChild(this);
        }

        public function cleanup():void
        {
            var _local_1:int;
            var _local_2:DisplayObject;
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
            this.SBar.h.removeEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown);
            this.removeEventListener(MouseEvent.MOUSE_UP, this.onScrUp);
            this.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel);
            this.txtSearch.removeEventListener(Event.CHANGE, this.onSearch);
            this.btnClose.removeEventListener(MouseEvent.CLICK, this.onClose);
            this.btnReset.removeEventListener(MouseEvent.CLICK, this.onReset);
            if (this.optionList != null)
            {
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.hEF);
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.dEF);
                _local_1 = 0;
                while (_local_1 < this.optionList.numChildren)
                {
                    _local_2 = this.optionList.getChildAt(_local_1);
                    _local_2.removeEventListener(MouseEvent.MOUSE_OVER, this.onOver);
                    _local_2.removeEventListener(MouseEvent.MOUSE_OUT, this.onOut);
                    _local_1++;
                };
            };
            this.toolTip = null;
            this.r = null;
        }

        public function initOptions():void
        {
            this.optionGet = [{
                "strName":"Camera Tool",
                "sDesc":"Launches Camera Tool"
            }, {
                "strName":"World Camera",
                "sDesc":"Launches World Camera"
            }, {
                "strName":"Target Random Monster",
                "sDesc":"Targets a random monster in your room if available"
            }, {
                "strName":"Inventory",
                "sDesc":"Opens your inventory"
            }, {
                "strName":"Bank",
                "sDesc":"Opens the bank if you have a bank pet or bank cape in your inventory"
            }, {
                "strName":"Quest Log",
                "sDesc":"Opens your quest log where you can turn in your completed quests"
            }, {
                "strName":"Friends List",
                "sDesc":"Opens your friends list"
            }, {
                "strName":"Character Panel",
                "sDesc":"Opens the character panel"
            }, {
                "strName":"Player HP Bar",
                "sDesc":"Toggles the appearance of an HP bar above all player heads"
            }, {
                "strName":"Options",
                "sDesc":"Opens the options"
            }, {
                "strName":"Area List",
                "sDesc":"Opens up the /who list that shows who's in the map"
            }, {
                "strName":"Jump",
                "sDesc":"Makes your player do the jump animation"
            }, {
                "strName":"Auto Attack",
                "sDesc":"Activates the attack that every class knows"
            }, {
                "strName":"Skill 1",
                "sDesc":"Actives the first skill of your class if available"
            }, {
                "strName":"Skill 2",
                "sDesc":"Actives the second skill of your class if available"
            }, {
                "strName":"Skill 3",
                "sDesc":"Actives the third skill of your class if available"
            }, {
                "strName":"Skill 4",
                "sDesc":"Actives the fourth skill of your class if available"
            }, {
                "strName":"Skill 5",
                "sDesc":"Actives the potion slot if available"
            }, {
                "strName":"Travel Menu's Travel",
                "sDesc":"The keybind used to travel to the next map in the list for the Travel Menu"
            }, {
                "strName":"World Camera's Hide",
                "sDesc":"The keybind used to hide the World Camera's ui"
            }, {
                "strName":"Rest",
                "sDesc":"Your character will start resting to restore HP / MP"
            }, {
                "strName":"Hide Monsters",
                "sDesc":"Toggles the hide monsters function located on your player portrait"
            }, {
                "strName":"Hide Players",
                "sDesc":"Toggles the hide players feature"
            }, {
                "strName":"Cancel Target",
                "sDesc":"Cancels your target if available. Cooldown is your auto attack speed. (Has a minimum cooldown of 2 seconds)"
            }, {
                "strName":"Hide UI",
                "sDesc":"Hides portraits and map information located on the bottom right"
            }, {
                "strName":"Battle Analyzer",
                "sDesc":"Launches Battle Analyzer"
            }, {
                "strName":"Decline All Drops",
                "sDesc":"Declines all the drops on your screen. Be very cautious when binding this to a key"
            }, {
                "strName":"Stats Overview",
                "sDesc":"Toggle the Stats Panel/Overview!"
            }, {
                "strName":"Battle Analyzer Toggle",
                "sDesc":"Toggles the Start/Stop of Battle Analyzer"
            }, {
                "strName":"Custom Drops UI",
                "sDesc":"Toggles the visibility of Custom Drops UI"
            }, {
                "strName":"@ Debugger - Cell Menu",
                "sDesc":"Toggles the visibility of the Cell Menu"
            }, {
                "strName":"@ Debugger - Packet Logger",
                "sDesc":"Toggles the visibility of the Packet Logger"
            }, {
                "strName":"Dash",
                "sDesc":"After activating this keybind, your next movement click will be a dash."
            }, {
                "strName":"Move Up",
                "sDesc":"Walks your player up"
            }, {
                "strName":"Move Left",
                "sDesc":"Walks your player left"
            }, {
                "strName":"Move Down",
                "sDesc":"Walks your player down"
            }, {
                "strName":"Move Right",
                "sDesc":"Walks your player right"
            }, {
                "strName":"Outfits",
                "sDesc":"Opens the Outfits interface"
            }, {
                "strName":"Friendships UI",
                "sDesc":"Opens the Friendships UI interface"
            }];
        }

        public function onClose(_arg_1:MouseEvent):void
        {
            var _local_2:Stage = this.r.stage;
            this.cleanup();
            this.parent.removeChild(this);
            if (_local_2 != null)
            {
                _local_2.focus = null;
            };
        }

        public function onOver(e:MouseEvent):void
        {
            try
            {
                if (!e.target.parent.sDesc)
                {
                    return;
                };
                this.toolTip.openWith({"str":(e.target.parent.sDesc + "\nBackspace/Delete to unbind")});
            }
            catch(e:Error)
            {
                trace(("[UI] ERR keybinds.onOver: " + e.message));
            };
        }

        public function onOut(_arg_1:MouseEvent):*
        {
            this.toolTip.close();
        }

        public function orderName(_arg_1:*, _arg_2:*):int
        {
            var _local_3:* = _arg_1["strName"];
            var _local_4:* = _arg_2["strName"];
            if (_local_3 < _local_4)
            {
                return (-1);
            };
            if (_local_3 > _local_4)
            {
                return (1);
            };
            return (0);
        }

        public function redraw(_arg_1:Array):void
        {
            var _local_2:*;
            this.SBar.h.y = 0;
            if (this.optionList != null)
            {
                this.removeChild(this.optionList);
                this.optionList = null;
            };
            this.optionList = this.addChild(new MovieClip());
            this.Len = _arg_1.length;
            _arg_1.sort(this.orderName);
            this.i = 0;
            var _local_3:* = 0;
            while (this.i < this.Len)
            {
                this.optObj = _arg_1[this.i];
                if (this.optObj.strName.indexOf("@ Debugger") != -1)
                {
                    if (Game.objLogin.iAccess < 30)
                    {
                        this.i = (this.i + 1);
                        continue;
                    };
                };
                this.optItem = new listKeybind(this.r, this.r.litePreference.data.keys[this.optObj.strName], this.optObj.sDesc);
                this.optItem.txtName.text = this.optObj.strName;
                _local_2 = this.optionList.addChild(this.optItem);
                _local_2.x = this.cntMask.x;
                _local_2.y = (this.cntMask.y + (35 * _local_3));
                _local_2.addEventListener(MouseEvent.MOUSE_OVER, this.onOver, false, 0, true);
                _local_2.addEventListener(MouseEvent.MOUSE_OUT, this.onOut, false, 0, true);
                this.i++;
                _local_3++;
            };
            this.optionList.mask = this.cntMask;
            this.mDown = false;
            this.hRun = (this.SBar.b.height - this.SBar.h.height);
            this.dRun = ((this.optionList.height - this.cntMask.height) + 5);
            this.oy = this.optionList.y;
            this.optionList.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
        }

        public function onSearch(_arg_1:Event):void
        {
            this.initOptions();
            var _local_2:Number = 0;
            var _local_3:Array = [];
            var _local_4:int;
            while (_local_4 < this.optionGet.length)
            {
                if (this.optionGet[_local_4].strName.toLowerCase().indexOf(this.txtSearch.text.toLowerCase()) > -1)
                {
                    _local_3.push(this.optionGet[_local_4]);
                    _local_2 = (_local_2 + ((this.optionGet[_local_4].extra) ? (1 + this.optionGet[_local_4].extra.length) : 1));
                };
                _local_4++;
            };
            if (_local_2 <= 9)
            {
                this.SBar.h.removeEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown);
                this.removeEventListener(MouseEvent.MOUSE_UP, this.onScrUp);
                this.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel);
            }
            else
            {
                if (((_local_2 > 9) && (!(this.SBar.h.hasEventListener(MouseEvent.MOUSE_DOWN)))))
                {
                    this.SBar.h.addEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown, false, 0, true);
                    this.addEventListener(MouseEvent.MOUSE_UP, this.onScrUp, false, 0, true);
                    this.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
                };
            };
            this.redraw(((this.txtSearch.text) ? _local_3 : this.optionGet));
            _local_3 = null;
        }

        public function onWheel(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            _local_2 = this.SBar;
            _local_2.h.y = (int(this.SBar.h.y) + ((_arg_1.delta * 3) * -1));
            if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
            {
                _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
            };
            if (_local_2.h.y < 0)
            {
                _local_2.h.y = 0;
            };
        }

        public function onScrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(this.SBar.h.y);
            this.mDown = true;
        }

        public function onScrUp(_arg_1:MouseEvent):void
        {
            this.mDown = false;
        }

        private function touchMax():Number
        {
            if ((((!(this.SBar.h.hasEventListener(MouseEvent.MOUSE_DOWN))) || (this.hRun <= 0)) || (this.dRun <= 0)))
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
            return (((this.SBar.h.y - 1) / this.hRun) * this.dRun);
        }

        private function touchSet(_arg_1:Number):void
        {
            if ((((this.mDown) || (this.hRun <= 0)) || (this.dRun <= 0)))
            {
                return;
            };
            this.SBar.h.y = (1 + ((_arg_1 / this.dRun) * this.hRun));
        }

        public function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = this.SBar;
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if (((_local_2.h.y + 1) + _local_2.h.height) > (_local_2.b.height + 1))
                {
                    _local_2.h.y = int(((_local_2.b.height + 1) - _local_2.h.height));
                };
                if (_local_2.h.y < 1)
                {
                    _local_2.h.y = 1;
                };
            };
        }

        public function dEF(_arg_1:Event):*
        {
            var _local_2:* = this.SBar;
            var _local_3:* = this.optionList;
            var _local_4:* = (-(_local_2.h.y - 1) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + this.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }


    }
}//package liteAssets.draw

