// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.RedXCloseButtonCloseMenu_881

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.events.MouseEvent;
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

    public dynamic class RedXCloseButtonCloseMenu_881 extends MovieClip 
    {

        public var btnClose:SimpleButton;

        public function RedXCloseButtonCloseMenu_881()
        {
            addFrameScript(0, this.frame1);
        }

        public function onButtonPress(_arg_1:MouseEvent):void
        {
            MovieClip(parent).gotoAndPlay("Close");
        }

        internal function frame1():*
        {
            this.btnClose.addEventListener(MouseEvent.MOUSE_DOWN, this.onButtonPress, false, 0, true);
        }


    }
}//package spider_fla

