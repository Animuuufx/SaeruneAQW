// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//mcQuestpopup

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

    public dynamic class mcQuestpopup extends MovieClip 
    {

        public var cnt:MovieClip;
        public var fx2:MovieClip;

        public function mcQuestpopup()
        {
            addFrameScript(124, this.frame125);
        }

        internal function frame125():*
        {
            MovieClip(parent).removeChild(this);
            stop();
        }


    }
}//package 

