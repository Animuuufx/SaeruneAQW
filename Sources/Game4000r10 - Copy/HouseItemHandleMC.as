// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//HouseItemHandleMC

package 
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

    public dynamic class HouseItemHandleMC extends MovieClip 
    {

        public var bCancel:MovieClip;
        public var bDelete:MovieClip;
        public var bFlip:MovieClip;
        public var frame:MovieClip;
        public var mDown:Boolean;

        public function HouseItemHandleMC()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            this.mDown = false;
        }


    }
}//package 

