// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Chat2

package 
{
    import flash.filters.DropShadowFilter;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import liteAssets.mobile.TouchScroll;
    import flash.utils.Timer;
    import __AS3__.vec.Vector;
    import flash.events.MouseEvent;
    import flash.filters.BevelFilter;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.events.TimerEvent;
    import flash.geom.Point;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import flash.filters.*;
    import liteAssets.handlers.*;

    public class Chat2 extends ChatBase 
    {

        private static const CHAT_SHADOW:DropShadowFilter = new DropShadowFilter(0, 45, 0, 1, 3, 3, 5, 1, false, false, false);

        private var _regexCache:Object = {};
        public var r:MovieClip;
        private var mci:MovieClip;
        private var messages:Array;
        internal var mask:Shape;
        internal var mcInvis:MovieClip;
        public var bHovering:Boolean;
        public var bMinimal:Boolean;
        internal var mcCannedChat:MovieClip;
        internal var mcHistory:MovieClip;
        internal var cmdHistory:Array = [];
        private var iChatMode:int = 0;
        public var bTall:Boolean;
        internal var upConst:Number = 51;
        internal var heightConst:Number = 83.45;
        private var touch:TouchScroll;
        public var regExpMultiG:RegExp = /(gg{2,})/gi;
        internal var regexEscapes:String = "[]{}()*+?|^$.\\";
        internal var lineLimit:Number = 100;
        internal var wasBottom:Boolean = false;
        public var fadeTimer:Timer;
        public var fadeQueue:Array;
        private var filterCode:int = 0;
        internal var xmlCannedOptions:XML = <CannedChat>
	<l1 display="Emotes">
		<l2 id="emote" display="Dance" text="dance"/>
		<l2 id="emote" display="Dance2" text="dance2"/>
		<l2 id="emote" display="Laugh" text="laugh"/>
		<l2 id="emote" display="Cry" text="cry"/>
		<l2 id="emote" display="Cheer" text="cheer"/>
		<l2 id="emote" display="Point" text="point"/>
		<l2 id="emote" display="Use" text="use"/>
		<l2 id="emote" display="Feign" text="feign"/>
		<l2 id="emote" display="Sleep" text="sleep"/>
		<l2 id="emote" display="Jump" text="jump"/>
		<l2 id="emote" display="Punt" text="punt"/>
		<l2 id="emote" display="Wave" text="wave"/>
		<l2 id="emote" display="Bow" text="bow"/>
		<l2 id="emote" display="Salute" text="Salute"/>
		<l2 id="emote" display="Backflip" text="backflip"/>
		<l2 id="emote" display="Swordplay" text="swordplay"/>
		<l2 id="emote" display="Unsheath" text="unsheath"/>
		<l2 id="emote" display="Facepalm" text="facepalm"/>
		<l2 id="emote" display="Air Guitar" text="airguitar"/>
		<l2 id="emote" display="Stern" text="stern"/>
	</l1>
	<l1 display="Member Emotes">
		<l2 id="emote" display="Powerup" text="powerup"/>
		<l2 id="emote" display="Kneel" text="kneel"/>
		<l2 id="emote" display="Jumpcheer" text="jumpcheer"/>
		<l2 id="emote" display="Salute2" text="salute2"/>
		<l2 id="emote" display="Cry2" text="cry2"/>
		<l2 id="emote" display="Spar" text="spar"/>
		<l2 id="emote" display="Stepdance" text="stepdance"/>
		<l2 id="emote" display="Headbang" text="headbang"/>
		<l2 id="emote" display="Dazed" text="dazed"/>
		<l2 id="emote" display="DanceWeapon" text="danceweapon"/>
	</l1>
	<l1 display="Greetings">
		<l2 id="ba" display="Hello!" text="Hello!"/>
		<l2 id="bb" display="Hi!" text="Hi!"/>
		<l2 id="bc" display="Well met!" text="Well met!"/>
		<l2 id="bd" display="Welcome!" text="Welcome!"/>
		<l2 id="be" display="Welcome back!" text="Welcome back!"/>
		<l2 id="bf" display="How are you today?" text="How are you today?"/>
	</l1>
	<l1 display="Farewells">
		<l2 id="ca" display="Bye!" text="Bye!"/>
		<l2 id="cb" display="See you later." text="See you later."/>
		<l2 id="cc" display="AFK" text="I'm going AFK"/>
		<l2 id="cd" display="I have to go now." text="I have to go now."/>
		<l2 id="ce" display="Logging out now" text="Logging out now."/>
		<l2 id="cf" display="brb" text="brb"/>
		<l2 id="cg" display="Farewell" text="Farewell"/>
	</l1>
	<l1 display="Questions">
		<l2 id="da" display="Can I add you">
			<l3 id="ea" display="to my Friends list" text="Can I add you to my Friends list?"/>
			<l3 id="eb" display="to my Party" text="Can I add you to my Party?"/>
		</l2>
		<l2 id="db" display="Do you want to battle together?" text="Do you want to battle together?"/>
	    <l2 id="dc" display="Is that a Member only...">
			<l3 id="fa" display="Helm" text=" Is that a Member only helm?"/>
			<l3 id="fb" display="Cape" text=" Is that a Member only cape?"/>
			<l3 id="fc" display="Armor" text=" Is that a Member only armor?"/>
			<l3 id="fd" display="Weapon" text=" Is that a Member only weapon?"/>
		</l2>
		<l2 id="dd" display="Where are you?" text="Where are you?"/>
		<l2 id="de" display="Are you sure?" text="Are you sure?"/>
		<l2 id="df" display="Can I help you?" text="Can I help you?"/>
		<l2 id="dg" display="What is your alignment?" text="What is your alignment?"/>
		<l2 id="dh" display="Where did you get that ...">
			<l3 id="ga" display="Helm" text="Where did you get that helm?"/>
			<l3 id="gb" display="Cape" text="Where did you get that cape?"/>
			<l3 id="gc" display="Armor" text="Where did you get that armor?"/>
			<l3 id="gd" display="Weapon" text="Where did you get that weapon?"/>
			<l3 id="ge" display="Pet" text="Where did you get that pet?"/>
			<l3 id="ge" display="Class" text="Where did you get that class?"/>
		</l2>
		<l2 id="di" display="Are you a...">
			<l3 id="ha" display="Guardian" text="Are you a Guardian?"/>
			<l3 id="hb" display="DragonLord" text="Are you a DragonLord?"/>
			<l3 id="hc" display="StarCaptain" text="Are you a StarCaptain?"/>
		</l2>
		<l2 id="dj" display="Do you play...">
			<l3 id="ia" display="AdventureQuest" text="Do you play AdventureQuest?"/>
			<l3 id="ib" display="DragonFable" text="Do you play DragonFable?"/>
			<l3 id="ic" display="MechQuest" text="Do you play MechQuest?"/>
		</l2>
		<l2 id="dl" display="What are you doing?" text="What are you doing?"/>
	</l1>
	<l1 display="Answers">
		<l2 id="ja" display="thanks/welcome">
			<l3 id="ka" display="Thanks!" text="Thanks!"/>
			<l3 id="kb" display="Thank you!" text="Thank you!"/>
			<l3 id="kc" display="Thanks for helping me." text="Thanks for helping me."/>
			<l3 id="kd" display="I owe you one." text="I owe you one.."/>
			<l3 id="ke" display="No problem!" text="No problem!"/>
			<l3 id="kf" display="You're welcome!" text="You're welcome!"/>
		</l2>
		<l2 id="jn" display="I am doing/trying to..">
			<l3 id="ma" display="Quest" text="I am doing a quest."/>
			<l3 id="mb" display="Farming" text="I am farming."/>
			<l3 id="mc" display="New" text="I am playing the new release."/>
			<l3 id="md" display="Level up." text="I am trying to level up."/>
			<l3 id="me" display="Rank up." text="I am trying to rank up."/>
		</l2>
		<l2 id="jb" display="I'm fine, thanks." text="I'm fine, thanks."/>	
		<l2 id="jc" display="Could be better." text="Could be better."/>
		<l2 id="jd" display="I don't think so." text="I don't think so."/>
		<l2 id="je" display="I don't know." text="I don't know."/>
		<l2 id="jf" display="Indeed." text="Indeed."/>
		<l2 id="jg" display="Pleased to meet you." text="Pleased to meet you."/>
		<l2 id="jh" display="Good." text="I am Good."/>
		<l2 id="ji" display="Evil." text="I am Evil."/>
		<l2 id="jj" display="Me too!" text="Me too!"/>
		<l2 id="jk" display="I got it...">
			<l3 id="la" display="as a drop." text="I got it as a drop."/>
			<l3 id="lb" display="from a shop." text="I got it from a shop."/>
		</l2>
		<l2 id="jl" display="Check the Wiki..." text="You can check the Wiki for the location."/>
		<l2 id="jm" display="Your Book of Lore will know that" text="Your Book of Lore will know that."/>
		<l2 id="jo" display="I can only use Canned Chat." text="I can only use Canned Chat."/>
	</l1>
	<l1 display="Meeting up">
		<l2 id="na" display="Follow me!" text="Follow me!"/>
		<l2 id="nb" display="Over here!" text="Over here!"/>
		<l2 id="nc" display="Goto me." text="Goto me."/>
		<l2 id="nd" display="I'll follow you." text="I'll follow you."/>
		<l2 id="ne" display="Maybe some other time." text="Maybe some other time."/>
		<l2 id="nf" display="Ok, let's go." text="Ok, let's go."/>
		<l2 id="ng" display="Come back here." text="Come back here."/>
		<l2 id="nh" display="I need to finish this first." text="I need to finish this first."/>
		<l2 id="ni" display="Seriously?" text="Seriously?"/>
		<l2 id="nj" display="*I'm going to...">
			<l3 id="oa" display="Artix" text="I'm going to the Artix Server."/>
			<l3 id="ob" display="Galanoth" text="I'm going to the Galanoth Server."/>	
			<l3 id="oh" display="Sir Ver" text="I'm going to Sir Ver."/>
			<l3 id="oi" display="Twig" text="I'm going to the Twig server."/>
			<l3 id="oj" display="Twilly" text="I'm going to the Twilly server."/>
			<l3 id="ok" display="Yorumi" text="I'm going to the Yorumi server."/>
			<l3 id="oj" display="TestingServer" text="I'm going to the TestingServer server."/>
			<l3 id="ok" display="TestingServer2" text="I'm going to the TestingServer2 server."/>
		</l2>
		<l2 id="nk" display="Sorry, I'm busy." text="Sorry, I'm busy."/>
	</l1>
	<l1 display="In Battle">
		<l2 id="pa" display="Can you..">
			<l3 id="qa" display="help with battle" text="Can you help me with this battle?"/>
			<l3 id="qb" display="help with Boss" text="Can you help me with the Boss?"/>
		</l2>
		<l2 id="pb" display="Planning...">
			<l3 id="ra" display="Let's attack now!" text="Let's attack now!"/>
			<l3 id="rb" display="I'll attack first." text="I'll attack first."/>
			<l3 id="rc" display="You go first." text="You go first."/>
			<l3 id="rd" display="I need to rest." text="I need to rest."/>
		</l2>
		<l2 id="pc" display="During the battle">
			<l3 id="sa" display="Heal, please!" text="Heal, please!"/>
			<l3 id="sb" display="MEDIC!" text="MEDIC!"/>
			<l3 id="sc" display="Help!" text="Help!"/>
			<l3 id="sd" display="I'm out of Mana." text="I'm out of Mana."/>
			<l3 id="se" display="Use your special attacks!" text="Use your special attacks!"/>
			<l3 id="sf" display="This monster is strong!" text="This monster is strong!"/>
			<l3 id="sg" display="Slay that monster!" text="Slay that monster!"/>
			<l3 id="sh" display="This is hard." text="This hard."/>
			<l3 id="si" display="This is easy." text="This easy."/>
			<l3 id="sj" display="Run away!" text="Run away!"/>
		</l2>
		<l2 id="pd" display="After battle">
			<l3 id="ta" display="Yes! I got the drop!" text="Yes! I got the drop!"/>
			<l3 id="tb" display="We did it!" text="We did it!"/>
			<l3 id="tc" display="You fight well." text="You fight well."/>
			<l3 id="td" display="Nooo! I died!" text="Nooo! I died!"/>
			<l3 id="tf" display="Let's try again!" text="Let's try again!"/>
		</l2>
	</l1>
	<l1 display="Exclamations">
		<l2 id="ua" display="Battle on!" text="Battle on!"/>
		<l2 id="uc" display="OMG!" text="OMG!"/>
		<l2 id="ud" display="lol" text="lol"/>
		<l2 id="uf" display="Woot!" text="Woot!"/>
		<l2 id="ug" display="Wow!" text="Wow"/>
		<l2 id="uh" display="High Five!" text="High Five!"/>
		<l2 id="ui" display="Congrats!" text="Congrats!"/>
		<l2 id="uj" display="Level up!" text="Level up!"/>
		<l2 id="uk" display="Rank up!" text="Rank up!"/>
		<l2 id="ul" display="LONG UN-LIVE THE SHADOWSCYTHE!!" text="LONG UN-LIVE THE SHADOWSCYTHE!!"/>
		<l2 id="um" display="Long live King Alteon the Good!!" text="Long live King Alteon the Good!!"/>
		<l2 id="un" display="This rocks!" text="This rocks!"/>
		<l2 id="uo" display="This is awesome!" text="This is awesome!"/>
		<l2 id="up" display="This is fun." text="This is fun."/>
		<l2 id="uq" display="That is really cool." text="That is really cool."/>
		<l2 id="ur" display="Cheer up!" text="Cheer up!"/>
		<l2 id="ut" display="Great!" text="Great!"/>
		<l2 id="uu" display="HaHa" text="HaHa"/>
	</l1>
	<l1 display="Stop">
		<l2 id="va" display="following me" text="Please stop following me."/>
		<l2 id="vb" display="doing that" text="Please stop doing that."/>
		<l2 id="vc" display="PMing me" text="Please stop PMing me."/>
	</l1>
	<l1 display="Smilies">
		<l2 id="wa" display=":)" text=":)"/>
		<l2 id="wb" display=":(" text=":("/>
		<l2 id="wc" display=":/" text=":/"/>
		<l2 id="wd" display=":|" text=":|"/>
		<l2 id="we" display=":O" text=":O"/>
		<l2 id="wf" display="D:" text="D:"/>
	</l1>
	<l1 id="x" display="Yes." text="Yes."/>
	<l1 id="y" display="No." text="No."/>
	<l1 id="z" display="OK." text="OK."/>
</CannedChat>
        ;
        private var profanityA:Vector.<String> = new <String>["@$$", "&&##", "anal", "arse", "ass", "a55", "a5s", "as5", "a$$", "a$s", "as$", "a5$", "a$5", "a*s", "*ss", "a**", "as*", "assclown", "assface", "asshole", "asswipe", "bastard", "beating the meat", "beef curtains", "beef flaps", "betch", "biatch", "bich", "bish", "b1ch", "b!ch", "blch", "b|ch", "bitch", "b1tch", "b!tch", "bltch", "b|tch", "bizzach", "blowjob", "boobies", "boobs", "b00bs", "buggery", "bullshit", "buttsex", "carpet muncher", "carpet munchers", "carpetlicker", "carpetlickers", "ch1nk", "chink", "chode", "clit", "cocaine", "cock", "cocks", "c0ck", "co*k", "c*ck", "cocksucker", "condom", "cracka", "cum", "cumming", "cums", "cummies", "cumguzzler", "cumlicker", "cuck", "cumsucker", "cumdrinker", "cunt", "cunts", "c*nt", "cu*t", "*unt", "cun*", "cumslut", "dicksucker", "damn", "d1ck", "dick", "di*k", "d*ck", "d**k", "d|ck", "dildo", "d1ldo", "dumbass", "dumb4ss", "dyke", "ejaculate", "f*ck", "feck", "f@g", "fag", "f4ggot", "f4gg0t", "faggot", "fap", "f4p", "fapping", "f4pping", "fatass", "fack", "feck", "felcher", "foreskin", "fhuck", "fking", "fuk", "fck", "fuck", "fuc", "fu*k", "fuuck", "fuuk", "fcuk", "fvck", "fvk", "fvvck", "fvvk", "fock", "fux0r", "fucken", "fucker", "fucking", "fudgepacker", "ganja", "gook", "h0r", "h*re", "hentai", "heroin", "h0mo", "h0m0", "homo", "horny", "injun", "jack off", "jerk off", "jackass", "j1sm", "jism", "j1zz", "jizz", "kawk", "kike", "klootzak", "knulle", "kraut", "kuk", "kunt", "kuksuger", "kurac", "kurwa", "kusi", "kyrpa", "l3+ch", "lesbo", "lez", "marijuana", "masturbate", "masturbation", "meat puppet", "merd", "milf", "molester", "m0lester", "m0l3ster", "m0l3st3r", "motherfucker", "muie", "mulkku", "nads", "nazi", "n1gga", "nigga", "nigger", "nutsack", "orospu", "orgasm", "orgy", "p0rn", "paska", "penis", "phuck", "pierdol", "pillu", "pimmel", "pimp", "piss", "poontsee", "porn", "p0rno", "p0rn0", "porno", "pr0n", "preteen", "pron", "prostitute", "pussy", "pussie", "pu$$y", "puta", "puto", "queef", "r4pe", "rape", "r4ped", "raped", "rapist", "retard", "rimjob", "schaffer", "schiess", "schlampe", "screw", "scrotum", "secks", "s3x", "sex", "s*x", "se*", "sharmuta", "sharmute", "shipal", "shit", "sh1t", "sh!t", "shlt", "sh|t", "shiz", "sh1z", "sh!z", "shlz", "sh|z", "shiit", "shi!t", "sh!it", "shilt", "shlit", "sh||t", "shi|t", "sh|it", "shiiz", "shi t", "shyt", "sh*t", "s*it", "s**t", "s***", "shlong", "skank", "skurwysyn", "slut", "sl*t", "s**t", "smartass", "smut", "spierdalaj", "splooge", "threesome", "tit", "tits", "titties", "twat", "vagina", "wank", "weed", "wetback", "whack off", "wh0re", "whore", "whoring", "wichser", "yolasite", "zabourah", "yolas1te", "y0lasite", "y0las1te", "webly", "w33bly", "web1y", "w33b1y", "anus", "4nus", "rectum", "r3ctum", "foda", "fodao", "phoda", "phodao", "Azzhole", "A$$hole", "AsshoIe", "Azzhole", "Asswipe", "Btch", "B!tch", "BItch", "BItch", "D!ck", "Dlck", "D!ldo", "Dumbass", "Dyke", "Fgt", "Faggot", "Fagget", "Fegget", "Feggit", "Feget", "Fggot", "Fggt", "Fhaggot", "F4g", "Fken", "Fkking", "fu/ck", "H#mo", "Nigga", "N|gger", "Niga", "Ngga", "Pen1s", "Rape", "Rhape", "Raep", "Buceta", "Xoxota", "Cachorra", "Cagada", "puta", "Foda-se", "Macaco", "Negrinho", "Merda", "Porra", "Merdimbuca", "Mijada", "Mijão", "Ninfeta", "Sapatao", "Cagada", "Cerote", "Chichis", "Cojer", "Cojido", "Culera", "Culero", "Culona", "Joto", "Mamahuevo", "Maricon", "Mierda", "Nachas", "Nalgas", "Nalgona", "Pendeja", "Pendejo", "Perra", "Pito", "Puta", "Puto", "Putas", "Retardado", "Tetas", "Verga", "Vergisima"];
        private var profanityB:Vector.<String> = new <String>["porn", "nigger", "slut", "dick"];
        private var profanityD:Vector.<String> = new <String>["chink", "puto", "puta", "oten"];
        private var profanityF:Vector.<String> = new <String>["nigga", "nigger", "cunt", "fag", "tranny", "shemale", "kontol", "vagina", "penis", "clitoris", "kike", "slut", "dick"];
        private var profanityC:Vector.<String> = new <String>["bitch", "b1tch", "b!tch", "bltch", "b|tch", "damn", "dick", "fag", "fuk", "fvk", "fvck", "fuck", "pussy", "shit", "sh1t", "sh!t", "shlt", "sh|t"];
        public var iChat:int = 0;

        public function Chat2(_arg_1:MovieClip)
        {
            this.r = _arg_1;
            rootClass = _arg_1;
            this.messages = [];
            this.initObject();
        }

        public function initObject():void
        {
        }

        public function init():void
        {
            this.initProfanity();
            this.mci = this.r.ui.mcInterface;
            this.mask = new Shape();
            this.mask.graphics.beginFill(0);
            this.mask.graphics.drawRect(0, 0, 312.7, this.r.ui.nc.ncTextLine.height);
            this.mask.graphics.endFill();
            this.mcInvis = new MovieClip();
            this.mcInvis.addChild(this.mask);
            this.r.ui.addChild(this.mcInvis);
            this.mcInvis.name = "ncMask";
            this.mcInvis.x = this.r.ui.nc.x;
            this.mcInvis.y = this.r.ui.nc.y;
            this.r.ui.nc.mask = this.r.ui.getChildByName("ncMask");
            rootClass.stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onScroll, false, 0, true);
            if (this.touch != null)
            {
                this.touch.detach();
            };
            this.touch = TouchScroll.attach(this.r.ui.nc, this.touchGet, this.touchSet, this.touchMax);
            this.mci.ncSendText.addEventListener(MouseEvent.CLICK, this.onBtnSendText, false, 0, true);
            this.mci.ncModeChat.addEventListener(MouseEvent.CLICK, this.onBtnShortTall, false, 0, true);
            this.mci.ncCannedChat.addEventListener(MouseEvent.CLICK, this.onCannedChat, false, 0, true);
            this.mcCannedChat = this.initCannedChat(this.xmlCannedOptions.children());
            t.addEventListener(TimerEvent.TIMER, this.closeCannedChatTimer);
            this.r.ui.addChild(this.mcCannedChat);
            LongPress.skip(this.mcCannedChat);
            this.mcCannedChat.addEventListener(MouseEvent.MOUSE_OVER, this.onCannedChatOver);
            this.mcCannedChat.addEventListener(MouseEvent.MOUSE_OUT, this.onCannedChatOut);
            this.mcCannedChat.y = (495 + (-(this.mcCannedChat.numChildren) * 23));
            this.mcCannedChat.visible = false;
            this.r.stage.addEventListener(KeyboardEvent.KEY_DOWN, this.r.key_StageGame);
            this.mci.ncText.addEventListener(KeyboardEvent.KEY_DOWN, this.r.key_ChatEntry);
            this.mci.ncText.addEventListener(Event.CHANGE, this.checkMsgType);
            this.r.fixInputHeight(this.mci.ncText);
            this.r.fixInputHeight(this.mci.ncPrefix);
            this.mci.ncHistory.addEventListener(MouseEvent.CLICK, this.onHistoryClick);
            this.r.ui.mouseEnabled = false;
            this.mci.mouseEnabled = false;
            this.r.ui.nc.mouseEnabled = false;
            this.r.ui.nc.mouseChildren = false;
            this.r.ui.nc.ncTextLine.mouseEnabled = false;
            this.r.ui.nc.ncTextLine.mouseChildren = false;
            this.mcInvis.mouseEnabled = false;
            this.mcInvis.mouseChildren = false;
            this.clearEverything();
            this.setMinimalMode(this.r.litePreference.data.dOptions["chatMinimal"]);
        }

        public function onMinimalOver(_arg_1:MouseEvent):void
        {
            this.bHovering = true;
            var _local_2:int;
            while (_local_2 < this.r.ui.nc.ncTextLine.numChildren)
            {
                this.r.ui.nc.ncTextLine.getChildAt(_local_2).alpha = ((this.r.ui.nc.ncTextLine.getChildAt(_local_2).isTS) ? 0.4 : 1);
                _local_2++;
            };
        }

        public function onMinimalOut(_arg_1:MouseEvent):void
        {
            this.bHovering = false;
            var _local_2:int;
            while (_local_2 < this.r.ui.nc.ncTextLine.numChildren)
            {
                this.r.ui.nc.ncTextLine.getChildAt(_local_2).alpha = 0;
                _local_2++;
            };
        }

        public function setMinimalMode(_arg_1:Boolean):void
        {
            var _local_2:int;
            if (_arg_1)
            {
                rootClass.stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onScroll);
                this.mci.ncText.addEventListener(MouseEvent.MOUSE_WHEEL, this.onScroll, false, 0, true);
                this.mci.ncText.addEventListener(MouseEvent.MOUSE_OVER, this.onMinimalOver, false, 0, true);
                this.mci.ncText.addEventListener(MouseEvent.MOUSE_OUT, this.onMinimalOut, false, 0, true);
                this.fadeQueue = [];
                this.fadeTimer = new Timer(70);
                this.fadeTimer.addEventListener(TimerEvent.TIMER, this.fadeEffect, false, 0, true);
                this.fadeTimer.start();
            }
            else
            {
                if (this.bMinimal)
                {
                    rootClass.stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onScroll, false, 0, true);
                    this.mci.ncText.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onScroll);
                    this.mci.ncText.removeEventListener(MouseEvent.MOUSE_OVER, this.onMinimalOver);
                    this.mci.ncText.removeEventListener(MouseEvent.MOUSE_OUT, this.onMinimalOut);
                    this.fadeQueue = null;
                    this.fadeTimer.reset();
                    this.fadeTimer.removeEventListener(TimerEvent.TIMER, this.fadeEffect);
                    this.fadeTimer = null;
                    this.bHovering = false;
                    _local_2 = 0;
                    while (_local_2 < this.r.ui.nc.ncTextLine.numChildren)
                    {
                        this.r.ui.nc.ncTextLine.getChildAt(_local_2).alpha = ((this.r.ui.nc.ncTextLine.getChildAt(_local_2).isTS) ? 0.4 : 1);
                        _local_2++;
                    };
                };
            };
            this.bMinimal = _arg_1;
            if (((this.bMinimal) && (this.fadeQueue.length == 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.r.ui.nc.ncTextLine.numChildren)
                {
                    this.r.ui.nc.ncTextLine.getChildAt(_local_2).alpha = 0;
                    _local_2++;
                };
            };
        }

        private function rebuildHistory():void
        {
            if (this.cmdHistory.length < 1)
            {
                return;
            };
            if (this.r.ui.getChildByName("mcHistory"))
            {
                this.r.ui.removeChild(this.r.ui.getChildByName("mcHistory"));
            };
            this.mcHistory = this.initHistory();
            this.r.ui.addChild(this.mcHistory);
            this.mcHistory.name = "mcHistory";
            this.mcHistory.x = 42.95;
            this.mcHistory.y = (495 + (-(this.mcHistory.numChildren) * 23));
            this.mcHistory.visible = false;
        }

        private function initHistory():MovieClip
        {
            var _local_6:*;
            var _local_7:MovieClip;
            var _local_1:MovieClip = new MovieClip();
            var _local_2:Number = 0;
            var _local_3:int;
            while (_local_3 < this.cmdHistory.length)
            {
                _local_6 = new CannedOption();
                _local_6.y = (_local_3 * 23);
                _local_6.addEventListener(MouseEvent.ROLL_OVER, this.onCmdRollOver, false, 0, true);
                _local_6.addEventListener(MouseEvent.ROLL_OUT, this.onCmdRollOut, false, 0, true);
                _local_6.txtChat.text = this.cmdHistory[_local_3];
                if (_local_6.txtChat.textWidth > _local_2)
                {
                    _local_2 = _local_6.txtChat.textWidth;
                };
                _local_6.mcMore.visible = false;
                _local_6.strMsg = this.cmdHistory[_local_3];
                _local_1.addChild(_local_6);
                _local_6.addEventListener(MouseEvent.CLICK, this.onCmdMouseClick, false, 0, true);
                _local_3++;
            };
            var _local_4:int;
            while (_local_4 < _local_1.numChildren)
            {
                _local_7 = MovieClip(_local_1.getChildAt(_local_4));
                _local_7.txtChat.width = (_local_2 + 6);
                _local_7.bg.width = (_local_2 + 20);
                _local_4++;
            };
            var _local_5:BevelFilter = new BevelFilter(1, 45, 0, 1, 0, 1, 0, 0, 1, 3);
            _local_1.filters = [_local_5];
            return (_local_1);
        }

        private function onCmdRollOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 25, 25, 25, 0);
        }

        private function onCmdRollOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
        }

        private function onCmdMouseClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.mci.ncText.text = _local_2.strMsg;
            this.mcHistory.visible = false;
            this.r.stage.focus = null;
        }

        public function onHistoryClick(_arg_1:MouseEvent):void
        {
            if (this.cmdHistory.length < 1)
            {
                return;
            };
            this.mcHistory.visible = (!(this.mcHistory.visible));
        }

        public function onCannedChat(_arg_1:MouseEvent):void
        {
            this.mcCannedChat.visible = (!(this.mcCannedChat.visible));
        }

        public function onClick(_arg_1:MouseEvent):void
        {
            if (((((_arg_1.target) && (_arg_1.target.parent)) && (_arg_1.target.parent.id)) && (_arg_1.target.parent.hasURL)))
            {
                this.onLinkSelected(_arg_1.target.parent.id);
            };
        }

        public function onBtnShortTall(_arg_1:MouseEvent):void
        {
            this.iChatMode++;
            if (this.iChatMode > 2)
            {
                this.iChatMode = 0;
            };
            this.r.ui.nc.visible = (!(this.iChatMode == 2));
            if (this.iChatMode == 2)
            {
                return;
            };
            this.bTall = (this.iChatMode == 1);
            this.r.ui.removeChild(this.r.ui.getChildByName("ncMask"));
            this.mask = new Shape();
            this.mask.graphics.beginFill(0);
            this.mask.graphics.drawRect(0, 0, 312.7, ((this.bTall) ? 324.6 : 118.1));
            this.mask.graphics.endFill();
            this.mcInvis = new MovieClip();
            this.mcInvis.addChild(this.mask);
            this.r.ui.addChild(this.mcInvis);
            this.mcInvis.name = "ncMask";
            this.mcInvis.x = this.r.ui.nc.x;
            this.mcInvis.y = ((this.bTall) ? (187.9 - 20) : 374.9);
            this.r.ui.nc.mask = this.r.ui.getChildByName("ncMask");
            this.mcInvis.mouseEnabled = false;
            this.mcInvis.mouseChildren = false;
            this.upConst = ((this.bTall) ? 187.4 : 51);
            this.heightConst = ((this.bTall) ? -132.95 : 83.45);
            this.rebuild();
        }

        public function onBtnSendText(_arg_1:MouseEvent):void
        {
            this.submitMsg(this.mci.ncText.text, chn.cur.typ, pmNm);
            this.r.stage.focus = null;
        }

        private function toBottom():void
        {
            this.r.ui.nc.ncTextLine.y = ((this.r.ui.nc.mask.height - this.r.ui.nc.ncTextLine.height) + this.heightConst);
            this.r.ui.nc.ncTextLine.y = (this.r.ui.nc.ncTextLine.y - (this.r.ui.nc.ncTextLine.getChildAt((this.r.ui.nc.ncTextLine.numChildren - 1)).height - 16.25));
        }

        private function setScrollForBottom(_arg_1:Boolean=false, _arg_2:Boolean=false):void
        {
            this.heightConst = ((this.bTall) ? -132.95 : 83.45);
            if (this.r.ui.nc.ncTextLine.numChildren < 1)
            {
                return;
            };
            if (this.r.litePreference.data.dOptions["chatScroll"])
            {
                if ((((this.wasBottom) && (_arg_1)) || (_arg_2)))
                {
                    this.toBottom();
                };
                return;
            };
            if (((_arg_1) || (_arg_2)))
            {
                this.toBottom();
            };
        }

        private function touchOff():Boolean
        {
            return ((rootClass.litePreference.data.bDisChatScroll) || (this.r.ui.nc.ncTextLine.numChildren < 1));
        }

        private function touchMax():Number
        {
            if (this.touchOff())
            {
                return (0);
            };
            this.setScrollForBottom();
            var _local_1:MovieClip = this.r.ui.nc.ncTextLine;
            return (Math.max(0, (this.upConst - (this.heightConst - (_local_1.height - this.r.ui.nc.mask.height)))));
        }

        private function touchGet():Number
        {
            return (this.upConst - this.r.ui.nc.ncTextLine.y);
        }

        private function touchSet(_arg_1:Number):void
        {
            var _local_2:Number = this.touchMax();
            if (_local_2 <= 0)
            {
                return;
            };
            if (_arg_1 >= _local_2)
            {
                this.toBottom();
            }
            else
            {
                this.r.ui.nc.ncTextLine.y = (this.upConst - _arg_1);
            };
        }

        public function onScroll(_arg_1:MouseEvent):void
        {
            if (rootClass.litePreference.data.bDisChatScroll)
            {
                return;
            };
            if (!this.r.ui.nc.hitTestPoint(_arg_1.stageX, _arg_1.stageY))
            {
                return;
            };
            var _local_2:MovieClip = this.r.ui.nc.ncTextLine;
            _arg_1.delta = (_arg_1.delta * 6);
            this.setScrollForBottom();
            _local_2.y = (_local_2.y + _arg_1.delta);
            if (_local_2.y >= this.upConst)
            {
                _local_2.y = this.upConst;
            }
            else
            {
                if (_local_2.y <= (this.heightConst - (_local_2.height - this.r.ui.nc.mask.height)))
                {
                    this.toBottom();
                };
            };
        }

        public function nuProfanityCheck(_arg_1:String, _arg_2:Boolean=false):Object
        {
            var _local_5:String;
            var _local_3:* = ((_arg_2) ? this.profanityD : this.profanityA);
            var _local_4:* = ((_arg_2) ? this.profanityF : this.profanityB);
            var _local_6:int;
            var _local_7:Object = {
                "code":0,
                "term":"",
                "index":-1,
                "indeces":[]
            };
            _local_5 = ((" " + this.removeHTML(this.cleanStr(_arg_1.toLowerCase()))) + " ");
            _local_5 = rootClass.stripMarks(_local_5);
            _local_5 = rootClass.stripDuplicateVowels(_local_5);
            _local_5 = _local_5.replace(this.regExpMultiG, "gg");
            _local_6 = 0;
            while (_local_6 < _local_3.length)
            {
                _local_7.index = _local_5.indexOf(((" " + _local_3[_local_6]) + " "));
                if (_local_7.index > -1)
                {
                    _local_7.term = _local_3[_local_6];
                    _local_7.indeces.push({"term":_local_7.term});
                    _local_7.code = 1;
                };
                _local_6++;
            };
            _local_5 = rootClass.stripDuplicateVowels(this.removeHTML(this.cleanStr(_arg_1.toLowerCase())));
            _local_5 = rootClass.stripWhiteStrict(_local_5);
            _local_5 = _local_5.replace(this.regExpMultiG, "gg");
            _local_6 = 0;
            while (_local_6 < _local_4.length)
            {
                _local_7.index = _local_5.indexOf(_local_4[_local_6]);
                if (_local_7.index > -1)
                {
                    _local_7.term = _local_4[_local_6];
                    _local_7.indeces.push({"term":_local_7.term});
                    _local_7.code = 2;
                };
                _local_6++;
            };
            return (_local_7);
        }

        public function createAsterisk(_arg_1:int):*
        {
            var _local_2:* = "";
            var _local_3:int;
            while (_local_3 < _arg_1)
            {
                _local_2 = (_local_2 + "*");
                _local_3++;
            };
            return (_local_2);
        }

        public function buildRegex(_arg_1:String):String
        {
            var _local_2:* = "";
            var _local_3:int;
            while (_local_3 < _arg_1.length)
            {
                _local_2 = (_local_2 + ((("(" + ((this.regexEscapes.indexOf(_arg_1.charAt(_local_3)) > -1) ? "\\" : "")) + _arg_1.charAt(_local_3)) + ")+"));
                _local_3++;
            };
            return (_local_2);
        }

        public function forceRemove(_arg_1:String):String
        {
            var _local_2:String = _arg_1;
            var _local_3:RegExp = /\W*?(cum|faggot)\W*\b/gi;
            return (_local_2.replace(_local_3, ""));
        }

        public function maskStringBetween(_arg_1:String, _arg_2:Array):String
        {
            var _local_4:*;
            var _local_5:String;
            var _local_6:String;
            var _local_3:String = _arg_1;
            if (_arg_2.length > 0)
            {
                for each (_local_4 in _arg_2)
                {
                    _local_5 = this.buildRegex(_local_4.term);
                    _local_6 = (_local_5 + "|gi");
                    if (this._regexCache[_local_6] == null)
                    {
                        this._regexCache[_local_6] = new RegExp(_local_5, "gi");
                    };
                    _local_3 = _local_3.replace(this._regexCache[_local_6], this.createAsterisk(3));
                };
            }
            else
            {
                trace("[Chat] ERR maskStringBetween: malformed indeces array");
            };
            return (_local_3);
        }

        public function pushMsg(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*, _arg_5:*, _arg_6:int=0):*
        {
            var _local_9:Boolean;
            var _local_10:int;
            var _local_11:*;
            var _local_12:Object;
            var _local_13:Object;
            var _local_14:*;
            var _local_15:*;
            var _local_16:Number;
            var _local_17:String;
            if (this.r.litePreference.data.bChatFilter)
            {
                if (((this.r.litePreference.data.dOptions["disRed"]) && (_arg_1 == "warning")))
                {
                    _local_9 = true;
                    if (_arg_2.indexOf("You are out of range!") > -1)
                    {
                        _local_9 = false;
                    }
                    else
                    {
                        if (_arg_2.indexOf("is not ready yet.") > -1)
                        {
                            _local_9 = false;
                        }
                        else
                        {
                            if (_arg_2.indexOf("No target selected!") > -1)
                            {
                                _local_9 = false;
                            }
                            else
                            {
                                if (_arg_2.indexOf("Not enough mana!") > -1)
                                {
                                    _local_9 = false;
                                };
                            };
                        };
                    };
                    if (!_local_9)
                    {
                        return;
                    };
                };
            };
            if (((!(ignoreList.data.users == null)) && (ignoreList.data.users.indexOf(_arg_3) > -1)))
            {
                return;
            };
            _arg_2 = this.cleanStr(_arg_2);
            var _local_7:Boolean;
            if (_arg_3 != "SERVER")
            {
                _local_10 = 0;
                _local_11 = rootClass.stripWhite(_arg_2.toLowerCase());
                _local_12 = this.nuProfanityCheck(_arg_2.toLowerCase());
                _local_13 = this.profanityCheck(_arg_2.toLowerCase());
                if (((!(_arg_3.toLowerCase() == rootClass.sfc.myUserName)) && (_arg_6 == 0)))
                {
                    if (((this.strContains(_local_11, illegalStrings)) || (this.strContains(_local_11, unsendable))))
                    {
                        _local_10 = 1;
                    };
                    _local_11 = this.r.stripWhiteStrict(_arg_2.toLowerCase());
                    if (this.strContains(_local_11, ["email", "password"]))
                    {
                        _local_10 = 1;
                    };
                    if (((_arg_1 == "whisper") && (this.modWhisperCheck(_arg_2) > 0)))
                    {
                        _local_7 = true;
                    };
                    if (_local_10)
                    {
                        return;
                    };
                };
                if (((_local_12.code) && (rootClass.uoPref.bProf)))
                {
                    _arg_2 = this.maskStringBetween(_arg_2, _local_12.indeces);
                };
                if (!rootClass.uoPref.bProf)
                {
                    _local_12 = this.nuProfanityCheck(_arg_2.toLowerCase(), true);
                    if (_local_12.code)
                    {
                        _arg_2 = this.maskStringBetween(_arg_2, _local_12.indeces);
                    };
                };
                _arg_2 = this.forceRemove(_arg_2);
            };
            if (((_arg_3.toLowerCase() == rootClass.sfc.myUserName) && (rootClass.world.myAvatar.objData.intActivationFlag == 1)))
            {
                this.pushMsg("warning", "Confirm your email at https://account.aq.com/ to protect your account and remove this message. ", "SERVER", "", 0);
                return;
            };
            if (((this.bMinimal) && (this.messages.length > 2)))
            {
                _local_14 = this.messages[(this.messages.length - 1)];
                _local_15 = 0;
                while (_local_15 < 2)
                {
                    if ((((((_local_14.msg == _arg_2) && ((_local_14.user == _arg_3) || ((_arg_3 == "SERVER") && (_local_14.user == "")))) && (_local_14.typ == _arg_1)) && (_local_14.rnm == _arg_4)) && (_local_14.org == _arg_5)))
                    {
                        return;
                    };
                    _local_14 = this.messages[(this.messages.length - 2)];
                    _local_15++;
                };
            };
            var _local_8:Object = {
                "id":this.messages.length,
                "typ":_arg_1,
                "rnm":_arg_4,
                "org":_arg_5,
                "user":_arg_3,
                "time":"0:00",
                "msg":_arg_2,
                "tMC":null,
                "mc":null
            };
            _local_8.user = ((_arg_3 == "SERVER") ? "" : _arg_3);
            if (this.isChannel(_arg_1))
            {
                if (_arg_1 == "zone")
                {
                    _arg_3 = this.r.strToProperCase(_arg_3);
                    this.popBubble(("u:" + _arg_3), _arg_2, _arg_1);
                };
                this.messages.push(_local_8);
                if (((((this.r.ui) && (this.r.ui.nc)) && (this.r.ui.nc.ncTextLine)) && (this.r.ui.nc.mask)))
                {
                    _local_16 = (this.heightConst - (this.r.ui.nc.ncTextLine.height - this.r.ui.nc.mask.height));
                    this.wasBottom = (Math.round(this.r.ui.nc.ncTextLine.y) == Math.round(_local_16));
                };
                this.buildMessage(this.messages[(this.messages.length - 1)]);
            };
            if (_local_7)
            {
                this.pushMsg("warning", (_arg_3 + " IS NOT A MODERATOR.  DO NOT GIVE ACCOUNT INFORMATION TO OTHER PLAYERS."), "SERVER", "", 0);
                _local_17 = (("<font color='#FF0000'>WARNING</font><br/><font color='#FFFFFF'>" + _arg_3.toUpperCase()) + "</font><font color='#FFFFFF'> IS NOT A MODERATOR.<br/>Do not give account information to other players.<font>");
                _local_17 = (_local_17 + "<br/><a href='event:link::https://aq.com/safety.asp'><font color='#66CCFF'><u>Click here</u></font></a> to learn more.");
                this.r.ui.ToolTip.openWith({
                    "str":_local_17,
                    "lowerright":true,
                    "invert":true,
                    "closein":10000
                });
            };
        }

        public function clearMessages():void
        {
            if (((this.mci) && (this.r.ui.nc)))
            {
                while (this.r.ui.nc.ncTextLine.numChildren > 0)
                {
                    this.r.ui.nc.ncTextLine.removeChildAt(0);
                };
            };
        }

        public function clearEverything():void
        {
            this.clearMessages();
            this.filterCode = 0;
            if (((this.mci) && (this.r.ui.nc)))
            {
                this.messages = [];
            };
        }

        public function bMinMaxClick(_arg_1:MouseEvent):void
        {
        }

        public function format_time():String
        {
            var _local_4:String;
            var _local_1:Number = rootClass.date_server.hours;
            var _local_2:Number = rootClass.date_server.minutes;
            var _local_3:* = "PM";
            if (_local_1 < 10)
            {
                _local_4 = ("0" + _local_1);
            };
            if (_local_1 > 12)
            {
                _local_1 = (_local_1 - 12);
            }
            else
            {
                if (_local_1 == 0)
                {
                    _local_3 = "AM";
                    _local_1 = 12;
                }
                else
                {
                    if (_local_1 < 12)
                    {
                        _local_3 = "AM";
                    };
                };
            };
            _local_4 = ("" + _local_1);
            var _local_5:String = ("" + _local_2);
            if (_local_2 < 10)
            {
                _local_5 = ("0" + _local_2);
            };
            if (_local_5 == "NaN")
            {
                return ("");
            };
            return ((((_local_4 + ":") + _local_5) + " ") + _local_3);
        }

        public function buildMessage(_arg_1:Object):void
        {
            var _local_5:String;
            var _local_6:String;
            var _local_11:TextField;
            var _local_12:TextFormat;
            var _local_13:*;
            var _local_14:MovieClip;
            var _local_15:*;
            var _local_16:MovieClip;
            if (this.format_time() != "")
            {
                _local_11 = new TextField();
                _local_12 = new TextFormat();
                _local_12.font = "Arial";
                _local_12.size = 9;
                _local_12.color = 0xFFFFFF;
                _local_12.indent = -10;
                _local_12.leftMargin = 10;
                _local_12.align = TextFormatAlign.RIGHT;
                _local_13 = this.format_time();
                _local_11.text = _local_13;
                _local_11.antiAliasType = AntiAliasType.ADVANCED;
                _local_11.embedFonts = true;
                _local_11.setTextFormat(_local_12, 0, _local_11.text.length);
                _local_11.filters = [CHAT_SHADOW];
                _local_11.width = 44.1;
                _local_14 = new MovieClip();
                _local_14.addChild(_local_11);
                _local_14.alpha = 0.4;
                _arg_1.tMC = _local_14;
            };
            var _local_2:TextField = new TextField();
            _local_2.antiAliasType = AntiAliasType.ADVANCED;
            _local_2.embedFonts = true;
            _local_2.multiline = true;
            _local_2.wordWrap = true;
            _local_2.autoSize = TextFieldAutoSize.LEFT;
            _local_2.filters = [CHAT_SHADOW];
            var _local_3:TextFormat = new TextFormat();
            _local_3.font = "Arial";
            _local_3.size = 11;
            _local_3.color = 0xFFFFFF;
            var _local_4:TextFormat = new TextFormat();
            _local_4.font = "Arial";
            _local_4.size = 11;
            _local_4.color = chn[_arg_1.typ].col;
            _local_4.indent = -10;
            _local_4.leftMargin = 10;

            var rankAvatar:Avatar = null;
            var rankPrefix:String = "";
            var rankPrefixColor:String = "FFFFFF";
            var rankChatColor:String = String(chn[_arg_1.typ].col);
            var rankPrefixFormat:TextFormat = _local_4;
            if (_arg_1.typ != "whisper" && _arg_1.user != null && _arg_1.user != "" && _arg_1.user != "SERVER")
            {
                rankAvatar = this.r.world.getAvatarByUserName(String(_arg_1.user));
                if (rankAvatar != null && rankAvatar.objData != null)
                {
                    rankPrefix = String(rankAvatar.objData.sStaffPrefix == null ? "" : rankAvatar.objData.sStaffPrefix);
                    rankPrefixColor = String(rankAvatar.objData.sStaffLabelColor == null ? "FFFFFF" : rankAvatar.objData.sStaffLabelColor).replace("#", "");
                    rankChatColor = String(rankAvatar.objData.sStaffChatColor == null ? chn[_arg_1.typ].col : rankAvatar.objData.sStaffChatColor).replace("#", "");

                    if (rankPrefixColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(rankPrefixColor))
                    {
                        _local_3.color = uint("0x" + rankPrefixColor);
                    };
                    if (rankChatColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(rankChatColor))
                    {
                        _local_4.color = uint("0x" + rankChatColor);
                    };
                    if (rankPrefix.length > 0 && rankPrefixColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(rankPrefixColor))
                    {
                        _local_5 = "[" + rankPrefix + "] ";
                        rankPrefixFormat = new TextFormat();
                        rankPrefixFormat.font = "Arial";
                        rankPrefixFormat.size = 11;
                        rankPrefixFormat.color = uint("0x" + rankPrefixColor);
                        rankPrefixFormat.indent = -10;
                        rankPrefixFormat.leftMargin = 10;
                    };
                };
            };

            if (_arg_1.typ == "whisper")
            {
                if (((_arg_1.user == this.r.sfc.myUserName) || (this.isMyModHandle(_arg_1.user))))
                {
                    if (_arg_1.org == 0)
                    {
                        _local_4.color = uint(("0x" + rootClass.modColor("FF00FF", "666666", "-")));
                        _local_5 = "To ";
                    }
                    else
                    {
                        _local_5 = "From ";
                    };
                }
                else
                {
                    _local_5 = "From ";
                };
            }
            else
            {
                _local_5 = (rankPrefix.length > 0 ? ("[" + rankPrefix + "] ") : ((chn[_arg_1.typ].tag == "") ? "" : (("[" + chn[_arg_1.typ].tag) + "] ")));
            };
            if (_arg_1.typ == "whisper")
            {
                if (((_arg_1.user == this.r.sfc.myUserName) || (this.isMyModHandle(_arg_1.user))))
                {
                    if (_arg_1.org == 0)
                    {
                        _local_6 = (_arg_1.rnm + ": ");
                    }
                    else
                    {
                        _local_6 = (_arg_1.user + ": ");
                    };
                }
                else
                {
                    _local_6 = (_arg_1.user + ": ");
                };
            }
            else
            {
                _local_6 = (_arg_1.user + ((_arg_1.user == "") ? "" : ": "));
            };
            _local_2.width = ((_arg_1.tMC) ? 266.5 : 314);
            _local_2.text = ((_local_5 + _local_6) + _arg_1.msg);
            if (_local_2.text.length < 1)
            {
                this.messages.pop();
                return;
            };
            if (_local_5 != "")
            {
                _local_2.setTextFormat(rankPrefixFormat, 0, _local_5.length);
                _local_2.setTextFormat(_local_3, _local_5.length, (_local_5.length + _local_6.length));
                _local_2.setTextFormat(_local_4, (_local_5.length + _local_6.length), _local_2.text.length);
            }
            else
            {
                if (_local_6 != "")
                {
                    _local_2.setTextFormat(_local_3, 0, (_local_6.length - 2));
                    _local_2.setTextFormat(_local_4, (_local_6.length - 2), _local_2.text.length);
                }
                else
                {
                    _local_2.setTextFormat(_local_4, 0, _local_2.text.length);
                };
            };
            _local_2.width = ((_arg_1.tMC) ? 266.5 : 314);
            var _local_7:TextFormat = new TextFormat();
            _local_7.font = "Arial";
            _local_7.size = 11;
            _local_7.color = 16777113;
            _local_7.underline = true;
            regExpURL.lastIndex = 0;
            var _local_8:Object = regExpURL.exec(_local_2.text);
            while (_local_8 != null)
            {
                _local_2.setTextFormat(_local_7, _local_8.index, (_local_8.index + _local_8[0].length));
                _local_8 = regExpURL.exec(_local_2.text);
                _arg_1.hasURL = true;
            };
            var _local_9:MovieClip = new MovieClip();
            _local_9.addChild(_local_2);
            _local_9.mouseEnabled = (_local_9.mouseChildren = false);
            _arg_1.mc = _local_9;
            if (((this.filterCode > 0) || (this.messages.length >= this.lineLimit)))
            {
                if (this.messages.length >= this.lineLimit)
                {
                    if ((((this.filterCode > 0) && (this.r.ui.nc.ncTextLine.numChildren >= (this.lineLimit * 2))) || ((this.filterCode == 0) && (this.r.ui.nc.ncTextLine.numChildren > 0))))
                    {
                        _local_15 = 0;
                        while (_local_15 < 50)
                        {
                            this.messages.shift();
                            if (this.r.ui.nc.ncTextLine.numChildren >= 2)
                            {
                                if (this.r.ui.nc.ncTextLine.getChildAt(0).isTS)
                                {
                                    this.r.ui.nc.ncTextLine.removeChildAt(0);
                                };
                                this.r.ui.nc.ncTextLine.removeChildAt(0);
                            };
                            _local_15++;
                        };
                    };
                };
                this.rebuild();
                return;
            };
            if (_arg_1.tMC)
            {
                _local_16 = this.r.ui.nc.ncTextLine.addChild(_arg_1.tMC);
                _local_16.mouseEnabled = false;
                _local_16.id = _arg_1.id;
                _local_16.isTS = true;
                if (this.messages.length > 1)
                {
                    _local_16.y = ((this.messages[(this.messages.length - 2)].mc.y + this.messages[(this.messages.length - 2)].mc.height) + 1.55);
                };
                if (((this.bMinimal) && (!(this.bHovering))))
                {
                    this.pushFade(_local_16);
                };
            };
            var _local_10:MovieClip = this.r.ui.nc.ncTextLine.addChild(_arg_1.mc);
            _local_10.mouseEnabled = false;
            _local_10.id = _arg_1.id;
            _local_10.hasURL = _arg_1.hasURL;
            _local_10.x = ((_arg_1.tMC) ? 47.45 : 0);
            if (this.messages.length > 1)
            {
                _local_10.y = (this.messages[(this.messages.length - 2)].mc.y + this.messages[(this.messages.length - 2)].mc.height);
            };
            if (((this.bMinimal) && (!(this.bHovering))))
            {
                this.pushFade(_local_10);
            };
            this.setScrollForBottom(true, ((_arg_1.typ == "server") && (_arg_1.msg == "Character load complete.")));
        }

        public function onLinkSelected(_arg_1:Number):void
        {
            var _local_2:*;
            var _local_3:Object;
            var _local_4:MovieClip;
            var _local_5:*;
            for each (_local_2 in this.messages)
            {
                if (((_local_2.id == _arg_1) && (_local_2.hasURL)))
                {
                    regExpURL.lastIndex = 0;
                    _local_3 = regExpURL.exec(_local_2.msg);
                    while (_local_3 != null)
                    {
                        _local_4 = new ModalMC();
                        _local_5 = {};
                        _local_5.strBody = (("Are you sure you want to go to " + _local_3[0]) + "?");
                        _local_5.callback = this.urlTraverse;
                        _local_5.params = {"url":_local_3[0]};
                        _local_5.btns = "dual";
                        this.r.ui.ModalStack.addChild(_local_4);
                        _local_4.init(_local_5);
                        _local_3 = regExpURL.exec(_local_2.msg);
                    };
                };
            };
        }

        public function urlTraverse(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                navigateToURL(new URLRequest(_arg_1.url), "_blank");
            };
            this.r.stage.focus = null;
        }

        public function pushFade(_arg_1:Object):void
        {
            this.fadeQueue.push([_arg_1, getTimer()]);
            if (((this.fadeTimer) && (!(this.fadeTimer.running))))
            {
                this.fadeTimer.start();
            };
        }

        public function fadeEffect(_arg_1:TimerEvent):void
        {
            var _local_4:int;
            var _local_5:Array;
            if ((((!(this.r.ui)) || (!(this.r.ui.nc))) || (!(this.r.ui.nc.ncTextLine))))
            {
                return;
            };
            if (((this.bHovering) || (this.fadeQueue.length < 1)))
            {
                if (this.bHovering)
                {
                    this.fadeQueue = [];
                };
                if (!this.bHovering)
                {
                    _local_4 = 0;
                    while (_local_4 < this.r.ui.nc.ncTextLine.numChildren)
                    {
                        this.r.ui.nc.ncTextLine.getChildAt(_local_4).alpha = 0;
                        _local_4++;
                    };
                };
                this.fadeTimer.stop();
                return;
            };
            var _local_2:int = getTimer();
            var _local_3:int = (this.fadeQueue.length - 1);
            while (_local_3 >= 0)
            {
                _local_5 = this.fadeQueue[_local_3];
                if (!_local_5[0])
                {
                    this.fadeQueue.splice(_local_3, 1);
                }
                else
                {
                    if ((_local_2 - _local_5[1]) >= 45000)
                    {
                        if (_local_5[0].alpha > 0)
                        {
                            _local_5[0].alpha = (_local_5[0].alpha - 0.05);
                        };
                        if (_local_5[0].alpha <= 0)
                        {
                            this.fadeQueue.splice(_local_3, 1);
                        };
                    };
                };
                _local_3--;
            };
        }

        public function rebuild():void
        {
            var _local_1:Object;
            var _local_3:*;
            var _local_4:MovieClip;
            var _local_5:MovieClip;
            this.clearMessages();
            var _local_2:* = 0;
            for (;_local_2 < this.messages.length;_local_2++)
            {
                _local_3 = this.messages[_local_2];
                if (this.filterCode > 0)
                {
                    if (this.filterCode == 1)
                    {
                        if (_local_3.typ != "party") continue;
                    }
                    else
                    {
                        if (this.filterCode == 2)
                        {
                            if (_local_3.typ != "guild") continue;
                        }
                        else
                        {
                            if (this.filterCode == 3)
                            {
                                if ((((!(_local_3.typ == "zone")) && (!(_local_3.typ == "moderator"))) && (!(_local_3.typ == "whisper")))) continue;
                            };
                        };
                    };
                };
                if (_local_3.tMC)
                {
                    _local_5 = this.r.ui.nc.ncTextLine.addChild(_local_3.tMC);
                    _local_5.mouseEnabled = false;
                    _local_5.id = _local_3.id;
                    _local_5.x = 0;
                    if (_local_1)
                    {
                        _local_5.y = ((_local_1.mc.y + _local_1.mc.height) + 1.55);
                    }
                    else
                    {
                        _local_5.y = 1.55;
                    };
                };
                _local_4 = this.r.ui.nc.ncTextLine.addChild(_local_3.mc);
                _local_4.mouseEnabled = false;
                _local_4.id = _local_3.id;
                _local_4.hasURL = _local_3.hasURL;
                _local_4.x = ((_local_3.tMC) ? 47.45 : 0);
                if (_local_1)
                {
                    _local_4.y = (_local_1.mc.y + _local_1.mc.height);
                }
                else
                {
                    _local_4.y = 0;
                };
                _local_1 = _local_3;
            };
            this.setScrollForBottom(true);
        }

        private function initProfanity():void
        {
            var _local_4:String;
            var _local_1:Array = new Array("butt", "pron", "rape", "tits", "shi t", "shi t");
            var _local_2:Array = new Array("as5", "a5s", "a$$", "a5$", "a$5", "as$", "fck", "fkc", "fvk", "fuck", "fvck", "fukk", "fvkk", "sh!t", "sh|t", "sh1t", "shiz");
            var _local_3:int;
            while (_local_3 < this.profanityA.length)
            {
                _local_4 = rootClass.stripWhiteStrict(this.profanityA[_local_3]);
                if (((_local_1.indexOf(_local_4) == -1) && ((_local_4.length > 4) || (_local_2.indexOf(_local_4) > -1))))
                {
                    this.profanityB.push(_local_4);
                }
                else
                {
                    if (this.profanityA[_local_3].indexOf("*") > -1)
                    {
                        this.profanityB.push(this.profanityA[_local_3]);
                    };
                };
                _local_3++;
            };
        }

        override protected function initCannedChat(_arg_1:XMLList):MovieClip
        {
            var _local_7:XML;
            var _local_8:*;
            var _local_9:String;
            var _local_10:MovieClip;
            var _local_2:MovieClip = new MovieClip();
            var _local_3:Number = 0;
            var _local_4:int;
            while (_local_4 < _arg_1.length())
            {
                _local_7 = _arg_1[_local_4];
                _local_8 = new CannedOption();
                _local_8.y = (_local_4 * 23);
                _local_8.addEventListener(MouseEvent.ROLL_OVER, this.onRollOver);
                _local_8.addEventListener(MouseEvent.ROLL_OUT, this.onRollOut);
                _local_8.txtChat.text = _local_7.attribute("display").toString();
                if (_local_8.txtChat.textWidth > _local_3)
                {
                    _local_3 = _local_8.txtChat.textWidth;
                };
                _local_8.strMsg = _local_7.attribute("text").toString();
                _local_8.id = _local_7.attribute("id").toString();
                _local_2.addChild(_local_8);
                if (_local_7.children().length() > 0)
                {
                    _local_8.mcMoreOptions = this.initCannedChat(_local_7.children());
                    _local_8.addChild(_local_8.mcMoreOptions);
                    _local_8.mcMoreOptions.visible = false;
                    _local_8.addEventListener(MouseEvent.CLICK, this.onMoreClick);
                    _local_9 = _local_8.txtChat.text;
                    if (((_local_9 == "During the battle") || (_local_9 == "*I'm going to...")))
                    {
                        _local_8.mcMoreOptions.y = (_local_8.mcMoreOptions.y - 100);
                    };
                }
                else
                {
                    _local_8.mcMore.visible = false;
                    _local_8.addEventListener(MouseEvent.CLICK, this.onMouseClick);
                };
                _local_4++;
            };
            var _local_5:int;
            while (_local_5 < _local_2.numChildren)
            {
                _local_10 = MovieClip(_local_2.getChildAt(_local_5));
                _local_10.txtChat.width = (_local_3 + 6);
                _local_10.bg.width = (_local_3 + 20);
                _local_10.mcMore.x = (_local_10.bg.width - 10);
                if (_local_10.mcMoreOptions != null)
                {
                    _local_10.mcMoreOptions.x = _local_10.bg.width;
                };
                _local_5++;
            };
            var _local_6:BevelFilter = new BevelFilter(1, 45, 0, 1, 0, 1, 0, 0, 1, 3);
            _local_2.filters = [_local_6];
            return (_local_2);
        }

        public function closeCannedChat():void
        {
            this.mcCannedChat.visible = false;
        }

        private function onRollOver(_arg_1:MouseEvent):*
        {
            var _local_3:*;
            var _local_4:Point;
            var _local_5:Point;
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 25, 25, 25, 0);
            if (_arg_1.currentTarget.mcMoreOptions != null)
            {
                _arg_1.currentTarget.mcMoreOptions.visible = true;
                _local_3 = _arg_1.currentTarget;
                _local_4 = new Point(_local_3.x, ((_local_3.y + _local_3.mcMoreOptions.y) + (_local_3.mcMoreOptions.numChildren * 23)));
                _local_5 = this.mcCannedChat.localToGlobal(_local_4);
                if (_local_5.y > 500)
                {
                    _local_3.mcMoreOptions.y = (_local_3.mcMoreOptions.y - (_local_5.y - 500));
                };
            };
        }

        private function onMoreClick(_arg_1:MouseEvent):*
        {
            if (!_arg_1.currentTarget.mcMoreOptions.contains(DisplayObject(_arg_1.target)))
            {
                this.onRollOver(_arg_1);
            };
        }

        private function onRollOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
            if (_arg_1.currentTarget.mcMoreOptions != null)
            {
                _arg_1.currentTarget.mcMoreOptions.visible = false;
            };
        }

        private function onMouseClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            if (_local_2.id == "emote")
            {
                this.submitMsg(("/" + _local_2.strMsg), "emote", rootClass.sfc.myUserName);
            }
            else
            {
                rootClass.sfc.sendXtMessage("zm", "cc", [_local_2.id], "str", 1);
            };
            this.closeCannedChat();
        }

        private function onCannedChatOver(_arg_1:MouseEvent):*
        {
            if (t != null)
            {
                t.reset();
            };
        }

        private function onCannedChatOut(_arg_1:MouseEvent):*
        {
            t.start();
        }

        private function closeCannedChatTimer(_arg_1:TimerEvent):*
        {
            this.closeCannedChat();
        }

        public function getCCText(_arg_1:String):String
        {
            var _local_2:XML = this.getCCOption(_arg_1, this.xmlCannedOptions.children());
            if (_local_2 != null)
            {
                return (_local_2.attribute("text").toString());
            };
            return ("");
        }

        private function getCCOption(_arg_1:String, _arg_2:XMLList):XML
        {
            var _local_4:XML;
            var _local_5:XML;
            var _local_3:int;
            while (_local_3 < _arg_2.length())
            {
                _local_4 = _arg_2[_local_3];
                if (_local_4.children().length() == 0)
                {
                    if (_local_4.attribute("id").toString() == _arg_1)
                    {
                        return (_local_4);
                    };
                }
                else
                {
                    _local_5 = this.getCCOption(_arg_1, _local_4.children());
                    if (_local_5 != null)
                    {
                        return (_local_5);
                    };
                };
                _local_3++;
            };
            return (null);
        }

        private function isMyModHandle(_arg_1:String):Boolean
        {
            if (((_arg_1.split("-")[0] == "Moderator") && (int((_arg_1.split("-")[1] == this.r.world.modID)))))
            {
                return (true);
            };
            return (false);
        }

        internal function popBubble(_arg_1:*, _arg_2:*, _arg_3:*):*
        {
            var _local_4:* = null;
            var _local_5:* = _arg_1.split(":")[0];
            _arg_1 = _arg_1.substr(2);
            switch (_local_5)
            {
                case "u":
                    _local_4 = this.r.world.getMCByUserName(_arg_1);
                    break;
            };
            if (_local_4 != null)
            {
                _local_4.bubble.ti.autoSize = TextFieldAutoSize.CENTER;
                _local_4.bubble.ti.wordWrap = true;
                _local_4.bubble.ti.text = _arg_2;
                _local_4.bubble.bg.width = int((_local_4.bubble.ti.textWidth + 12));
                _local_4.bubble.bg.height = int((_local_4.bubble.ti.textHeight + 8));
                _local_4.bubble.y = ((_local_4.pname.y - _local_4.bubble.bg.height) - 4);
                _local_4.bubble.bg.x = (0 - (_local_4.bubble.bg.width / 2));
                _local_4.bubble.arrow.y = ((_local_4.bubble.bg.y + _local_4.bubble.bg.height) - 2);
                _local_4.bubble.visible = true;
                _local_4.bubble.alpha = 100;
                if (_local_4.kv == null)
                {
                    _local_4.kv = new Killvis();
                    _local_4.kv.kill(_local_4.bubble, 3000);
                }
                else
                {
                    _local_4.kv.resetkill();
                };
            };
        }

        public function profanityCheck(_arg_1:String):Object
        {
            var _local_2:String;
            var _local_3:int;
            var _local_4:Object = {
                "code":0,
                "term":"",
                "index":-1,
                "indeces":[]
            };
            _local_2 = ((" " + this.cleanStr(_arg_1.toLowerCase())) + " ");
            _local_2 = this.r.stripMarks(_local_2);
            _local_2 = this.r.stripDuplicateVowels(_local_2);
            _local_3 = 0;
            while (_local_3 < this.profanityA.length)
            {
                _local_4.index = _local_2.indexOf(((" " + this.profanityA[_local_3]) + " "));
                if (_local_4.index > -1)
                {
                    _local_4.term = this.profanityA[_local_3];
                    _local_4.code = 1;
                    return (_local_4);
                };
                _local_3++;
            };
            _local_2 = this.r.stripDuplicateVowels(this.cleanStr(_arg_1.toLowerCase()));
            _local_2 = this.r.stripWhiteStrict(_local_2);
            _local_3 = 0;
            while (_local_3 < this.profanityB.length)
            {
                _local_4.index = _local_2.indexOf(this.profanityB[_local_3]);
                if (_local_4.index > -1)
                {
                    _local_4.term = this.profanityB[_local_3];
                    _local_4.code = 2;
                    return (_local_4);
                };
                _local_3++;
            };
            _local_2 = this.r.stripDuplicateVowels(this.cleanStr(_arg_1.toLowerCase()));
            _local_2 = this.r.stripWhiteStrictB(_local_2);
            _local_3 = 0;
            while (_local_3 < this.profanityB.length)
            {
                _local_4.index = _local_2.indexOf(this.profanityB[_local_3]);
                if (_local_4.index > -1)
                {
                    _local_4.term = this.profanityB[_local_3];
                    _local_4.code = 2;
                    return (_local_4);
                };
                _local_3++;
            };
            var _local_5:Array = [];
            var _local_6:* = "";
            var _local_7:int;
            while (_local_7 < _arg_1.length)
            {
                if (legalCharsStrict.indexOf(_arg_1.charAt(_local_7)) > -1)
                {
                    if (((_local_6.length == 0) || (!(_arg_1.charAt(_local_7) == _local_6.charAt((_local_6.length - 1))))))
                    {
                        _local_6 = (_local_6 + _arg_1.charAt(_local_7));
                        _local_5.push(_local_7);
                    };
                };
                _local_7++;
            };
            _local_3 = 0;
            while (_local_3 < this.profanityC.length)
            {
                _local_4.index = _local_6.indexOf(this.profanityC[_local_3]);
                if (_local_4.index > -1)
                {
                    _local_4.code = 3;
                    _local_4.indeces.push(_local_5[_local_4.index]);
                    _local_4.indeces.push(((_local_5[_local_4.index] + this.profanityC[_local_3].length) - 1));
                };
                _local_3++;
            };
            return (_local_4);
        }

        public function submitMsg(msg:String, typ:*, unm:*, isMulti:Boolean=false):*
        {
            var tuo:* = undefined;
            var uName:String;
            var rmId:int;
            var tuoNm:String;
            var parta:* = undefined;
            var partb:String;
            var multiO:Object;
            var strPassword:* = undefined;
            var uoData:* = undefined;
            var modal:* = undefined;
            var modalO:* = undefined;
            var strA:String;
            var ei:int;
            var xtArr:* = undefined;
            var cmd:* = undefined;
            var params:* = undefined;
            var paramStr:* = undefined;
            var s:* = undefined;
            var bAch:* = undefined;
            var uVars:* = undefined;
            var isCellOK:Boolean;
            var cell:* = undefined;
            var avt:* = undefined;
            var guildName:String;
            var strMap:String;
            var m:uint;
            var emStr:* = undefined;
            var index:int;
            var myAvatar:Avatar;
            var profanityResult:Object;
            var iDiff:Number;
            var iHrs:int;
            var iMins:int;
            msg = this.cleanChars(msg);
            var msgOK:Boolean = true;
            var warningModal:Boolean = true;
            var strEmail:String;
            if (Game.loginInfo.strPassword != null)
            {
                strPassword = Game.loginInfo.strPassword.toLowerCase();
                if (msg.toLowerCase().indexOf(strPassword) > -1)
                {
                    msgOK = false;
                };
            };
            if (((!(this.r.world == null)) && (!(this.r.world.myAvatar == null))))
            {
                if (((this.r.world.myAvatar.items == null) || (this.r.world.myAvatar.items.length < 1)))
                {
                    msgOK = false;
                    warningModal = false;
                    this.pushMsg("warning", "Character is still being loaded, please wait a moment.", "SERVER", "", 0);
                };
                if (this.r.world.myAvatar.objData != null)
                {
                    uoData = this.r.world.myAvatar.objData;
                    if (uoData.strEmail != null)
                    {
                        strEmail = uoData.strEmail.toLowerCase();
                    };
                    if (((!(strEmail == null)) && (strEmail.length > 5)))
                    {
                        if (msg.toLowerCase().indexOf(strEmail) > -1)
                        {
                            msgOK = false;
                        };
                    };
                };
            };
            if (((!(msgOK)) && (warningModal)))
            {
                modal = new ModalMC();
                modalO = {};
                modalO.strBody = "Never give your password or email to anyone. Please note that AQWorlds staff will never ask for your password or email. We do not need that information to look up your account.";
                modalO.callback = null;
                modalO.btns = "mono";
                this.r.ui.ModalStack.addChild(modal);
                modal.init(modalO);
                strA = "";
                ei = 0;
                if (strEmail != null)
                {
                    if (msg.indexOf(strEmail) > -1)
                    {
                        ei = 0;
                        while (ei < strEmail.length)
                        {
                            strA = (strA + ((ei == 0) ? strEmail.charAt(0) : "*"));
                            ei = (ei + 1);
                        };
                        msg = msg.split(strEmail).join(strA);
                    };
                };
                ei = 0;
                strA = "";
                if (msg.indexOf(strPassword) > -1)
                {
                    ei = 0;
                    while (ei < strPassword.length)
                    {
                        strA = (strA + ((ei == 0) ? strPassword.charAt(0) : "*"));
                        ei = (ei + 1);
                    };
                    msg = msg.split(strPassword).join(strA);
                };
                this.pushMsg("warning", msg, "SERVER", "", 0);
                this.closeMsgEntry();
                return;
            };
            var i:int;
            var str:* = this.r.stripWhite(msg);
            if (str.length)
            {
                xtArr = [];
                cmd = "";
                if (msg.substr(0, 1) == "/")
                {
                    params = msg.substr(1).split(" ");
                    paramStr = params[0].toLowerCase();
                    switch (paramStr)
                    {
                        case "qv":
                            if (Game.objLogin.iAccess >= 30)
                            {
                                if (isNaN(parseInt(params[1]))) break;
                                this.pushMsg("server", ((("QV " + params[1]) + ": ") + rootClass.world.getQuestValue(parseInt(params[1]))), "SERVER", "", 0);
                            };
                            break;
                        case "debug":
                            if (Game.objLogin.iAccess >= 30)
                            {
                                optionHandler.cmd(rootClass, "@ Debugger");
                            };
                            break;
                        case "captest":
                            if (this.r.world.myAvatar.hasStaffPermission("staff.debug.captest"))
                            {
                                this.r.sfc.sendString(msg.substr((msg.indexOf(" ") + 1)));
                                this.pushMsg("server", ("Sent " + msg.substr((msg.indexOf(" ") + 1))), "SERVER", "", 0);
                            };
                            break;
                        case "multi":
                            msg = ("/" + msg.substr(7));
                            this.submitMsg(msg, typ, unm, true);
                            return;
                        case "reload":
                            cmd = null;
                            if (this.r.world.myAvatar.hasStaffPermission("staff.map.reload"))
                            {
                                this.r.world.reloadCurrentMap();
                            };
                            break;
                        case "cell":
                            cmd = null;
                            if (this.r.world.myAvatar.hasStaffPermission("staff.map.move_cell"))
                            {
                                if (params.length > 1)
                                {
                                    parta = params[1];
                                }
                                else
                                {
                                    parta = "none";
                                };
                                if (params.length > 2)
                                {
                                    partb = params[2];
                                }
                                else
                                {
                                    partb = "none";
                                };
                                isCellOK = false;
                                for each (cell in this.r.world.map.currentScene.labels)
                                {
                                    if (cell.name == parta)
                                    {
                                        isCellOK = true;
                                        break;
                                    };
                                };
                                if (isCellOK)
                                {
                                    this.r.world.moveToCell(parta, partb);
                                }
                                else
                                {
                                    this.r.chatF.pushMsg("warning", (("Frame '" + parta) + "' does not exist."), "SERVER", "", 0);
                                };
                            };
                            break;
                        case "shop":
                            cmd = null;
                            if (this.r.world.myAvatar.hasStaffPermission("staff.shop.open"))
                            {
                                if (params.length > 1)
                                {
                                    parta = int(params[1]);
                                }
                                else
                                {
                                    parta = 1;
                                };
                                this.r.world.sendLoadShopRequest(parta);
                            };
                            break;
                        case "sound":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                if (params[1] == "off")
                                {
                                    this.r.mixer.bSoundOn = false;
                                }
                                else
                                {
                                    if (params[1] == "on")
                                    {
                                        this.r.mixer.bSoundOn = true;
                                    };
                                };
                            };
                            break;
                        case "ignore":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (tuoNm.toLowerCase() != this.r.sfc.myUserName)
                                {
                                    cmd = "cmd";
                                    this.ignore(tuoNm);
                                    msg = ("You are now ignoring user " + tuoNm);
                                    this.pushMsg("server", msg, "SERVER", "", 0);
                                }
                                else
                                {
                                    msg = "You cannot ignore yourself!";
                                    this.pushMsg("warning", msg, "SERVER", "", 0);
                                };
                            };
                            break;
                        case "unignore":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                cmd = "cmd";
                                this.unignore(tuoNm);
                                msg = (("User " + tuoNm) + " is no longer being ignored");
                                this.pushMsg("server", msg, "SERVER", "", 0);
                            };
                            break;
                        case "ignoreclear":
                            cmd = null;
                            ignoreList.data.users = [];
                            this.pushMsg("warning", "Ignore List Cleared!", "SERVER", "", 0);
                            this.r.sfc.sendXtMessage("zm", "cmd", ["ignoreList", "$clearAll"], "str", 1);
                            break;
                        case "report":
                        case "reportlang":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.r.ui.mcPopup.fOpen("Report", {"unm":tuoNm});
                            };
                            break;
                        case "reporthack":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                parta = params.split(":")[0];
                                partb = params.split(":")[1];
                                tuoNm = parta.slice(1).join(" ");
                                cmd = "cmd";
                                xtArr.push("reporthack");
                                xtArr.push(tuoNm);
                                xtArr.push(partb);
                            };
                            break;
                        case "modon":
                        case "modoff":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "getinfo":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(tuoNm);
                            };
                            break;
                        case "size":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                        case "getroomname":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                            };
                            break;
                        case "event":
                            if (params.length > 2)
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                                xtArr.push(params.slice(2).join(" "));
                            };
                            break;
                        case "tfer":
                            if (((((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)) && (!(typeof(params[2]) == "undefined"))) && (params[2].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                                xtArr.push(params[2]);
                            };
                            break;
                        case "guild":
                            this.r.world.showGuildList();
                            break;
                        case "guildInvite":
                        case "gi":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.r.world.guildInvite(tuoNm);
                            };
                            break;
                        case "guildremove":
                        case "gr":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                avt = this.r.world.getAvatarByUserName(tuoNm);
                                if (((this.r.world.myAvatar.objData.guildRank >= 2) || (avt.isMyAvatar)))
                                {
                                    modal = new ModalMC();
                                    modalO = {};
                                    modalO.strBody = (("Do you want to remove " + tuoNm) + " from the guild?");
                                    modalO.callback = this.r.world.guildRemove;
                                    modalO.params = {"userName":tuoNm};
                                    modalO.btns = "dual";
                                    this.r.ui.ModalStack.addChild(modal);
                                    modal.init(modalO);
                                };
                            };
                            break;
                        case "guildPromote":
                        case "gp":
                            cmd = null;
                            if (this.r.world.myAvatar.objData.guildRank >= 2)
                            {
                                if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                                {
                                    tuoNm = params.slice(1).join(" ");
                                    this.r.world.guildPromote(tuoNm);
                                };
                            };
                            break;
                        case "guildDemote":
                        case "gd":
                            cmd = null;
                            if (this.r.world.myAvatar.objData.guildRank >= 2)
                            {
                                if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                                {
                                    tuoNm = params.slice(1).join(" ");
                                    this.r.world.guildDemote(tuoNm);
                                };
                            };
                            break;
                        case "motd":
                            if (msg.length == 5)
                            {
                                if (this.r.world.myAvatar.objData.guild != null)
                                {
                                    if (((!(this.r.world.myAvatar.objData.guild.MOTD == null)) && (!(String(this.r.world.myAvatar.objData.guild.MOTD) == "undefined"))))
                                    {
                                        this.pushMsg("guild", ("Message of the day: " + String(this.r.world.myAvatar.objData.guild.MOTD)), "SERVER", "", 0);
                                    }
                                    else
                                    {
                                        this.pushMsg("guild", "No Message of the day has been set.", "SERVER", "", 0);
                                    };
                                };
                            }
                            else
                            {
                                this.r.world.setGuildMOTD(msg.substr(5));
                            };
                            break;
                        case "gc":
                        case "guildcreate":
                            if (this.r.world.myAvatar.isUpgraded())
                            {
                                if (params[1].length > 0)
                                {
                                    guildName = params[1];
                                    i = 2;
                                    while (i < params.length)
                                    {
                                        guildName = ((guildName + " ") + params[i]);
                                        i = (i + 1);
                                    };
                                    if (guildName.length <= 25)
                                    {
                                        modal = new ModalMC();
                                        modalO = {};
                                        modalO.strBody = (("Do you want to create the guild " + guildName) + "?");
                                        modalO.callback = this.r.world.createGuild;
                                        modalO.params = {"guildName":guildName};
                                        modalO.btns = "dual";
                                        this.r.ui.ModalStack.addChild(modal);
                                        modal.init(modalO);
                                    }
                                    else
                                    {
                                        this.r.chatF.pushMsg("server", "Guild names must be 25 characters or less.", "SERVER", "", 0);
                                    };
                                }
                                else
                                {
                                    this.r.chatF.pushMsg("server", "Please specify a name for your guild.", "SERVER", "", 0);
                                };
                            }
                            else
                            {
                                this.r.chatF.pushMsg("server", "Only members may create guilds.", "SERVER", "", 0);
                            };
                            break;
                        case "renameGuild":
                        case "rg":
                            if (this.r.world.myAvatar.objData.guildRank == 3)
                            {
                                if (this.r.world.myAvatar.objData.intCoins >= 1000)
                                {
                                    if (params[1].length > 0)
                                    {
                                        guildName = params[1];
                                        i = 2;
                                        while (i < params.length)
                                        {
                                            guildName = ((String(guildName) + " ") + String(params[i]));
                                            i = (i + 1);
                                        };
                                        if (guildName.length <= 25)
                                        {
                                            modal = new ModalMC();
                                            modalO = {};
                                            modalO.strBody = (("Do you want to rename the guild to " + guildName) + "? This will cost 1000 ACs.");
                                            modalO.callback = this.r.world.renameGuild;
                                            modalO.params = {"guildName":guildName};
                                            modalO.btns = "dual";
                                            this.r.ui.ModalStack.addChild(modal);
                                            modal.init(modalO);
                                        }
                                        else
                                        {
                                            this.r.chatF.pushMsg("server", "Guild names must be 25 characters or less.", "SERVER", "", 0);
                                        };
                                    }
                                    else
                                    {
                                        this.r.chatF.pushMsg("server", "Please specify a name for your guild.", "SERVER", "", 0);
                                    };
                                }
                                else
                                {
                                    this.r.chatF.pushMsg("server", "You do not have enough ACs.", "SERVER", "", 0);
                                };
                            };
                            break;
                        case "addquest":
                        case "removequest":
                        case "forcestart":
                        case "forcestop":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                try
                                {
                                    this.r.sfc.sendXtMessage("zm", "dynamic", [paramStr, params[1], params[2]], "str", 1);
                                }
                                catch(e)
                                {
                                    r.sfc.sendXtMessage("zm", "dynamic", [paramStr, params[1]], "str", 1);
                                };
                            };
                            break;
                        case "guildreset":
                            this.r.sfc.sendXtMessage("zm", "guild", ["guildreset"], "str", 1);
                            break;
                        case "yuki":
                            rmId = chn.cur.rid;
                            cmd = "message";
                            msg = this.cleanStr(msg, false, true);
                            xtArr.push(msg.substring((msg.indexOf("//yuki ") + 6), msg.length));
                            xtArr.push(chn.cur.str);
                            xtArr.push("yuki");
                            break;
                        case "ginv":
                            cmd = null;
                            s = String(params[1]);
                            i = 2;
                            while (i < params.length)
                            {
                                s = ((s + " ") + String(params[i]));
                                i = (i + 1);
                            };
                            this.r.sfc.sendXtMessage("zm", "guild", ["gi", s], "str", 1);
                            break;
                        case "invite":
                        case "pi":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (((!(this.r.world.isPartyFull())) && (!(this.r.world.isPartyMember(tuoNm)))))
                                {
                                    this.r.world.partyInvite(tuoNm);
                                };
                            };
                            break;
                        case "ps":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.r.world.partySummon(tuoNm);
                            };
                            break;
                        case "pk":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.r.world.partyKick(tuoNm);
                            };
                            break;
                        case "duel":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.r.world.sendDuelInvite(tuoNm);
                            };
                            break;
                        case "friends":
                            cmd = null;
                            this.r.world.showFriendsList();
                            break;
                        case "friend":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (tuoNm.toLowerCase() != this.r.sfc.myUserName)
                                {
                                    this.r.world.requestFriend(tuoNm);
                                };
                            };
                            break;
                        case "modban":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                tuoNm = params.slice(1).join(" ");
                                xtArr.push(params[0]);
                                xtArr.push(tuoNm);
                                xtArr.push(24);
                            };
                            break;
                        case "join":
                            if (((((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)) && (!(this.r.world.uoTree[this.r.sfc.myUserName].intState == 0))) && (this.r.world.coolDown("tfer"))))
                            {
                                this.r.world.returnInfo = null;
                                cmd = "cmd";
                                uName = this.r.sfc.myUserName;
                                strMap = params[1];
                                if (params.length > 2)
                                {
                                    m = 2;
                                    while (m < params.length)
                                    {
                                        strMap = ((strMap + " ") + params[m]);
                                        m++;
                                    };
                                };
                                xtArr.push("tfer");
                                xtArr.push(this.r.sfc.myUserName);
                                xtArr.push(strMap);
                            };
                            break;
                        case "roomid":
                            cmd = "cmd";
                            xtArr.push("roomID");
                            xtArr.push(this.r.sfc.myUserName);
                            xtArr.push(params[1]);
                            break;
                        case "house":
                            cmd = null;
                            if (params[1] == null)
                            {
                                tuoNm = this.r.sfc.myUserName;
                            }
                            else
                            {
                                tuoNm = params.slice(1).join(" ");
                            };
                            this.r.world.gotoHouse(tuoNm);
                            break;
                        case "kick":
                        case "ipkick":
                        case "ipunmute":
                        case "unmute":
                        case "freeze":
                        case "unfreeze":
                        case "watch":
                        case "unwatch":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                tuoNm = params.slice(1).join(" ");
                                xtArr.push(params[0]);
                                xtArr.push(tuoNm);
                            };
                            break;
                        case "mute":
                        case "ban":
                        case "ipmute":
                            if ((((this.r.world.myAvatar.isStaff()) && (!(typeof(params[1]) == "undefined"))) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                tuoNm = params.slice(2).join(" ");
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                                xtArr.push(tuoNm);
                            };
                            break;
                        case "goto":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = null;
                                this.r.world._SafeStr_1(params.slice(1).join(" "));
                            };
                            break;
                        case "pull":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = null;
                                this.r.world.pull(params.slice(1).join(" "));
                            };
                            break;
                        case "clear":
                        case "bonus":
                        case "boost":
                            if (params.length > 1)
                            {
                                cmd = "cmd";
                                i = 0;
                                while (i < params.length)
                                {
                                    xtArr.push(params[i]);
                                    i = (i + 1);
                                };
                            };
                            break;
                        case "frostreset":
                            cmd = "cmd";
                            xtArr.push("frostreset");
                            break;
                        case "queue":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "killmap":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                            };
                            break;
                        case "item":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                                xtArr.push(params[2]);
                            };
                            break;
                        case "combat":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            xtArr.push(params[1]);
                            break;
                        case "addrep":
                        case "addxp":
                        case "addv":
                        case "hp":
                        case "level":
                        case "getevents":
                        case "getevent":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                xtArr.push(params[1]);
                            };
                            break;
                        case "datadump":
                        case "monitor":
                        case "resetevents":
                        case "resetlogins":
                        case "resetgrove":
                        case "resettimes":
                        case "getlogins":
                        case "gettimes":
                        case "clock":
                        case "whitelist":
                            cmd = "cmd";
                            i = 0;
                            while (i < params.length)
                            {
                                xtArr.push(params[i]);
                                i = (i + 1);
                            };
                            break;
                        case "getbreakdown":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "adminyell":
                        case "iay":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = "cmd";
                                xtArr.push(params[0]);
                                msg = params.slice(1).join(" ");
                                msg = this.cleanStr(msg, false, true);
                                xtArr.push(msg);
                            };
                            break;
                        case "iteratortest":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "fps":
                            this.r.world.toggleFPS();
                            break;
                        case "mod":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "pmoff":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            xtArr.push(msg.substr(7));
                            break;
                        case "pmon":
                        case "partyon":
                        case "partyoff":
                        case "chaton":
                        case "chatoff":
                        case "friendon":
                        case "friendoff":
                        case "waron":
                        case "waroff":
                        case "kickall":
                        case "restart":
                        case "restartnow":
                        case "shutdown":
                        case "shutdownnow":
                        case "empty":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            break;
                        case "roll":
                            cmd = "util";
                            xtArr.push(params[0]);
                            break;
                        case "geta":
                            if (((this.r.world.myAvatar.isStaff()) && (params.length == 3)))
                            {
                                this.pushMsg("warning", ((((("geta " + params[1]) + ",") + params[2]) + ": ") + this.r.world.getAchievement(params[1], params[2])), "SERVER", "", 0);
                            };
                            break;
                        case "seta":
                            if (((this.r.world.myAvatar.isStaff()) && (params.length == 4)))
                            {
                                this.r.world.setAchievement(params[1], params[2], params[3]);
                            };
                            break;
                        case "queststring":
                            if (this.r.world.myAvatar.isStaff())
                            {
                                this.r.world.loadQuestStringData();
                                cmd = "cmd";
                                i = 0;
                                while (i < params.length)
                                {
                                    xtArr.push(params[i]);
                                    i = (i + 1);
                                };
                            };
                            break;
                        case "e":
                        case "me":
                        case "em":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                emStr = params.slice(1).join(" ");
                                emStr = this.cleanStr(emStr, false, true);
                                trace(("[Chat2] em send: " + emStr));
                                if (emStr.length > 0)
                                {
                                    rmId = chn.cur.rid;
                                    cmd = "em";
                                    xtArr.push(emStr);
                                    xtArr.push(chn.event.str);
                                };
                            };
                            break;
                        case "who":
                            cmd = "cmd";
                            xtArr.push(params[0]);
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                xtArr.push(params.splice(1).join(" "));
                            };
                            break;
                        case "afk":
                            cmd = null;
                            this.r.world.afkToggle();
                            break;
                        case "rest":
                            this.r.world.rest();
                            break;
                        case "repairavatars":
                            cmd = null;
                            this.r.world.repairAvatars();
                            break;
                        case "samba":
                            bAch = this.r.world.getAchievement("ia0", 11);
                            if (!bAch)
                            {
                                this.pushMsg("warning", "You must learn this dance from Samba in Bloodtusk Ravine.", "SERVER", "", 0);
                                break;
                            };
                            if (!this.r.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "danceweapon":
                            if (!this.r.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "useweapon":
                            if (!this.r.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "powerup":
                        case "kneel":
                        case "jumpcheer":
                        case "salute2":
                        case "cry2":
                        case "spar":
                        case "stepdance":
                        case "headbang":
                        case "dazed":
                            if (!this.r.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "dance":
                        case "laugh":
                        case "lol":
                        case "point":
                        case "use":
                        case "fart":
                        case "backflip":
                        case "sleep":
                        case "jump":
                        case "punt":
                        case "dance2":
                        case "swordplay":
                        case "feign":
                        case "wave":
                        case "bow":
                        case "cry":
                        case "unsheath":
                        case "cheer":
                        case "stern":
                        case "salute":
                        case "airguitar":
                        case "facepalm":
                            uVars = {};
                            cmd = (uVars.typ = "emotea");
                            uVars.strEmote = paramStr;
                            if (uVars.strEmote == "lol")
                            {
                                uVars.strEmote = "laugh";
                            };
                            uVars.strChar = params[1];
                            break;
                        default:
                            if (((unm == "iterator") || (this.r.world.myAvatar.isStaff())))
                            {
                                cmd = "cmd";
                                index = 0;
                                while (index < params.length)
                                {
                                    xtArr.push(params[index]);
                                    index = (index + 1);
                                };
                            };
                    };
                    if (!this.r.serialCmdMode)
                    {
                        if (this.cmdHistory.indexOf(msg) == -1)
                        {
                            this.cmdHistory.push(msg);
                            if (this.cmdHistory.length > 10)
                            {
                                this.cmdHistory.shift();
                            };
                            this.rebuildHistory();
                        };
                    };
                }
                else
                {
                    if (typ != "whisper")
                    {
                        rmId = chn.cur.rid;
                        cmd = "message";
                        msg = this.cleanStr(msg, false, true);
                        xtArr.push(msg);
                        xtArr.push(chn.cur.str);
                    }
                    else
                    {
                        rmId = 1;
                        cmd = "whisper";
                        msg = this.cleanStr(msg, false, true);
                        xtArr.push(msg);
                        xtArr.push(unm);
                    };
                };
                if (cmd == "emotea")
                {
                    this.r.world.myAvatar.pMC.mcChar.gotoAndPlay(this.r.strToProperCase(uVars.strEmote));
                    this.r.sfc.sendXtMessage("zm", cmd, [uVars.strEmote], "str", 1);
                }
                else
                {
                    if (((cmd == "mod") || (cmd == "cmd")))
                    {
                        if (xtArr.length)
                        {
                            this.r.sfc.sendXtMessage("zm", cmd, xtArr, "str", 1);
                        };
                    }
                    else
                    {
                        if (cmd != "simple")
                        {
                            if (!((cmd == null) || (xtArr.length < 1)))
                            {
                                if (!this.r.serialCmdMode)
                                {
                                    this.r.world.afkPostpone();
                                    myAvatar = this.r.world.myAvatar;
                                    profanityResult = {};
                                    profanityResult = this.nuProfanityCheck(this.cleanStr(xtArr[0]));
                                    if (this.iChat == 0)
                                    {
                                        this.pushMsg("warning", "This server only allows canned chat.", "SERVER", "", 0);
                                    }
                                    else
                                    {
                                        if (((((this.iChat == 1) && (!(this.r.world.myAvatar.hasUpgraded()))) && (!(this.r.world.myAvatar.isVerified()))) && (!(this.r.world.myAvatar.isStaff()))))
                                        {
                                            this.pushMsg("warning", "Chat is a members-only feature at this time.", "SERVER", "", 0);
                                        }
                                        else
                                        {
                                            if (((((!(this.r.world.myAvatar.hasUpgraded())) && (!(this.r.world.myAvatar.isVerified()))) && (!(this.r.world.myAvatar.isStaff()))) && (!(this.r.world.myAvatar.isEmailVerified()))))
                                            {
                                                if (int(this.r.world.myAvatar.objData.iAge) < 13)
                                                {
                                                    this.pushMsg("warning", "Upgrade is required to chat in this server.", "SERVER", "", 0);
                                                }
                                                else
                                                {
                                                    this.pushMsg("warning", "Confirm your email at https://account.aq.com/ to protect your account and enable chat.", "SERVER", "", 0);
                                                };
                                            }
                                            else
                                            {
                                                if (myAvatar.objData.bPermaMute == 1)
                                                {
                                                    this.pushMsg("warning", "You are mute! Chat privileges have been permanently revoked.", "SERVER", "", 0);
                                                }
                                                else
                                                {
                                                    if (((!(myAvatar.objData.dMutedTill == null)) && (myAvatar.objData.dMutedTill.getTime() > this.r.date_server.getTime())))
                                                    {
                                                        iDiff = ((myAvatar.objData.dMutedTill.getTime() - this.r.date_server.getTime()) / 1000);
                                                        iHrs = int((iDiff / (60 * 60)));
                                                        iMins = int(((iDiff - ((iHrs * 60) * 60)) / 60));
                                                        this.pushMsg("warning", (((("You are mute! Chat privileges have been revoked for next " + iHrs) + " h ") + iMins) + " m!"), "SERVER", "", 0);
                                                    }
                                                    else
                                                    {
                                                        if (this.isUnsendable(msg))
                                                        {
                                                            this.pushMsg("warning", "Please do not send messages that may contain private information, such as an email address.", "SERVER", "", 0);
                                                        }
                                                        else
                                                        {
                                                            if (xtArr[0].length > 0)
                                                            {
                                                                if (((profanityResult.code) && (rootClass.uoPref.bProf)))
                                                                {
                                                                    xtArr[0] = this.maskStringBetween(xtArr[0], profanityResult.indeces);
                                                                };
                                                                if (!rootClass.uoPref.bProf)
                                                                {
                                                                    profanityResult = this.nuProfanityCheck(this.cleanStr(xtArr[0]), true);
                                                                    if (profanityResult.code)
                                                                    {
                                                                        xtArr[0] = this.maskStringBetween(xtArr[0], profanityResult.indeces);
                                                                    };
                                                                };
                                                                xtArr[0] = this.forceRemove(xtArr[0]);
                                                                this.r.sfc.sendXtMessage("zm", cmd, xtArr, "str", rmId);
                                                                if (((cmd == "whisper") && (!(pmMode == 2))))
                                                                {
                                                                    this.formatMsgEntry("");
                                                                    this.updateMsgEntry();
                                                                };
                                                            };
                                                        };
                                                    };
                                                };
                                            };
                                        };
                                    };
                                }
                                else
                                {
                                    this.r.sfc.sendXtMessage("zm", cmd, xtArr, "str", rmId);
                                };
                            };
                        };
                    };
                };
            };
            if (!this.r.serialCmdMode)
            {
                this.closeMsgEntry();
            };
        }

        override public function isIgnored(_arg_1:String):Boolean
        {
            return (ignoreList.data.users.indexOf(_arg_1.toLowerCase()) >= 0);
        }

        public function ignore(strName:String):void
        {
            var mc:* = undefined;
            if (ignoreList.data.users.indexOf(strName.toLowerCase()) == -1)
            {
                ignoreList.data.users.push(strName.toLowerCase());
                try
                {
                    ignoreList.flush();
                }
                catch(e:Error)
                {
                    trace(("[Chat] ERR ignore: ignoreList flush: " + e.message));
                };
                mc = rootClass.world.getAvatarByUserName(strName.toLowerCase());
                if (mc != null)
                {
                    mc.pMC.ignore.visible = true;
                };
                rootClass.sfc.sendXtMessage("zm", "cmd", ["ignoreList", ignoreList.data.users], "str", 1);
            };
            try
            {
                if (rootClass.ui.mcOFrame.fData.typ == "userListIgnore")
                {
                    rootClass.ui.mcOFrame.update();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function unignore(strName:String):void
        {
            var uind:* = ignoreList.data.users.indexOf(strName.toLowerCase());
            while (uind > -1)
            {
                ignoreList.data.users.splice(uind, 1);
                uind = ignoreList.data.users.indexOf(strName.toLowerCase());
            };
            try
            {
                ignoreList.flush();
            }
            catch(e:Error)
            {
                trace(("[Chat] ERR unignore: ignoreList flush: " + e.message));
            };
            var mc:* = rootClass.world.getAvatarByUserName(strName.toLowerCase());
            if (mc != null)
            {
                mc.pMC.ignore.visible = false;
            };
            rootClass.sfc.sendXtMessage("zm", "cmd", ["ignoreList", ignoreList.data.users], "str", 1);
            try
            {
                if (rootClass.ui.mcOFrame.fData.typ == "userListIgnore")
                {
                    rootClass.ui.mcOFrame.update();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function muteMe(_arg_1:int):void
        {
            var _local_2:Date = new Date();
            mute.ts = Number(_local_2.getTime());
            mute.cd = _arg_1;
            mute.timer.delay = _arg_1;
            mute.timer.start();
            this.pushMsg("warning", "You have been muted! Chat privileges are temporarily revoked.", "SERVER", "", 0);
        }

        override public function unmuteMe(_arg_1:Event=null):void
        {
            mute.ts = 0;
            mute.cd = 0;
            mute.timer.reset();
            this.pushMsg("server", "You have been unmuted.  Chat privileges are restored.", "SERVER", "", 0);
        }

        public function amIMute():Boolean
        {
            var _local_2:Date;
            var _local_3:Number;
            var _local_1:Boolean;
            if (mute.ts > 0)
            {
                _local_2 = new Date();
                _local_3 = _local_2.getTime();
                if ((_local_3 - mute.ts) >= mute.cd)
                {
                    mute.ts = 0;
                    mute.cd = 0;
                }
                else
                {
                    _local_1 = true;
                };
            };
            return (_local_1);
        }

        public function cleanChars(_arg_1:String):String
        {
            _arg_1 = _arg_1.replace(regExpMod, "");
            var _local_2:int;
            while (_local_2 < _arg_1.length)
            {
                if (legalChars.indexOf(_arg_1.charAt(_local_2)) < 0)
                {
                    _arg_1 = _arg_1.replace(_arg_1.charAt(_local_2), "?");
                };
                _local_2++;
            };
            return (_arg_1);
        }

        public function strContains(_arg_1:String, _arg_2:Array):Boolean
        {
            var _local_3:int;
            while (_local_3 < _arg_2.length)
            {
                if (_arg_1.indexOf(_arg_2[_local_3]) > -1)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function cleanStr(_arg_1:String, _arg_2:Boolean=true, _arg_3:Boolean=false, _arg_4:Boolean=false):*
        {
            _arg_1 = _arg_1.split("&#").join("");
            if (!_arg_4)
            {
                _arg_1 = _arg_1.split("#038:").join("");
            }
            else
            {
                _arg_1 = _arg_1.split("#038:#").join("");
            };
            if (_arg_3)
            {
                _arg_1 = this.removeHTML(_arg_1);
            };
            if (_arg_1.indexOf("%") > -1)
            {
                _arg_1 = _arg_1.split("%").join("#037:");
            };
            if (((_arg_2) && (_arg_1.indexOf("#037:") > -1)))
            {
                _arg_1 = _arg_1.split("#037:").join("%");
            };
            if (_arg_1.indexOf("&") > -1)
            {
                _arg_1 = _arg_1.split("&").join("#038:");
            };
            if (((_arg_2) && (_arg_1.indexOf("#038:") > -1)))
            {
                _arg_1 = _arg_1.split("#038:").join("&");
            };
            if (_arg_1.indexOf("<") > -1)
            {
                _arg_1 = _arg_1.split("<").join("#060:");
            };
            if (((_arg_2) && (_arg_1.indexOf("#060:") > -1)))
            {
                _arg_1 = _arg_1.split("#060:").join("<");
            };
            if (_arg_1.indexOf(">") > -1)
            {
                _arg_1 = _arg_1.split(">").join("#062:");
            };
            if (((_arg_2) && (_arg_1.indexOf("#062:") > -1)))
            {
                _arg_1 = _arg_1.split("#062:").join(">");
            };
            if (_arg_2)
            {
                _arg_1 = this.removeHTML(_arg_1);
            };
            return (_arg_1);
        }

        private function removeHTML(_arg_1:String):String
        {
            var _local_5:int;
            var _local_6:String;
            var _local_2:String = _arg_1.toLowerCase();
            var _local_3:String = ("" + _arg_1);
            var _local_4:Array = ["&nbsp;", "<br>"];
            for each (_local_6 in _local_4)
            {
                while (_local_2.indexOf(_local_6) > -1)
                {
                    _local_5 = _local_2.indexOf(_local_6);
                    _local_2 = ((_local_2.substr(0, _local_5) + " ") + _local_2.substr((_local_5 + _local_6.length), _local_2.length));
                    _local_3 = ((_local_3.substr(0, _local_5) + " ") + _local_3.substr((_local_5 + _local_6.length), _local_3.length));
                };
            };
            return (_local_3);
        }

        public function isUnsendable(_arg_1:String):Boolean
        {
            var _local_2:* = 0;
            while (_local_2 < unsendable.length)
            {
                if (_arg_1.toLowerCase().indexOf(unsendable[_local_2]) > -1)
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        private function getRoomType(_arg_1:*):*
        {
            if (_arg_1.indexOf("trade") > -1)
            {
                return ("trade");
            };
            if (_arg_1.indexOf("party") > -1)
            {
                return ("party");
            };
            return ("zone");
        }

        public function modWhisperCheck(_arg_1:String):int
        {
            var _local_3:String;
            var _local_2:String = rootClass.stripWhiteStrict(this.removeHTML(_arg_1.toLowerCase()));
            for each (_local_3 in modWhisperCheckList)
            {
                if (_local_2.indexOf(_local_3) > -1)
                {
                    return (1);
                };
            };
            return (0);
        }

        public function isChannel(_arg_1:String):Boolean
        {
            var _local_2:*;
            for (_local_2 in chn)
            {
                if (_local_2.toLowerCase() == _arg_1.toLowerCase())
                {
                    return (true);
                };
            };
            return (false);
        }

        public function formatMsgEntry(_arg_1:*):*
        {
            this.mci.ncText.setSelection(0, 0);
            if (chn.cur != chn.whisper)
            {
                if (chn.cur == chn.zone)
                {
                    this.mci.ncPrefix.text = "Chat:";
                }
                else
                {
                    this.mci.ncPrefix.text = (chn.cur.tag + ": ");
                };
            }
            else
            {
                if (((typeof(_arg_1) == "undefined") || (_arg_1 == "")))
                {
                    this.mci.ncPrefix.text = "Chat:";
                }
                else
                {
                    pmNm = _arg_1;
                    this.mci.ncPrefix.text = (("To " + _arg_1) + ":");
                };
            };
        }

        public function updateMsgEntry():*
        {
            this.mci.ncPrefix.width = (this.mci.ncPrefix.textWidth + 1);
            this.mci.ncText.x = ((this.mci.ncPrefix.x + this.mci.ncPrefix.textWidth) + ((this.mci.ncPrefix.text.length) ? 1 : 0));
            this.mci.ncText.width = ((this.mci.bsend.x - this.mci.ncText.x) - 3);
        }

        internal function openPMsg(_arg_1:*):*
        {
            pmNm = _arg_1;
            chn.cur = chn.whisper;
            this.openMsgEntry();
        }

        internal function openMsgEntry():*
        {
            pmI = 0;
            myMsgsI = 0;
            rootClass.stage.focus = null;
            rootClass.stage.focus = this.mci.ncText;
            this.formatMsgEntry(pmNm);
            this.updateMsgEntry();
        }

        internal function closeMsgEntry():*
        {
            this.mci.ncText.text = "";
            if (pmMode != 2)
            {
                chn.cur = chn.lastPublic;
            };
            rootClass.stage.focus = null;
        }

        private function checkMsgType(_arg_1:Event):*
        {
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_2:* = this.mci.ncText.text;
            var _local_3:* = _local_2.split(" ");
            if (_local_3.length > 1)
            {
                _local_4 = _local_3[0];
                _local_5 = "";
                if (_local_4.charAt(0) == "/")
                {
                    switch (_local_4.substr(1))
                    {
                        case "1":
                        case "s":
                        case "say":
                            if (chn.zone.act)
                            {
                                chn.cur = chn.zone;
                                chn.lastPublic = chn.zone;
                                this.mci.ncText.text = this.mci.ncText.text.substr((_local_4.substr(1).length + 2));
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "2":
                            if (chn.trade.act)
                            {
                                chn.cur = chn.trade;
                                chn.lastPublic = chn.trade;
                                this.mci.ncText.text = this.mci.ncText.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "p":
                            if (chn.party.act)
                            {
                                chn.cur = chn.party;
                                chn.lastPublic = chn.party;
                                this.mci.ncText.text = this.mci.ncText.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "r":
                            if (pmSourceA.length)
                            {
                                pmMode = 1;
                                chn.cur = chn.whisper;
                                this.mci.ncText.text = this.mci.ncText.text.substr(3);
                                this.formatMsgEntry(pmSourceA[0]);
                                this.updateMsgEntry();
                            };
                            break;
                        case "tell":
                        case "w":
                            if (_local_3.length > 2)
                            {
                                pmMode = 1;
                                chn.cur = chn.whisper;
                                this.mci.ncText.text = this.mci.ncText.text.substr(((_local_3[0].length + _local_3[1].length) + 1));
                                this.formatMsgEntry(_local_3[1]);
                                this.updateMsgEntry();
                            };
                            break;
                        case "c":
                            pmMode = 2;
                            chn.cur = chn.whisper;
                            this.mci.ncText.text = this.mci.ncText.text.substr(((_local_3[0].length + _local_3[1].length) + 1));
                            this.formatMsgEntry(pmSourceA[0]);
                            this.updateMsgEntry();
                            break;
                        case "g":
                            if (chn.guild.act)
                            {
                                chn.cur = chn.guild;
                                chn.lastPublic = chn.guild;
                                this.mci.ncText.text = this.mci.ncText.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                    };
                };
                if (_local_4.charAt(0) == ">")
                {
                    if (pmSourceA.length)
                    {
                        pmMode = 1;
                        chn.cur = chn.whisper;
                        this.mci.ncText.text = this.mci.ncText.text.substr(2);
                        this.formatMsgEntry(pmSourceA[0]);
                        this.updateMsgEntry();
                    };
                };
                _local_6 = [];
                if (((_local_2.indexOf(" > ") > 1) && ((_local_2.indexOf("<") == -1) || (_local_2.indexOf(" > ") < _local_2.indexOf("<")))))
                {
                    _local_7 = _local_2.split(">");
                    while (_local_7[0].charAt((_local_7[0].length - 1)) == " ")
                    {
                        _local_7[0] = _local_7[0].substr(0, (_local_7[0].length - 1));
                    };
                    pmMode = 1;
                    chn.cur = chn.whisper;
                    this.mci.ncText.text = _local_7[1];
                    this.formatMsgEntry(_local_7[0]);
                    this.updateMsgEntry();
                };
            };
        }


    }
}//package 

// _SafeStr_1 = "goto" (String#5678)


