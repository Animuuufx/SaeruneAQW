// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.LoaderData

package types
{
    import __AS3__.vec.Vector;
    import __AS3__.vec.*;

    public class LoaderData implements IDisposable 
    {

        public var strFile:String;
        public var avt:*;
        public var sES:String;
        public var callBackA:Function;
        public var callBackB:Function;
        public var callBackProgress:Function;
        public var retries:int = 1;
        public var maxRetries:int = 1;
        public var timeout:int = 5000;
        public var priority:int = 0;
        public var loadType:String = "default";
        public var cancelled:Boolean = false;
        public var timestamp:Number;
        public var loaderId:String;
        public var waiters:Vector.<LoaderData>;
        private var _disposed:Boolean = false;

        public function LoaderData(_arg_1:String=null, _arg_2:*=null, _arg_3:String=null)
        {
            this.strFile = _arg_1;
            this.avt = _arg_2;
            this.sES = _arg_3;
            this.timestamp = new Date().time;
        }

        public static function fromObject(_arg_1:Object):LoaderData
        {
            var _local_3:String;
            if (!_arg_1)
            {
                return (null);
            };
            var _local_2:LoaderData = new (LoaderData)();
            for (_local_3 in _arg_1)
            {
                try
                {
                    _local_2[_local_3] = _arg_1[_local_3];
                }
                catch(e:Error)
                {
                };
            };
            if (_local_2.strFile == null)
            {
                _local_2.strFile = "";
            };
            if (_local_2.retries <= 0)
            {
                _local_2.retries = 1;
            };
            return (_local_2);
        }


        public function addWaiter(_arg_1:LoaderData):void
        {
            if (this.waiters == null)
            {
                this.waiters = new Vector.<LoaderData>();
            };
            this.waiters.push(_arg_1);
        }

        public function dispose():void
        {
            var _local_1:LoaderData;
            if (this._disposed)
            {
                return;
            };
            this.avt = null;
            this.callBackA = null;
            this.callBackB = null;
            this.callBackProgress = null;
            if (this.waiters != null)
            {
                for each (_local_1 in this.waiters)
                {
                    if (_local_1 != null)
                    {
                        _local_1.dispose();
                    };
                };
                this.waiters = null;
            };
            this._disposed = true;
        }

        public function get disposed():Boolean
        {
            return (this._disposed);
        }


    }
}//package types

