// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//FacebookWeb

package 
{
    import flash.display.MovieClip;

    public class FacebookWeb 
    {

        public var fb:FBListener;
        public var rootClass:MovieClip;
        public var extInterface:ExternalCalls;


        public function InitListener(_arg_1:MovieClip):*
        {
            this.rootClass = _arg_1;
            this.fb = new FBListener(_arg_1);
            this.extInterface = _arg_1.extCall;
        }

        public function FBMessage(_arg_1:*, _arg_2:*):*
        {
            trace(((("sendMessage: " + _arg_1) + " --- retVal: ") + _arg_2));
            this.fb.handleFBEvent(_arg_1, _arg_2);
        }

        public function Login():void
        {
            this.extInterface.fbLogin();
        }

        public function Logout():void
        {
            this.fb.fbLogout();
            this.fb.logoutFromFB();
        }


    }
}//package 

