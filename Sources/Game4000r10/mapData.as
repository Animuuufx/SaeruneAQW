// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//mapData

package 
{
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.events.TimerEvent;

    public class mapData 
    {

        private var rootClass:MovieClip;
        private var qID:int;
        private var qAccepted:Boolean;
        private var qTimer:Timer;

        public function mapData(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
        }

        public function initObjSess(_arg_1:Array, _arg_2:Array):void
        {
            var _local_3:uint;
            if (this.rootClass.world.objSession[this.rootClass.world.strMapName] == null)
            {
                this.rootClass.world.objSession[this.rootClass.world.strMapName] = new Object();
                _local_3 = 0;
                while (_local_3 < _arg_1.length)
                {
                    this.initClicky(_arg_2[_local_3], _arg_1[_local_3]);
                    _local_3++;
                };
            };
        }

        public function updateSessArray(_arg_1:String, _arg_2:int=0):void
        {
            var _local_3:Object = this.rootClass.world.objSession[this.rootClass.world.strMapName];
            if (_local_3 == null)
            {
                _local_3 = new Object();
                this.rootClass.world.objSession[this.rootClass.world.strMapName] = _local_3;
            };
            _local_3[(_arg_1 + _arg_2)] = true;
        }

        public function checkSess(_arg_1:String, _arg_2:int=0):Boolean
        {
            var _local_3:Object = this.rootClass.world.objSession[this.rootClass.world.strMapName];
            return ((!(_local_3 == null)) && (_local_3[(_arg_1 + _arg_2)]));
        }

        public function checkSessArr(_arg_1:String, _arg_2:Array):Boolean
        {
            var _local_3:* = this.checkSess(_arg_1, (_arg_2[0] - 1));
            var _local_4:uint = 1;
            while (_local_4 < _arg_2.length)
            {
                _local_3 = ((_local_3) && (this.checkSess(_arg_1, (_arg_2[_local_4] - 1))));
                _local_4++;
            };
            return (_local_3);
        }

        public function completeQuest(_arg_1:int, _arg_2:Boolean=false):void
        {
            var _local_3:*;
            if (_arg_2)
            {
                if (this.rootClass.world.isQuestInProgress(_arg_1))
                {
                    _local_3 = this.rootClass.world.questTree[_arg_1];
                    if (_local_3 != null)
                    {
                        if ((((!(this.isOneTimeQuestDone(_local_3))) && (!(_local_3.status == null))) && (_local_3.status == "c")))
                        {
                            this.rootClass.world.tryQuestComplete(_arg_1);
                        };
                    }
                    else
                    {
                        this.rootClass.world.tryQuestComplete(_arg_1);
                    };
                };
            }
            else
            {
                this.rootClass.world.tryQuestComplete(_arg_1);
            };
        }

        public function delayedTurnin(_arg_1:int, _arg_2:Boolean=false):void
        {
            this.qID = _arg_1;
            this.qAccepted = _arg_2;
            this.qTimer = new Timer(3000, 1);
            this.qTimer.addEventListener(TimerEvent.TIMER, this.onQuestTimer, false, 0, true);
            this.qTimer.start();
        }

        public function checkChaos():Boolean
        {
            var _local_1:Boolean = this.rootClass.world.getAchievement("ia1", 20);
            _local_1 = ((_local_1) || (this.rootClass.world.getAchievement("ia1", 21)));
            _local_1 = ((_local_1) || (this.rootClass.world.getAchievement("ia1", 22)));
            return ((_local_1) || (this.rootClass.world.getAchievement("ia1", 23)));
        }

        public function checkUpholder():Boolean
        {
            var _local_1:Boolean = ((this.rootClass.world.getAchievement("ip0", 3)) || (this.rootClass.world.getAchievement("ip0", 4)));
            _local_1 = (((_local_1) || (this.rootClass.world.getAchievement("ip0", 10))) || (this.rootClass.world.getAchievement("ip0", 24)));
            _local_1 = (((_local_1) || (this.rootClass.world.getAchievement("ip1", 16))) || (this.rootClass.world.getAchievement("ip2", 27)));
            return (((_local_1) || (this.rootClass.world.getAchievement("ip4", 22))) || (this.rootClass.world.getAchievement("ip8", 11)));
        }

        private function onQuestTimer(_arg_1:TimerEvent):void
        {
            this.qTimer.stop();
            this.qTimer.removeEventListener(TimerEvent.TIMER, this.onQuestTimer);
            this.qTimer = null;
            this.completeQuest(this.qID, this.qAccepted);
        }

        private function initClicky(_arg_1:int, _arg_2:String):void
        {
            var _local_3:uint;
            while (_local_3 < _arg_1)
            {
                this.rootClass.world.objSession[this.rootClass.world.strMapName][(_arg_2 + _local_3)] = false;
                _local_3++;
            };
        }

        private function isOneTimeQuestDone(_arg_1:*):Boolean
        {
            return ((_arg_1.bOnce == 1) && ((_arg_1.iSlot < 0) || (this.rootClass.world.getQuestValue(_arg_1.iSlot) >= _arg_1.iValue)));
        }


    }
}//package 

