// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.game_1_mcNotificationWrapper_2

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;
    import flash.external.*;
    import flash.accessibility.*;
    import flash.errors.*;
    import flash.net.drm.*;
    import flash.text.ime.*;

    public dynamic class game_1_mcNotificationWrapper_2 extends MovieClip 
    {

        public var mcNoticeBubble:MovieClip;

        public function game_1_mcNotificationWrapper_2()
        {
            addFrameScript(0, this.frame1, 59, this.frame60);
        }

        public function notify(_arg_1:String):void
        {
            this.mcNoticeBubble.strNotice.text = _arg_1;
            gotoAndPlay(3);
            visible = true;
        }

        internal function frame1():*
        {
            visible = false;
            stop();
        }

        internal function frame60():*
        {
            visible = false;
            stop();
        }


    }
}//package spider_fla

