// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//SoundFX

package 
{
    import flash.events.EventDispatcher;
    import flash.system.ApplicationDomain;
    import __AS3__.vec.Vector;
    import flash.media.SoundChannel;
    import flash.media.SoundTransform;
    import flash.events.Event;
    import flash.events.*;
    import __AS3__.vec.*;
    import flash.media.*;

    public class SoundFX extends EventDispatcher 
    {

        private var sfx:Object = {};
        private var assetsDomain:ApplicationDomain;
        private var activeChannels:Vector.<SoundChannel> = new Vector.<SoundChannel>();
        public var stf:SoundTransform = new SoundTransform(0.7, 0);
        public var bSoundOn:Boolean = true;

        public function SoundFX(_arg_1:ApplicationDomain)
        {
            this.assetsDomain = _arg_1;
            var _local_2:Array = ["Achievement", "Bad", "Click", "ClickBig", "ClickMagic", "Coins", "Energy", "Evil", "Fire", "Good", "Heal", "Hit1", "Hit2", "Hit3", "Miss", "VeryGood", "Water", "Wind"];
        }

        public function playSound(strSound:String):void
        {
            var channel:SoundChannel;
            var AssetClass:Class;
            if (this.bSoundOn)
            {
                if (this.sfx[strSound] != null)
                {
                    channel = this.sfx[strSound].play(0, 0, this.stf);
                }
                else
                {
                    try
                    {
                        if (this.assetsDomain.hasDefinition(strSound))
                        {
                            AssetClass = (this.assetsDomain.getDefinition(strSound) as Class);
                            this.sfx[strSound] = new (AssetClass)();
                            channel = this.sfx[strSound].play(0, 0, this.stf);
                        }
                        else
                        {
                            trace((("[Load] ERR SoundFX: definition '" + strSound) + "' not found in assetsDomain"));
                        };
                    }
                    catch(e:Error)
                    {
                        trace(("[Load] ERR SoundFX: " + e.message));
                    };
                };
                if (channel != null)
                {
                    this.activeChannels.push(channel);
                    channel.addEventListener(Event.SOUND_COMPLETE, this.onSoundComplete, false, 0, true);
                };
            };
        }

        private function onSoundComplete(_arg_1:Event):void
        {
            var _local_2:SoundChannel = (_arg_1.target as SoundChannel);
            _local_2.removeEventListener(Event.SOUND_COMPLETE, this.onSoundComplete);
            var _local_3:int = this.activeChannels.indexOf(_local_2);
            if (_local_3 >= 0)
            {
                this.activeChannels.splice(_local_3, 1);
            };
        }

        public function stopAll():void
        {
            var _local_1:SoundChannel;
            for each (_local_1 in this.activeChannels)
            {
                _local_1.removeEventListener(Event.SOUND_COMPLETE, this.onSoundComplete);
                _local_1.stop();
            };
            this.activeChannels.length = 0;
        }

        public function soundOn():void
        {
            this.bSoundOn = true;
        }

        public function soundOff():void
        {
            this.bSoundOn = false;
        }


    }
}//package 

