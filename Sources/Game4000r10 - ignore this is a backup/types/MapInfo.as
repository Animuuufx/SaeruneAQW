// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.MapInfo

package types
{
    public dynamic class MapInfo 
    {

        public var mapID:int;
        public var mapName:String;
        public var mapFile:String;
        public var areaName:String;
        public var type:int;
        public var killCount:int;
        public var difficulty:String;

        public function MapInfo()
        {
            this.mapID = 0;
            this.mapName = "";
            this.mapFile = "";
            this.areaName = "";
            this.type = 0;
            this.killCount = 0;
            this.difficulty = "normal";
        }

        public static function fromObject(_arg_1:Object):MapInfo
        {
            var _local_2:MapInfo = new (MapInfo)();
            if (_arg_1)
            {
                _local_2.mapID = int((((_arg_1.mapID) || (_arg_1.iMapID)) || (0)));
                _local_2.mapName = String((((_arg_1.mapName) || (_arg_1.sName)) || ("")));
                _local_2.mapFile = String((((_arg_1.mapFile) || (_arg_1.sFile)) || ("")));
                _local_2.areaName = String((((_arg_1.areaName) || (_arg_1.sArea)) || ("")));
                _local_2.type = int((((_arg_1.type) || (_arg_1.iType)) || (0)));
                _local_2.killCount = int((((_arg_1.killCount) || (_arg_1.iKillCount)) || (0)));
                _local_2.difficulty = String((((_arg_1.difficulty) || (_arg_1.sDifficulty)) || ("normal")));
            };
            return (_local_2);
        }


        public function toObject():Object
        {
            return ({
                "mapID":this.mapID,
                "mapName":this.mapName,
                "mapFile":this.mapFile,
                "areaName":this.areaName,
                "type":this.type,
                "killCount":this.killCount,
                "difficulty":this.difficulty
            });
        }


    }
}//package types

