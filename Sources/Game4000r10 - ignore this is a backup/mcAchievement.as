// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//mcAchievement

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

    public dynamic class mcAchievement extends MovieClip 
    {

        public var cnt:MovieClip;
        public var fx2:MovieClip;

        public function mcAchievement()
        {
            addFrameScript(122, this.frame123);
        }

        internal function frame123():*
        {
            MovieClip(parent).removeChild(this);
            stop();
        }


    }
}//package 

