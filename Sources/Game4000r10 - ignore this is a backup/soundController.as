// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//soundController

package 
{
    import flash.display.MovieClip;
    import flash.media.SoundChannel;
    import flash.media.Sound;
    import flash.media.SoundTransform;
    import flash.media.SoundMixer;

    public class soundController 
    {

        private var rootClass:MovieClip;
        private var bSong:Boolean;
        private var songOn:Boolean;
        public var mChannel:SoundChannel;
        private var btnSong:MovieClip;
        private var songClass:Sound;

        public function soundController(_arg_1:Sound, _arg_2:MovieClip)
        {
            this.rootClass = _arg_2;
            this.mChannel = new SoundChannel();
            var _local_3:Object = _arg_2.litePreference.data.dOptions;
            this.mChannel.soundTransform = new SoundTransform((((_local_3["bMuteAll"] == true) || (_local_3["bMuteMusic"] == true)) ? 0 : ((_local_3["iSoundMusic"] != null) ? _local_3["iSoundMusic"] : 0.35)));
            this.bSong = false;
            this.songClass = _arg_1;
            this.songOn = true;
        }

        public function checkSound(_arg_1:MovieClip=null):void
        {
            if (this.rootClass.mixer.bSoundOn)
            {
                if (this.songOn)
                {
                    if (!this.bSong)
                    {
                        this.mChannel = this.songClass.play(0, 9999, this.mChannel.soundTransform);
                        this.bSong = true;
                        if (_arg_1 != null)
                        {
                            _arg_1.txtMusic.text = "Music On";
                        };
                    };
                }
                else
                {
                    if (_arg_1 != null)
                    {
                        _arg_1.txtMusic.text = "Music Off";
                    };
                };
            }
            else
            {
                if (_arg_1 != null)
                {
                    _arg_1.txtMusic.text = "Music Off";
                };
            };
        }

        public function stopMusic(_arg_1:MovieClip=null):void
        {
            SoundMixer.stopAll();
            this.songOn = false;
            if (_arg_1 != null)
            {
                _arg_1.txtMusic.text = "Music Off";
            };
        }

        public function buttonClick(_arg_1:MovieClip):void
        {
            if (this.bSong)
            {
                SoundMixer.stopAll();
                this.songOn = false;
                _arg_1.txtMusic.text = "Music Off";
            }
            else
            {
                if (this.rootClass.mixer.bSoundOn)
                {
                    this.mChannel = this.songClass.play(0, 9999, this.mChannel.soundTransform);
                    this.songOn = true;
                    _arg_1.txtMusic.text = "Music On";
                };
            };
            this.bSong = (!(this.bSong));
        }


    }
}//package 

