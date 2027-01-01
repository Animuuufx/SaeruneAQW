// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.SessionData

package types
{
    public dynamic class SessionData 
    {

        public var userId:int;
        public var token:String;
        public var timestamp:Number;
        public var serverHash:String;
        public var accessLevel:int;
        public var objFoundEggs:Object;

        public function SessionData()
        {
            this.userId = 0;
            this.token = "";
            this.timestamp = 0;
            this.serverHash = "";
            this.accessLevel = 0;
            this.objFoundEggs = {};
        }

        public static function fromObject(_arg_1:Object):SessionData
        {
            var _local_2:SessionData = new (SessionData)();
            if (_arg_1)
            {
                _local_2.userId = int(((_arg_1.userId) || (0)));
                _local_2.token = String(((_arg_1.token) || ("")));
                _local_2.timestamp = Number(((_arg_1.timestamp) || (0)));
                _local_2.serverHash = String(((_arg_1.serverHash) || ("")));
                _local_2.accessLevel = int(((_arg_1.accessLevel) || (0)));
            };
            return (_local_2);
        }


        public function toObject():Object
        {
            return ({
                "userId":this.userId,
                "token":this.token,
                "timestamp":this.timestamp,
                "serverHash":this.serverHash,
                "accessLevel":this.accessLevel
            });
        }


    }
}//package types

