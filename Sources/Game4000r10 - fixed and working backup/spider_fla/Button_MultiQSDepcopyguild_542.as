// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.Button_MultiQSDepcopyguild_542

package spider_fla
{
    import flash.display.MovieClip;
    import flash.text.TextField;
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

    public dynamic class Button_MultiQSDepcopyguild_542 extends MovieClip 
    {

        public var btnButton:MovieClip;
        public var txtLabel:TextField;
        public var rootClass:*;
        public var world:*;

        public function Button_MultiQSDepcopyguild_542()
        {
            addFrameScript(1, this.frame2);
        }

        public function onButtonPress(_arg_1:MouseEvent):void
        {
            if (this.bitMemberOnly)
            {
                this.rootClass.showUpgradeWindow();
            }
            else
            {
                navigateToURL(new URLRequest("https://www.aq.com/order-now/direct/"), "_blank");
            };
        }

        internal function frame2():*
        {
            this.rootClass = MovieClip(this.stage.getChildAt(0));
            this.world = this.rootClass.world;
            this.btnButton.addEventListener(MouseEvent.MOUSE_DOWN, this.onButtonPress, false, 0, true);
            stop();
        }


    }
}//package spider_fla

