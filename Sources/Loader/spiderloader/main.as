package spiderloader
{
   import flash.display.*;
   import flash.events.*;
   import flash.net.*;
   import flash.system.*;
   
   [SWF(width="960",height="550",backgroundColor="#000000",frameRate="24")]
   public class main extends MovieClip
   {
      
      public static var Game:Object;
      
      public static var _stage:*;
      
      internal var mode:String;
      
      internal var sURL:*;
      
      internal var gameFile:*;
      
      internal var versionAPI:* = "api/data/gameversion";
      
      internal var loaderVars:Object;
      
      internal var sVersion:String;
      
      internal var sTitle:String;
      
      internal var sBG:String = "";
      
      internal var isEU:Boolean = false;
      
      internal var versionLoader:URLLoader;
      
      internal var swfLoader:Loader;
      
      internal var swfRequest:URLRequest;
      
      internal var titleDomain:ApplicationDomain;
      
      internal var loginURL:String;
      
      public function main()
	  {
		 this.sURL = "https://saerune.test/";
		 this.loginURL = this.sURL + "api/login/now";
		 this.gameFile = "SaeruneClient.swf";
		 this.sVersion = "1.0.0";
		 this.sTitle = "Saerune";
		 this.loaderVars = {};
		 super();
	  }
      
      internal function GetVersion() : *
      {
         this.versionLoader = new URLLoader();
         this.versionLoader.addEventListener(Event.COMPLETE,this.onVersionComplete,false,0,true);
         this.versionLoader.addEventListener(IOErrorEvent.IO_ERROR,this.onVersionError,false,0,true);
         this.versionLoader.load(new URLRequest(this.sURL + this.versionAPI + "?ver=" + Math.random()));
      }
      
      internal function onVersionComplete(param1:Event) : *
      {
         var _loc2_:Object = JSON.parse(param1.target.data);
         this.loaderVars = _loc2_;
         this.gameFile = _loc2_.sFile;
         this.sVersion = _loc2_.sVersion;
         this.sTitle = _loc2_.sTitle;
         this.sBG = _loc2_.sBG;
         this.isEU = _loc2_.isEU == "true";
		 this.loginURL = _loc2_.sLoginURL != null && String(_loc2_.sLoginURL).length > 0
		 ? String(_loc2_.sLoginURL)
		 : this.sURL + "api/login/now";
		 if(this.gameFile == null || String(this.gameFile).length == 0)
		 {
			trace("Game version API did not return sFile.");
			return;
		 }
         this.versionLoader = null;
         this.LoadGame();
      }
      
      internal function onVersionError(param1:IOErrorEvent) : *
	  {
		 trace("gameversion API failed: " + param1.text);
		 this.versionLoader = null;

	  if(this.gameFile == null || String(this.gameFile).length == 0)
	  {
		 trace("No fallback game client is configured.");
		 return;
	  }

   this.LoadGame();
}
      
      internal function LoadGame() : *
      {
         var _loc1_:String = this.sVersion ? this.sVersion : String(Math.random());
         this.titleDomain = new ApplicationDomain();
         this.swfLoader = new Loader();
         this.swfRequest = new URLRequest(this.sURL + "gamefiles/" + this.gameFile + "?ver=" + _loc1_);
         this.swfLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onGameComplete,false,0,true);
         this.swfLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onGameError,false,0,true);
         this.swfLoader.load(this.swfRequest,new LoaderContext(false,ApplicationDomain.currentDomain));
      }
      
      internal function onGameComplete(param1:Event) : *
      {
         var _loc2_:* = undefined;
         stage.addChildAt(MovieClip(param1.currentTarget.content),0);
         param1.currentTarget.content.y = 0;
         param1.currentTarget.content.x = 0;
         Game = Object(param1.currentTarget.content).root;
         for(_loc2_ in root.loaderInfo.parameters)
         {
            trace(_loc2_ + ": " + root.loaderInfo.parameters[_loc2_]);
            Game.params[_loc2_] = root.loaderInfo.parameters[_loc2_];
         }
         Game.params.sURL = this.sURL;
         Game.params.sTitle = this.sTitle;
         Game.params.vars = this.loaderVars;
         Game.params.isWeb = false;
         Game.params.doSignup = false;
         Game.params.isEU = this.isEU;
         Game.params.test = false;
         Game.params.loginURL = this.loginURL;
         Game.params.sBG = this.sBG;
         Game.titleDomain = this.titleDomain;
      }
      
      internal function onGameError(param1:IOErrorEvent) : *
      {
         trace("game load failed: " + param1.text);
      }
   }
}

