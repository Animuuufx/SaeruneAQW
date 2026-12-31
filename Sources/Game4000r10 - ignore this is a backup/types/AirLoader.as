// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.AirLoader

package types
{
    import flash.display.Loader;
    import flash.utils.Dictionary;
    import flash.net.URLLoader;
    import flash.system.LoaderContext;
    import flash.system.ApplicationDomain;
    import flash.net.URLRequest;
    import flash.events.Event;
    import flash.events.ProgressEvent;
    import flash.utils.ByteArray;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import flash.utils.*;

    public class AirLoader extends Loader 
    {

        public static const IMPORT:Boolean = (Security.sandboxType == "application");
        public static const trusted:Dictionary = new Dictionary(true);

        public var opened:Boolean = false;
        public var bytesFetched:Number = 0;
        private var fetch:URLLoader;
        private var fetchCtx:LoaderContext;
        private var fetchURL:String;


        public static function trust(_arg_1:ApplicationDomain):ApplicationDomain
        {
            if (_arg_1 != null)
            {
                trusted[_arg_1] = true;
            };
            return (_arg_1);
        }


        override public function load(_arg_1:URLRequest, _arg_2:LoaderContext=null):void
        {
            if (!IMPORT)
            {
                super.load(_arg_1, _arg_2);
                return;
            };
            this.cancelFetch();
            this.opened = false;
            this.bytesFetched = 0;
            this.fetchURL = _arg_1.url;
            this.fetchCtx = ((_arg_2 != null) ? _arg_2 : new LoaderContext());
            this.fetchCtx["allowCodeImport"] = true;
            this.fetch = new URLLoader();
            this.fetch.dataFormat = URLLoaderDataFormat.BINARY;
            this.fetch.addEventListener(Event.OPEN, this.onFetchOpen);
            this.fetch.addEventListener(ProgressEvent.PROGRESS, this.onFetchProgress);
            this.fetch.addEventListener(Event.COMPLETE, this.onFetched);
            this.fetch.addEventListener(IOErrorEvent.IO_ERROR, this.onFetchError);
            this.fetch.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onFetchError);
            this.fetch.load(_arg_1);
        }

        override public function close():void
        {
            var _local_1:* = (!(this.fetch == null));
            this.cancelFetch();
            if (!_local_1)
            {
                super.close();
            };
        }

        private function onFetchOpen(_arg_1:Event):void
        {
            this.opened = true;
        }

        private function onFetchProgress(_arg_1:ProgressEvent):void
        {
            this.opened = true;
            this.bytesFetched = _arg_1.bytesLoaded;
        }

        private function onFetched(_arg_1:Event):void
        {
            var _local_2:ByteArray = (this.fetch.data as ByteArray);
            var _local_3:LoaderContext = this.fetchCtx;
            this.cancelFetch();
            if (((_local_2 == null) || (_local_2.length == 0)))
            {
                this.failLoad(_local_3, "empty response");
                return;
            };
            this.bytesFetched = _local_2.length;
            loadBytes(SwfLoaderPatch.patch(_local_2, _local_3.applicationDomain, this.fetchURL), _local_3);
        }

        private function onFetchError(_arg_1:Event):void
        {
            var _local_2:LoaderContext = this.fetchCtx;
            this.cancelFetch();
            this.failLoad(_local_2, String(_arg_1));
        }

        private function failLoad(_arg_1:LoaderContext, _arg_2:String):void
        {
            trace(((("[Load] ERR AirLoader fetch failed: " + this.fetchURL) + " :: ") + _arg_2));
            var _local_3:ByteArray = new ByteArray();
            _local_3.writeUTFBytes("AIRLOADER-FETCH-FAILED");
            loadBytes(_local_3, _arg_1);
        }

        private function cancelFetch():void
        {
            var _local_1:URLLoader = this.fetch;
            this.fetch = null;
            this.fetchCtx = null;
            if (_local_1 == null)
            {
                return;
            };
            _local_1.removeEventListener(Event.OPEN, this.onFetchOpen);
            _local_1.removeEventListener(ProgressEvent.PROGRESS, this.onFetchProgress);
            _local_1.removeEventListener(Event.COMPLETE, this.onFetched);
            _local_1.removeEventListener(IOErrorEvent.IO_ERROR, this.onFetchError);
            _local_1.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onFetchError);
            try
            {
                _local_1.close();
            }
            catch(err:Error)
            {
            };
        }


    }
}//package types

