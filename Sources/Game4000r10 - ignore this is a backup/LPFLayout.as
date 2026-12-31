// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFLayout

package 
{
    import flash.display.MovieClip;
    import flash.display.*;
    import flash.text.*;

    public class LPFLayout extends MovieClip 
    {

        public var panels:Array;
        public var fData:Object;
        public var w:int;
        public var h:int;
        public var panelID:int = 0;
        public var events:Object = {};
        public var sMode:String;

        public function LPFLayout():void
        {
        }

        public function update(_arg_1:Object):*
        {
            _arg_1 = this.handleUpdate(_arg_1);
            this.notifyByEventType(_arg_1);
        }

        protected function handleUpdate(_arg_1:Object):Object
        {
            return (_arg_1);
        }

        public function notifyByEventType(_arg_1:Object):void
        {
            var _local_2:Array;
            var _local_3:int;
            if (_arg_1 != null)
            {
                if (this.events[_arg_1.eventType] != null)
                {
                    _local_2 = this.events[_arg_1.eventType];
                    _local_3 = 0;
                    while (_local_3 < _local_2.length)
                    {
                        _local_2[_local_3].notify(_arg_1);
                        _local_3++;
                    };
                };
            };
        }

        public function registerForEvents(_arg_1:LPFFrame, _arg_2:Array):void
        {
            var _local_3:String;
            var _local_4:int;
            while (_local_4 < _arg_2.length)
            {
                _local_3 = _arg_2[_local_4];
                if (this.events[_local_3] == null)
                {
                    this.events[_local_3] = [];
                };
                if (this.events[_local_3].indexOf(_arg_1) == -1)
                {
                    this.events[_local_3].push(_arg_1);
                };
                _local_4++;
            };
        }

        public function unregisterFrame(_arg_1:*):void
        {
            var _local_2:String;
            var _local_4:int;
            var _local_3:int;
            while (_local_3 < _arg_1.eventTypes.length)
            {
                _local_2 = _arg_1.eventTypes[_local_3];
                if (this.events[_local_2] == null)
                {
                    return;
                };
                _local_4 = this.events[_local_2].indexOf(_arg_1);
                while (_local_4 > -1)
                {
                    this.events[_local_2].splice(_local_4, 1);
                    _local_4 = this.events[_local_2].indexOf(_arg_1);
                };
                _local_3++;
            };
        }

        public function addPanel(_arg_1:Object):MovieClip
        {
            var _local_2:LPFPanel = (addChild(_arg_1.panel) as LPFPanel);
            _local_2.subscribeTo(this);
            this.panels.push({
                "mc":_local_2,
                "id":this.panelID++
            });
            _local_2.fOpen(_arg_1);
            return (_local_2);
        }

        public function delPanel(_arg_1:*):void
        {
            var _local_2:int;
            while (_local_2 < this.panels.length)
            {
                if (this.panels[_local_2].mc == _arg_1)
                {
                    this.panels.splice(_local_2, 1);
                };
                _local_2++;
            };
            removeChild(_arg_1);
        }

        public function fOpen(_arg_1:Object):void
        {
            var _local_2:Object;
            this.fData = _arg_1.fData;
            _local_2 = _arg_1.r;
            x = _local_2.x;
            y = _local_2.y;
            this.w = _local_2.w;
            this.h = _local_2.h;
        }

        public function fClose():void
        {
            var _local_2:Object;
            var _local_3:MovieClip;
            var _local_1:Array = this.panels.concat();
            this.panels.length = 0;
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

        protected function tempFill():void
        {
        }


    }
}//package 

