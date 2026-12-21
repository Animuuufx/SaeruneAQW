// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//it.gotoandplay.smartfoxserver.http.LoaderFactory

package it.gotoandplay.smartfoxserver.http
{
    import flash.net.URLLoader;
    import flash.events.*;
    import flash.net.*;

    public class LoaderFactory 
    {

        private static const DEFAULT_POOL_SIZE:int = 8;

        private var loadersPool:Array;
        private var currentLoaderIndex:int;
        private var _responseHandler:Function;
        private var _errorHandler:Function;

        public function LoaderFactory(_arg_1:Function, _arg_2:Function, _arg_3:int=8)
        {
            var _local_5:URLLoader;
            super();
            this.loadersPool = [];
            this._responseHandler = _arg_1;
            this._errorHandler = _arg_2;
            var _local_4:int;
            while (_local_4 < _arg_3)
            {
                _local_5 = new URLLoader();
                _local_5.dataFormat = URLLoaderDataFormat.TEXT;
                _local_5.addEventListener(Event.COMPLETE, _arg_1);
                _local_5.addEventListener(IOErrorEvent.IO_ERROR, _arg_2);
                _local_5.addEventListener(IOErrorEvent.NETWORK_ERROR, _arg_2);
                this.loadersPool.push(_local_5);
                _local_4++;
            };
            this.currentLoaderIndex = 0;
        }

        public function getLoader():URLLoader
        {
            var _local_1:URLLoader = this.loadersPool[this.currentLoaderIndex];
            this.currentLoaderIndex++;
            if (this.currentLoaderIndex >= this.loadersPool.length)
            {
                this.currentLoaderIndex = 0;
            };
            return (_local_1);
        }

        public function dispose():void
        {
            var _local_2:URLLoader;
            var _local_1:int;
            while (_local_1 < this.loadersPool.length)
            {
                _local_2 = this.loadersPool[_local_1];
                _local_2.removeEventListener(Event.COMPLETE, this._responseHandler);
                _local_2.removeEventListener(IOErrorEvent.IO_ERROR, this._errorHandler);
                _local_2.removeEventListener(IOErrorEvent.NETWORK_ERROR, this._errorHandler);
                try
                {
                    _local_2.close();
                }
                catch(e:Error)
                {
                };
                _local_1++;
            };
            this.loadersPool = null;
            this._responseHandler = null;
            this._errorHandler = null;
        }


    }
}//package it.gotoandplay.smartfoxserver.http

