// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//uProto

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

    public dynamic class uProto extends MovieClip 
    {

        public var t1:MovieClip;

        public function uProto()
        {
            addFrameScript(0, this.frame1, 100, this.frame101);
        }

        internal function frame1():*
        {
            stop();
        }

        internal function frame101():*
        {
            try
            {
                if (parent != null)
                {
                    parent.removeChild(this);
                };
            }
            catch(e:Error)
            {
            };
            stop();
        }


    }
}//package 

