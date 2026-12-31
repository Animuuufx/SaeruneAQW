// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QuickActionsPanel

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.display.DisplayObject;
    import flash.display.*;
    import flash.events.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class QuickActionsPanel extends KeybindsPanel 
    {

        private static const DIR_ROW:String = "Tray opens toward";
        private static const MODES:Array = ["Off", "Tray", "Button"];
        private static const SIDES:Array = ["Left", "Right"];
        private static const SEG_W:int = 76;
        private static const SEG_GAP:int = 4;
        private static var inst:QuickActionsPanel;

        private var segs:Object = {};
        private var segW:int = 76;

        public function QuickActionsPanel(_arg_1:MovieClip)
        {
            super(_arg_1);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onGone, false, 0, true);
            if (m)
            {
                this.segW = Math.max(SEG_W, Math.round((pillH * 1.5)));
            };
        }

        public static function open(_arg_1:MovieClip):void
        {
            if (((_arg_1 == null) || (_arg_1.stage == null)))
            {
                return;
            };
            if (((!(inst == null)) && (!(inst.stage == null))))
            {
                inst.parent.setChildIndex(inst, (inst.parent.numChildren - 1));
                return;
            };
            inst = new QuickActionsPanel(_arg_1);
            _arg_1.stage.addChild(inst);
            inst.layout();
        }


        private function onGone(_arg_1:Event):void
        {
            removeEventListener(Event.REMOVED_FROM_STAGE, this.onGone);
            if (inst == this)
            {
                inst = null;
            };
        }

        override protected function titleText():String
        {
            return ("Quick Actions");
        }

        override protected function searchHint():String
        {
            return ("Search actions");
        }

        override protected function idleNote():String
        {
            return ("Pick Tray or Button, then press Move.");
        }

        override protected function noteW():int
        {
            return (((W - (OUT * 2)) - (BTN_W * 3)) - 42);
        }

        override protected function layout():void
        {
            var _local_1:VolumeButton;
            super.layout();
            _local_1 = new VolumeButton(BTN_W, btnH, "Move");
            _local_1.x = ((resetBtn.x - BTN_W) - 12);
            _local_1.y = resetBtn.y;
            _local_1.addEventListener(MouseEvent.CLICK, this.onMoveClick, false, 0, true);
            if (m)
            {
                TouchTargets.pad(_local_1);
            };
            win.addChild(_local_1);
        }

        private function onMoveClick(_arg_1:MouseEvent):void
        {
            if (!ActionPad.beginMove())
            {
                setNote("Set an action to Tray or Button first.", 16751226);
                return;
            };
            try
            {
                if (game.ui.mcPopup.currentLabel == "Option")
                {
                    game.ui.mcPopup.onClose();
                };
            }
            catch(err:Error)
            {
            };
            close();
        }

        override protected function resetLabel():String
        {
            return ("Clear All");
        }

        override protected function columns():int
        {
            return (1);
        }

        override protected function sections():Array
        {
            return ([["Tray", [DIR_ROW]]].concat(KeybindsPanel.SECTIONS));
        }

        override protected function listed(_arg_1:String):Boolean
        {
            return ((QuickActions.eligible(_arg_1)) || (!(QuickActions.modeOf(_arg_1) == QuickActions.OFF)));
        }

        override protected function build():void
        {
            this.segs = {};
            super.build();
        }

        override protected function buildRow(_arg_1:String, _arg_2:int, _arg_3:int, _arg_4:int):void
        {
            var _local_5:Sprite;
            var _local_8:TextField;
            var _local_9:Array;
            var _local_11:VolumeButton;
            _local_5 = new Sprite();
            _local_5.name = _arg_1;
            _local_5.x = _arg_2;
            _local_5.y = _arg_3;
            _local_5.graphics.beginFill(0, 0);
            _local_5.graphics.drawRect(0, 0, _arg_4, rowH);
            _local_5.graphics.endFill();
            _local_5.addEventListener(MouseEvent.ROLL_OVER, onRowOver, false, 0, true);
            _local_5.addEventListener(MouseEvent.ROLL_OUT, onRowOut, false, 0, true);
            content.addChild(_local_5);
            var _local_6:Array = ((_arg_1 == DIR_ROW) ? SIDES : MODES);
            var _local_7:int = ((_local_6.length * this.segW) + ((_local_6.length - 1) * SEG_GAP));
            _local_8 = MailArt.tf(13, 15919317, true);
            _local_8.filters = [textShadow()];
            _local_8.text = _arg_1;
            MailArt.fit(_local_8, ((_arg_4 - _local_7) - 12));
            _local_8.x = 4;
            _local_8.y = Math.round(((rowH - _local_8.height) / 2));
            _local_5.addChild(_local_8);
            _local_9 = [];
            var _local_10:int;
            while (_local_10 < _local_6.length)
            {
                _local_11 = new VolumeButton(this.segW, pillH, _local_6[_local_10], 12);
                _local_11.name = String(_local_10);
                _local_11.x = ((_arg_4 - _local_7) + (_local_10 * (this.segW + SEG_GAP)));
                _local_11.y = Math.round(((rowH - pillH) / 2));
                _local_11.addEventListener(MouseEvent.CLICK, this.onSeg, false, 0, true);
                _local_5.addChild(_local_11);
                _local_9.push(_local_11);
                _local_10++;
            };
            this.segs[_arg_1] = _local_9;
            this.showSeg(_arg_1);
        }

        private function chosen(_arg_1:String):int
        {
            if (_arg_1 == DIR_ROW)
            {
                return ((QuickActions.left) ? 0 : 1);
            };
            return (QuickActions.modeOf(_arg_1));
        }

        private function showSeg(_arg_1:String):void
        {
            var _local_5:VolumeButton;
            var _local_2:Array = this.segs[_arg_1];
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:int = this.chosen(_arg_1);
            var _local_4:int;
            while (_local_4 < _local_2.length)
            {
                _local_5 = _local_2[_local_4];
                _local_5.selected = (_local_4 == _local_3);
                _local_5.dim = (!(_local_4 == _local_3));
                _local_4++;
            };
        }

        private function onSeg(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject = DisplayObject(_arg_1.currentTarget);
            var _local_3:String = _local_2.parent.name;
            var _local_4:int = int(_local_2.name);
            if (_local_3 == DIR_ROW)
            {
                QuickActions.left = (_local_4 == 0);
                setNote((("The tray opens to the " + SIDES[_local_4].toLowerCase()) + "."), 10477690);
            }
            else
            {
                QuickActions.setMode(_local_3, _local_4);
                if (_local_4 == QuickActions.OFF)
                {
                    setNote((_local_3 + " removed."), 0x8A8A8A);
                }
                else
                {
                    setNote((((_local_3 + " added as a ") + ((_local_4 == QuickActions.TRAY) ? "tray action" : "button")) + "."), 10477690);
                };
            };
            this.showSeg(_local_3);
        }

        override protected function onReset(e:MouseEvent):void
        {
            var cls:Class;
            try
            {
                cls = (getDefinitionByName("ModalMC") as Class);
            }
            catch(err:Error)
            {
                cls = null;
            };
            if (cls == null)
            {
                this.doClear({"accept":true});
                return;
            };
            var modal:* = new (cls)();
            game.stage.addChild(modal);
            modal.init({
                "strBody":"Remove every quick action?",
                "params":{},
                "callback":this.doClear,
                "glow":"red,medium",
                "greedy":true
            });
        }

        private function doClear(_arg_1:Object):void
        {
            if (((_arg_1 == null) || (!(_arg_1.accept))))
            {
                return;
            };
            QuickActions.clear();
            setNote("All quick actions removed.", 10477690);
            this.build();
        }


    }
}//package liteAssets.mobile

