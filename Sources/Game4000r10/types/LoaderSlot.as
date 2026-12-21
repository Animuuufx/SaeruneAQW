// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.LoaderSlot

package types
{
    import flash.display.Loader;
    import flash.utils.Timer;
    import flash.utils.*;

    public class LoaderSlot implements IDisposable 
    {

        public var id:String;
        public var n:String;
        public var ldr:Loader;
        public var timer:Timer;
        public var loaderData:LoaderData;
        public var free:Boolean = true;
        public var isOpen:Boolean = false;
        public var lastBytes:Number = -1;
        public var url:String = "";
        public var callBackA:Function;
        public var callBackB:Function;
        public var loadCount:int = 0;
        public var errorCount:int = 0;
        public var lastUsed:Number = 0;
        private var _disposed:Boolean = false;

        public function LoaderSlot(_arg_1:String, _arg_2:int=5000)
        {
            this.id = _arg_1;
            this.n = _arg_1;
            this.ldr = new AirLoader();
            this.timer = new Timer(_arg_2, 1);
        }

        public function assign(_arg_1:LoaderData):void
        {
            this.loaderData = _arg_1;
            this.callBackA = ((_arg_1 != null) ? _arg_1.callBackA : null);
            this.callBackB = ((_arg_1 != null) ? _arg_1.callBackB : null);
            this.free = false;
            this.isOpen = false;
            this.lastBytes = -1;
            this.lastUsed = new Date().time;
            if (_arg_1 != null)
            {
                this.loadCount++;
            };
        }

        public function reset():void
        {
            this.loaderData = null;
            this.callBackA = null;
            this.callBackB = null;
            this.free = true;
            this.isOpen = false;
            this.lastBytes = -1;
            this.url = "";
            this.timer.stop();
            this.timer.reset();
        }

        public function dispose():void
        {
            if (this._disposed)
            {
                return;
            };
            this.reset();
            try
            {
                if (this.ldr)
                {
                    this.ldr.close();
                };
            }
            catch(e:Error)
            {
            };
            try
            {
                if (this.ldr)
                {
                    this.ldr.unloadAndStop(true);
                };
            }
            catch(e:Error)
            {
            };
            this.ldr = null;
            this.timer = null;
            this._disposed = true;
        }

        public function get disposed():Boolean
        {
            return (this._disposed);
        }


    }
}//package types

