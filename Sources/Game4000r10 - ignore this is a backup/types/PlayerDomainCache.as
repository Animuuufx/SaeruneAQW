// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.PlayerDomainCache

package types
{
    import __AS3__.vec.Vector;
    import flash.system.ApplicationDomain;
    import flash.system.LoaderContext;
    import flash.system.*;
    import __AS3__.vec.*;

    public class PlayerDomainCache 
    {

        private var cache:Object = {};
        private var lruList:Vector.<String> = new Vector.<String>();
        private var maxSize:int = 20;

        public function PlayerDomainCache(_arg_1:int=20)
        {
            this.maxSize = _arg_1;
        }

        public function getContext(_arg_1:String):LoaderContext
        {
            if (_arg_1 == null)
            {
                return (null);
            };
            if (this.cache[_arg_1] != null)
            {
                this.updateLRU(_arg_1);
                return (this.cache[_arg_1].loaderC);
            };
            if (this.lruList.length >= this.maxSize)
            {
                this.evictLRU();
            };
            var _local_2:ApplicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
            var _local_3:LoaderContext = new LoaderContext(false, _local_2);
            this.cache[_arg_1] = {
                "loaderD":_local_2,
                "loaderC":_local_3,
                "lastUsed":new Date().time
            };
            this.lruList.push(_arg_1);
            return (_local_3);
        }

        public function remove(_arg_1:String):void
        {
            if (this.cache[_arg_1] == null)
            {
                return;
            };
            delete this.cache[_arg_1];
            var _local_2:int = this.lruList.indexOf(_arg_1);
            if (_local_2 >= 0)
            {
                this.lruList.splice(_local_2, 1);
            };
        }

        public function clear():void
        {
            this.cache = {};
            this.lruList = new Vector.<String>();
        }

        public function getStats():Object
        {
            return ({
                "size":this.lruList.length,
                "maxSize":this.maxSize,
                "entries":this.lruList.slice()
            });
        }

        private function updateLRU(_arg_1:String):void
        {
            if (this.cache[_arg_1] != null)
            {
                this.cache[_arg_1].lastUsed = new Date().time;
            };
        }

        private function evictLRU():void
        {
            var _local_4:String;
            if (this.lruList.length == 0)
            {
                return;
            };
            var _local_1:String = this.lruList[0];
            var _local_2:Number = this.cache[_local_1].lastUsed;
            var _local_3:int = 1;
            while (_local_3 < this.lruList.length)
            {
                _local_4 = this.lruList[_local_3];
                if (this.cache[_local_4].lastUsed < _local_2)
                {
                    _local_2 = this.cache[_local_4].lastUsed;
                    _local_1 = _local_4;
                };
                _local_3++;
            };
            this.remove(_local_1);
        }


    }
}//package types

