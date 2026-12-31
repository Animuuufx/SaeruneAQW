// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.chkBox_40

package spider_fla
{
    import flash.display.MovieClip;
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

    public dynamic class chkBox_40 extends MovieClip 
    {

        public var checkmark:MovieClip;
        public var bitChecked:Boolean;

        public function chkBox_40()
        {
            addFrameScript(0, this.frame1);
        }

        public function onClick(_arg_1:MouseEvent):*
        {
            this.bitChecked = (!(this.bitChecked));
            this.checkmark.visible = this.bitChecked;
        }

        internal function frame1():*
        {
            this.checkmark.mouseEnabled = false;
            this.checkmark.visible = this.bitChecked;
            this.addEventListener(MouseEvent.CLICK, this.onClick);
        }


    }
}//package spider_fla

