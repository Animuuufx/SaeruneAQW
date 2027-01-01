// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.LoaderError

package types
{
    import flash.events.Event;
    import flash.events.IOErrorEvent;

    public class LoaderError 
    {

        public static const CATEGORY_NETWORK:String = "network";
        public static const CATEGORY_TIMEOUT:String = "timeout";
        public static const CATEGORY_SECURITY:String = "security";
        public static const CATEGORY_NOTFOUND:String = "notfound";
        public static const CATEGORY_CANCELLED:String = "cancelled";

        public var category:String;
        public var message:String;
        public var url:String;
        public var loaderData:LoaderData;
        public var originalEvent:Event;

        public function LoaderError(_arg_1:String, _arg_2:String, _arg_3:String=null, _arg_4:LoaderData=null)
        {
            this.category = _arg_1;
            this.message = _arg_2;
            this.url = _arg_3;
            this.loaderData = _arg_4;
        }

        public static function fromIOError(_arg_1:IOErrorEvent, _arg_2:String, _arg_3:LoaderData):LoaderError
        {
            var _local_4:String = ((_arg_1.text) || (_arg_1.toString()));
            var _local_5:String = CATEGORY_NETWORK;
            var _local_6:String = _local_4.toLowerCase();
            if ((((_local_6.indexOf("404") >= 0) || (_local_6.indexOf("not found") >= 0)) || (_local_6.indexOf("#2035") >= 0)))
            {
                _local_5 = CATEGORY_NOTFOUND;
            }
            else
            {
                if (_local_6.indexOf("timeout") >= 0)
                {
                    _local_5 = CATEGORY_TIMEOUT;
                };
            };
            var _local_7:LoaderError = new LoaderError(_local_5, _local_4, _arg_2, _arg_3);
            _local_7.originalEvent = _arg_1;
            return (_local_7);
        }

        public static function fromTimeout(_arg_1:String, _arg_2:LoaderData):LoaderError
        {
            return (new LoaderError(CATEGORY_TIMEOUT, "Load timeout", _arg_1, _arg_2));
        }

        public static function fromSecurityError(_arg_1:String, _arg_2:LoaderData):LoaderError
        {
            return (new LoaderError(CATEGORY_SECURITY, "Security error", _arg_1, _arg_2));
        }

        public static function fromCancellation(_arg_1:String, _arg_2:LoaderData):LoaderError
        {
            return (new LoaderError(CATEGORY_CANCELLED, "Load cancelled", _arg_1, _arg_2));
        }


        public function shouldRetry():Boolean
        {
            switch (this.category)
            {
                case CATEGORY_SECURITY:
                case CATEGORY_NOTFOUND:
                case CATEGORY_CANCELLED:
                    return (false);
                case CATEGORY_NETWORK:
                case CATEGORY_TIMEOUT:
                default:
                    return (true);
            };
        }

        public function toString():String
        {
            return (((((("[LoaderError category=" + this.category) + " message=") + this.message) + " url=") + this.url) + "]");
        }


    }
}//package types

