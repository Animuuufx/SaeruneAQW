// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.ResponseData

package types
{
    public dynamic class ResponseData 
    {

        public var messageType:String;
        public var data:Object;
        public var error:String;
        public var success:Boolean;

        public function ResponseData()
        {
            this.messageType = "";
            this.data = {};
            this.error = "";
            this.success = false;
        }

        public static function fromObject(_arg_1:Object):ResponseData
        {
            var _local_2:ResponseData = new (ResponseData)();
            if (_arg_1)
            {
                _local_2.messageType = String(((_arg_1.messageType) || ("")));
                _local_2.data = ((_arg_1.data) || ({}));
                _local_2.error = String(((_arg_1.error) || ("")));
                _local_2.success = Boolean(((_arg_1.success) || (false)));
            };
            return (_local_2);
        }


        public function toObject():Object
        {
            return ({
                "messageType":this.messageType,
                "data":this.data,
                "error":this.error,
                "success":this.success
            });
        }


    }
}//package types

