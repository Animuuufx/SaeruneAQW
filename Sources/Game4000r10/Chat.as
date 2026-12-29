// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Chat

package 
{
    import flash.display.MovieClip;
    import flash.net.SharedObject;
    import __AS3__.vec.Vector;
    import flash.utils.Timer;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.filters.BevelFilter;
    import flash.geom.Point;
    import flash.events.TimerEvent;
    import flash.events.TextEvent;
    import flash.events.FocusEvent;
    import flash.display.InteractiveObject;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.text.TextField;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import flash.filters.*;
    import liteAssets.handlers.*;

    public class Chat 
    {

        private static const TOUCH_STEP:Number = 18;

        public var rootClass:*;
        public var iChat:int = 0;
        internal var pmMode:* = 0;
        private var chatArray:Array = [];
        private var t1Arr:* = [];
        private var t2Arr:* = [];
        private var tl:MovieClip;
        private var silentMute:* = 0;
        private var lineLimit:int = 100;
        private var mci:MovieClip;
        public var pmSourceA:* = [];
        public var pmI:int = 0;
        public var pmNm:String = "";
        public var ignoreList:SharedObject = SharedObject.getLocal("ignoreList", "/");
        public var mute:* = {
            "ts":0,
            "cd":0,
            "timer":new Timer(0, 1)
        };
        public var myMsgs:* = [];
        public var myMsgsI:int = 0;
        public var chn:* = new Object();
        public var emailWarning:String = "WARNING: Never give your email or password to anyone else. Official Saerune roles are identified by their configured rank label. Never share your password.";
        public var legalChars:String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789~!@#$%^&*_+-=:\"?,./;'\\|<>() ";
        private var _regexCache:Object = {};
        public var legalCharsStrict:String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        public var markChars:* = "~!@#$%^&*()_+-=:\"<>?,.;'\\";
        public var strictComparisonChars:* = "~!@#$%^&*()_+-=:\"<>?,.;'\\ÇüéâäåçêëèïîìÄÅæÆôöòûùÿ֣¥áíóúñ?£ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝß";
        public var strictComparisonCharsB:* = "~!#%^&()_+-=:\"<>?,.;'\\ÇüéâäåçêëèïîìÄÅæÆôöòûùÿ֣¥áíóúñ?£ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝß";
        public var illegalStrings:* = ["&#", "www", "http", "https", "ftp", ".com", ".c0m", ".net", ".org", ".de", ".ru", ".sg", ".ph", ".tk", "dotcom", "freegold", "freecoins", "freeadventurecoins", "freelevels", "freeitems", "freeupgrades", "gmail", "yahoo", "hotmail", "aol", "formfacil", "email", "password"];
        public var modWhisperCheckList:Array = ["trade", "free", "acs", "member", "pass", "login", "user", "imamod", "iamamod", "i'mamod", "account"];
        public var regExpA:RegExp = /(a{2,})/gi;
        public var regExpE:RegExp = /(e{2,})/gi;
        public var regExpI:RegExp = /(i{2,})/gi;
        public var regExpO:RegExp = /(o{2,})/gi;
        public var regExpU:RegExp = /(u{2,})/gi;
        public var regExpSPACE:RegExp = /(\s{2,})/gi;
        internal var regExpMod:RegExp = /(\(|<)mod(era(t|d)or)?(>|\))/gi;
        public var regExpURL:RegExp = new RegExp("\\bhttps://[-A-Za-z0-9+&@#/%?=~_|!:,.;]*[-A-Za-z0-9+&@#/%=~_|]", "gi");
        public var unsendable:* = ["@"];
        private var whichField:* = 0;
        private var msgFields:* = ["t1:", "t2:say,zone,trade,moderator"];
        private var drawnA:Array = [];
        private var lineMC:Object = {};
        private var t1Ts:Boolean = false;
        private var tfHeight:int = 126;
        private var t1Shorty:int = -137;
        private var t1Tally:int = -378;
        private var tfdH:int = Math.abs((t1Tally - t1Shorty));
        public var panelIndex:int = 0;
        private var msgID:int = 0;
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
        private var mcCannedChat:MovieClip;
        public var t:Timer = new Timer(500, 1);
        public var windowTimer:Timer = new Timer(60000, 1);
        private var touch:TouchScroll;
        private var touchHit:Sprite;
        private var chatPos:Number = 0;
        public var regExpMultiG:RegExp = /(gg{2,})/gi;
        internal var regexEscapes:String = "[]{}()*+?|^$.\\";

        public function Chat()
        {
            this.chn.cur = {};
            this.chn.lastPublic = {};
            this.chn.xt = "zm";
            this.chn.zone = {};
            this.chn.trade = {};
            this.chn.moderator = {};
            this.chn.warning = {};
            this.chn.server = {};
            this.chn.event = {};
            this.chn.whisper = {};
            this.chn.party = {};
            this.chn.guild = {};
            this.chn.wheel = {};
            this.chn.zone.col = "9CCAFD";
            this.chn.trade.col = "D2FD94";
            this.chn.moderator.col = "FFCC33";
            this.chn.warning.col = "A80000";
            this.chn.server.col = "00FFFF";
            this.chn.event.col = "00FF00";
            this.chn.whisper.col = "FF00FF";
            this.chn.party.col = "00CCFF";
            this.chn.guild.col = "99FF00";
            this.chn.wheel.col = "FFCC33";
            this.chn.zone.str = "zone";
            this.chn.trade.str = "trade";
            this.chn.moderator.str = "moderator";
            this.chn.warning.str = "warning";
            this.chn.server.str = "server";
            this.chn.event.str = "event";
            this.chn.whisper.str = "whisper";
            this.chn.party.str = "party";
            this.chn.guild.str = "guild";
            this.chn.wheel.str = "wheel";
            this.chn.zone.typ = "message";
            this.chn.trade.typ = "message";
            this.chn.moderator.typ = "whisper";
            this.chn.warning.typ = "server";
            this.chn.server.typ = "server";
            this.chn.event.typ = "event";
            this.chn.whisper.typ = "whisper";
            this.chn.party.typ = "message";
            this.chn.guild.typ = "message";
            this.chn.wheel.typ = "whisper";
            this.chn.zone.tag = "";
            this.chn.trade.tag = "";
            this.chn.moderator.tag = "";
            this.chn.warning.tag = "";
            this.chn.server.tag = "";
            this.chn.whisper.tag = "Whisper";
            this.chn.event.tag = "";
            this.chn.party.tag = "Party";
            this.chn.guild.tag = "Guild";
            this.chn.wheel.tag = "Wheel of Doom";
            this.chn.zone.rid = 0;
            this.chn.trade.rid = 0;
            this.chn.moderator.rid = 0;
            this.chn.warning.rid = 0;
            this.chn.server.rid = 0;
            this.chn.event.rid = 0;
            this.chn.whisper.rid = 0;
            this.chn.party.rid = 32123;
            this.chn.guild.rid = 0;
            this.chn.wheel.rid = 0;
            this.chn.zone.act = 1;
            this.chn.trade.act = 0;
            this.chn.moderator.act = 1;
            this.chn.warning.act = 1;
            this.chn.server.act = 1;
            this.chn.event.act = 1;
            this.chn.whisper.act = 1;
            this.chn.party.act = 0;
            this.chn.guild.act = 0;
            this.chn.wheel.act = 1;
            this.chn.cur = this.chn.zone;
            this.chn.lastPublic = this.chn.cur;
            if (this.ignoreList.data.users == undefined)
            {
                this.ignoreList.data.users = [];
            };
        }

        private function initProfanity():void
        {
            var _local_4:String;
            var _local_1:Array = new Array("butt", "pron", "rape", "tits", "shi t", "shi t");
            var _local_2:Array = new Array("as5", "a5s", "a$$", "a5$", "a$5", "as$", "fck", "fkc", "fvk", "fuck", "fvck", "fukk", "fvkk", "sh!t", "sh|t", "sh1t", "shiz");
            var _local_3:int;
            while (_local_3 < this.profanityA.length)
            {
                _local_4 = this.rootClass.stripWhiteStrict(this.profanityA[_local_3]);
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

        internal function init():*
        {
            this.mci = this.rootClass.ui.mcInterface;
            this.chatArray = [];
            this.t1Arr = [];
            this.clearLines();
            this.msgID = 0;
            this.panelIndex = 0;
            this.tfHeight = 126;
            this.t1Shorty = -137;
            this.t1Tally = -378;
            this.tfdH = Math.abs((this.t1Tally - this.t1Shorty));
            this.initProfanity();
            this.mute.timer.addEventListener(TimerEvent.TIMER, this.unmuteMe, false, 0, true);
            if (this.mcCannedChat == null)
            {
                this.mcCannedChat = this.initCannedChat(this.xmlCannedOptions.children());
            };
            this.mci.tt.mouseEnabled = false;
            this.tl = (this.mci.textLine as MovieClip);
            this.tl.ti.htmlText = "";
            this.tl.ti.autoSize = "left";
            this.tl.visible = false;
            this.mci.bMinMax.buttonMode = true;
            this.mci.bMinMax.a2.visible = false;
            this.mci.bShortTall.buttonMode = true;
            this.mci.bShortTall.a2.visible = false;
            this.mci.te.text = "";
            this.mci.te.visible = false;
            this.mci.tt.text = "";
            this.mci.tt.visible = false;
            this.mci.te.maxChars = 150;
            this.rootClass.fixInputHeight(this.mci.te);
            this.rootClass.fixInputHeight(this.mci.tt);
            this.mci.bCannedChat.removeEventListener(MouseEvent.CLICK, this.onCannedChatClick);
            this.mci.bsend.removeEventListener(MouseEvent.CLICK, this.chat_btnSend);
            this.mci.tebg.removeEventListener(MouseEvent.CLICK, this.chat_tebgClick);
            this.mci.bMinMax.removeEventListener(MouseEvent.CLICK, this.bMinMaxClick);
            this.mci.bMinMax.removeEventListener(MouseEvent.MOUSE_OVER, this.bMinMaxMouseOver);
            this.mci.bMinMax.removeEventListener(MouseEvent.MOUSE_OUT, this.bMinMaxMouseOut);
            this.mci.bShortTall.removeEventListener(MouseEvent.CLICK, this.bShortTallClick);
            this.mci.bShortTall.removeEventListener(MouseEvent.MOUSE_OVER, this.bShortTallMouseOver);
            this.mci.bShortTall.removeEventListener(MouseEvent.MOUSE_OUT, this.bShortTallMouseOut);
            this.rootClass.stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.rootClass.key_StageLogin);
            this.rootClass.stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.rootClass.key_StageGame);
            this.mci.te.removeEventListener(KeyboardEvent.KEY_DOWN, this.rootClass.key_ChatEntry);
            this.mci.te.removeEventListener(Event.CHANGE, this.checkMsgType);
            this.rootClass.stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onMouseWheelEvent);
            this.mcCannedChat.removeEventListener(MouseEvent.MOUSE_OVER, this.onCannedChatOver);
            this.mcCannedChat.removeEventListener(MouseEvent.MOUSE_OUT, this.onCannedChatOut);
            this.t.removeEventListener(TimerEvent.TIMER, this.closeCannedChatTimer);
            this.windowTimer.removeEventListener(TimerEvent.TIMER, this.timedWindowHide);
            this.mci.bCannedChat.addEventListener(MouseEvent.CLICK, this.onCannedChatClick);
            this.mci.bsend.addEventListener(MouseEvent.CLICK, this.chat_btnSend);
            this.mci.tebg.addEventListener(MouseEvent.CLICK, this.chat_tebgClick);
            this.mci.bMinMax.addEventListener(MouseEvent.CLICK, this.bMinMaxClick);
            this.mci.bMinMax.addEventListener(MouseEvent.MOUSE_OVER, this.bMinMaxMouseOver);
            this.mci.bMinMax.addEventListener(MouseEvent.MOUSE_OUT, this.bMinMaxMouseOut);
            this.mci.bShortTall.addEventListener(MouseEvent.CLICK, this.bShortTallClick);
            this.mci.bShortTall.addEventListener(MouseEvent.MOUSE_OVER, this.bShortTallMouseOver);
            this.mci.bShortTall.addEventListener(MouseEvent.MOUSE_OUT, this.bShortTallMouseOut);
            this.rootClass.stage.addEventListener(KeyboardEvent.KEY_DOWN, this.rootClass.key_StageGame);
            this.mci.te.addEventListener(KeyboardEvent.KEY_DOWN, this.rootClass.key_ChatEntry);
            this.mci.te.addEventListener(Event.CHANGE, this.checkMsgType);
            this.rootClass.stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onMouseWheelEvent);
            this.rootClass.ui.mouseEnabled = false;
            this.mci.mouseEnabled = false;
            this.mci.t1.mouseEnabled = false;
            this.initTouch();
            this.mci.addChild(this.mcCannedChat);
            this.mcCannedChat.addEventListener(MouseEvent.MOUSE_OVER, this.onCannedChatOver);
            this.mcCannedChat.addEventListener(MouseEvent.MOUSE_OUT, this.onCannedChatOut);
            this.mcCannedChat.y = (-(this.mcCannedChat.numChildren) * 23);
            this.mcCannedChat.visible = false;
            this.t.addEventListener(TimerEvent.TIMER, this.closeCannedChatTimer);
            this.windowTimer.addEventListener(TimerEvent.TIMER, this.timedWindowHide);
        }

        private function timedWindowHide(_arg_1:Event):void
        {
            this.mci.t1.visible = false;
        }

        private function startWindowTimer():void
        {
            var _local_1:MovieClip = this.mci.bMinMax;
            if (!this.mci.t1.visible)
            {
            };
        }

        private function bMinMaxMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            if (!this.mci.t1.visible)
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Show the chat pane"});
            }
            else
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Hide the chat pane"});
            };
        }

        private function bMinMaxMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            this.rootClass.closeToolTip();
        }

        private function bMinMaxClick(_arg_1:MouseEvent):void
        {
            this.toggleChatPane();
        }

        public function toggleChatPane(_arg_1:Boolean=true):*
        {
            var _local_2:MovieClip = this.mci.bMinMax;
            if (!this.mci.t1.visible)
            {
                this.mci.t1.visible = true;
                _local_2.a1.visible = true;
                _local_2.a2.visible = false;
                if (_arg_1)
                {
                    this.rootClass.ui.ToolTip.openWith({"str":"Hide the chat pane"});
                };
            }
            else
            {
                this.mci.t1.visible = false;
                _local_2.a1.visible = false;
                _local_2.a2.visible = true;
                if (_arg_1)
                {
                    this.rootClass.ui.ToolTip.openWith({"str":"Show the chat pane"});
                };
            };
        }

        private function bShortTallMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            if (this.mci.t1.y == this.t1Shorty)
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Set the chat pane to full height"});
            }
            else
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Return the chat pane to normal height"});
            };
        }

        private function bShortTallMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            this.rootClass.closeToolTip();
        }

        public function bShortTallClick(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = this.mci.bShortTall;
            if (this.mci.t1.y == this.t1Tally)
            {
                this.mci.t1.y = this.t1Shorty;
                this.tfHeight = (this.tfHeight - this.tfdH);
                _local_2.a1.visible = true;
                _local_2.a2.visible = false;
                this.rootClass.ui.ToolTip.openWith({"str":"Set the chat pane to full height"});
            }
            else
            {
                this.mci.t1.y = this.t1Tally;
                this.tfHeight = (this.tfHeight + this.tfdH);
                _local_2.a1.visible = false;
                _local_2.a2.visible = true;
                this.rootClass.ui.ToolTip.openWith({"str":"Return the chat pane to normal height"});
            };
            this.updateTouchHit();
            this.writeText(this.panelIndex);
        }

        private function onCannedChatClick(_arg_1:MouseEvent):void
        {
            this.mcCannedChat.visible = (!(this.mcCannedChat.visible));
        }

        public function closeCannedChat():void
        {
            this.mcCannedChat.visible = false;
        }

        private function initCannedChat(_arg_1:XMLList):MovieClip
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
                this.submitMsg(("/" + _local_2.strMsg), "emote", this.rootClass.sfc.myUserName);
            }
            else
            {
                this.rootClass.sfc.sendXtMessage("zm", "cc", [_local_2.id], "str", 1);
            };
            this.closeCannedChat();
        }

        private function onCannedChatOver(_arg_1:MouseEvent):*
        {
            if (this.t != null)
            {
                this.t.reset();
            };
        }

        private function onCannedChatOut(_arg_1:MouseEvent):*
        {
            this.t.start();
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

        private function chat_btnSend(_arg_1:MouseEvent):*
        {
            this.submitMsg(this.mci.te.text, this.chn.cur.typ, this.pmNm);
            this.rootClass.stage.focus = null;
        }

        private function chat_tebgClick(_arg_1:MouseEvent):*
        {
            if (this.rootClass.stage.focus != this.mci.te)
            {
                this.openMsgEntry();
            };
        }

        private function chat_linkHandler(_arg_1:TextEvent):*
        {
            var _local_2:String;
            var _local_3:String;
            _local_2 = String(_arg_1.text.split(",")[0]);
            switch (_local_2)
            {
                case "openPMsg":
                    this.pmMode = 1;
                    _local_3 = String(_arg_1.text.split(",")[1]);
                    this.openPMsg(_local_3);
                    return;
            };
        }

        private function initTouch():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
            };
            if (this.touchHit == null)
            {
                this.touchHit = new Sprite();
                this.touchHit.name = "t999999999";
                if (Mobile.events != null)
                {
                    Mobile.events.addEventListener(Event.CHANGE, this.onTouchMode, false, 0, true);
                };
            };
            this.mci.t1.addChildAt(this.touchHit, 0);
            this.mci.te.removeEventListener(FocusEvent.FOCUS_IN, this.onTouchFocus);
            this.mci.te.removeEventListener(FocusEvent.FOCUS_OUT, this.onTouchFocus);
            this.mci.te.addEventListener(FocusEvent.FOCUS_IN, this.onTouchFocus);
            this.mci.te.addEventListener(FocusEvent.FOCUS_OUT, this.onTouchFocus);
            this.updateTouchHit();
            this.touch = TouchScroll.attach(this.mci.t1, this.touchGet, this.touchSet, this.touchMax);
        }

        private function onTouchMode(_arg_1:Event):void
        {
            this.updateTouchHit();
        }

        private function onTouchFocus(_arg_1:FocusEvent):void
        {
            this.updateTouchHit();
        }

        private function updateTouchHit():void
        {
            if (this.touchHit == null)
            {
                return;
            };
            var _local_1:Number = (this.mci.bsend.x - this.mci.t1.x);
            if (_local_1 <= 0)
            {
                _local_1 = 400;
            };
            this.touchHit.graphics.clear();
            this.touchHit.graphics.beginFill(0, 0);
            this.touchHit.graphics.drawRect(0, 0, _local_1, this.tfHeight);
            this.touchHit.graphics.endFill();
            this.touchHit.mouseEnabled = ((Mobile.active) && ((this.mci.te.visible) || (this.rootClass.stage.focus == this.mci.te)));
            this.padEntry();
        }

        private function padEntry():void
        {
            var _local_1:InteractiveObject = (this.mci.bsend as InteractiveObject);
            var _local_2:InteractiveObject = (this.mci.tebg as InteractiveObject);
            if (!Mobile.active)
            {
                TouchTargets.unpad(_local_1);
                TouchTargets.unpad(_local_2);
                return;
            };
            var _local_3:Array = [this.mci.t1, this.mci.bCannedChat, this.mci.bMinMax, this.mci.bShortTall];
            TouchTargets.pad(_local_1, 0, 0, QtyTouch.band(_local_1, null, _local_3.concat(this.mci.te)));
            var _local_4:Rectangle = QtyTouch.band(_local_2, null, _local_3);
            var _local_5:Rectangle = _local_2.getBounds(this.mci);
            _local_4.x = _local_5.x;
            _local_4.width = _local_5.width;
            TouchTargets.pad(_local_2, 0, 0, _local_4);
        }

        private function touchLo():int
        {
            return (Math.max(0, Math.min((this.t1Arr.length - 1), (int((this.tfHeight / TOUCH_STEP)) - 1))));
        }

        private function touchMax():Number
        {
            if (this.rootClass.litePreference.data.bDisChatScroll)
            {
                return (0);
            };
            return (Math.max(0, ((this.t1Arr.length - 1) - this.touchLo())) * TOUCH_STEP);
        }

        private function touchGet():Number
        {
            var _local_1:int = this.touchLo();
            var _local_2:int = Math.max(_local_1, Math.min(this.panelIndex, (this.t1Arr.length - 1)));
            if (int((this.chatPos / TOUCH_STEP)) != (_local_2 - _local_1))
            {
                this.chatPos = ((_local_2 - _local_1) * TOUCH_STEP);
            };
            return (this.chatPos);
        }

        private function touchSet(_arg_1:Number):void
        {
            if (((this.rootClass.litePreference.data.bDisChatScroll) || (this.t1Arr.length < 1)))
            {
                return;
            };
            this.chatPos = _arg_1;
            var _local_2:int = Math.max(0, Math.min((this.touchLo() + int((_arg_1 / TOUCH_STEP))), (this.t1Arr.length - 1)));
            if (_local_2 != this.panelIndex)
            {
                this.panelIndex = _local_2;
                this.writeText(this.panelIndex);
            };
        }

        internal function onMouseWheelEvent(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            if (this.rootClass.litePreference.data.bDisChatScroll)
            {
                return;
            };
            if (this.mci.t1.hitTestPoint(_arg_1.stageX, _arg_1.stageY))
            {
                _local_2 = this.t1Arr.length;
                if (_arg_1.delta > 0)
                {
                    if (this.panelIndex > 0)
                    {
                        this.panelIndex--;
                    };
                }
                else
                {
                    if (this.panelIndex < (this.t1Arr.length - 1))
                    {
                        this.panelIndex++;
                    };
                };
                this.writeText(this.panelIndex);
            };
        }

        internal function resetAreaChannels():*
        {
            this.chn.zone.act = 0;
            this.chn.trade.act = 0;
        }

        public function mapChannels(_arg_1:*):*
        {
            var _local_3:*;
            this.resetAreaChannels();
            var _local_2:* = 0;
            while (_local_2 < _arg_1.length)
            {
                _local_3 = _arg_1[_local_2].split(",")[0].toString();
                if (_local_3.indexOf("trade") > -1)
                {
                    this.chn.trade.rid = this.rootClass.sfc.getRoom(_local_3).getId();
                    this.chn.trade.act = 1;
                };
                _local_2++;
            };
            this.chn.zone.act = 1;
        }

        internal function popBubble(_arg_1:*, _arg_2:*, _arg_3:*):*
        {
            var _local_4:* = null;
            var _local_5:* = _arg_1.split(":")[0];
            _arg_1 = _arg_1.substr(2);
            switch (_local_5)
            {
                case "u":
                    _local_4 = this.rootClass.world.getMCByUserName(_arg_1);
                    break;
            };
            if (_local_4 != null)
            {
                _local_4.bubble.ti.autoSize = TextFieldAutoSize.CENTER;
                _local_4.bubble.ti.wordWrap = true;
                _local_4.bubble.ti.htmlText = _arg_2;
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

        public function formatMsgEntry(_arg_1:*):*
        {
            this.mci.te.setSelection(0, 0);
            if (this.chn.cur != this.chn.whisper)
            {
                if (this.chn.cur == this.chn.zone)
                {
                    this.mci.tt.text = "";
                    this.mci.tt.visible = false;
                }
                else
                {
                    this.mci.tt.text = (this.chn.cur.tag + ": ");
                    this.mci.tt.visible = true;
                };
            }
            else
            {
                if (((typeof(_arg_1) == "undefined") || (_arg_1 == "")))
                {
                    this.mci.tt.text = "";
                    this.mci.tt.visible = false;
                }
                else
                {
                    this.pmNm = _arg_1;
                    this.mci.tt.text = (("To " + _arg_1) + ": ");
                    this.mci.tt.visible = true;
                };
            };
        }

        public function updateMsgEntry():*
        {
            this.mci.te.x = ((this.mci.tt.x + this.mci.tt.textWidth) + ((this.mci.tt.text.length) ? 1 : 0));
            this.mci.te.width = ((this.mci.bsend.x - this.mci.te.x) - 3);
            this.mci.te.textColor = "0xFFFFFF";
            this.mci.tt.textColor = "0xFFFFFF";
        }

        private function checkMsgType(_arg_1:Event):*
        {
            var _local_4:*;
            var _local_5:*;
            var _local_6:*;
            var _local_7:*;
            var _local_2:* = this.mci.te.text;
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
                            if (this.chn.zone.act)
                            {
                                this.chn.cur = this.chn.zone;
                                this.chn.lastPublic = this.chn.zone;
                                this.mci.te.text = this.mci.te.text.substr((_local_4.substr(1).length + 2));
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "2":
                            if (this.chn.trade.act)
                            {
                                this.chn.cur = this.chn.trade;
                                this.chn.lastPublic = this.chn.trade;
                                this.mci.te.text = this.mci.te.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "p":
                            if (this.chn.party.act)
                            {
                                this.chn.cur = this.chn.party;
                                this.chn.lastPublic = this.chn.party;
                                this.mci.te.text = this.mci.te.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                        case "r":
                            if (this.pmSourceA.length)
                            {
                                this.pmMode = 1;
                                this.chn.cur = this.chn.whisper;
                                this.mci.te.text = this.mci.te.text.substr(3);
                                this.formatMsgEntry(this.pmSourceA[0]);
                                this.updateMsgEntry();
                            };
                            break;
                        case "tell":
                        case "w":
                            if (_local_3.length > 2)
                            {
                                this.pmMode = 1;
                                this.chn.cur = this.chn.whisper;
                                this.mci.te.text = this.mci.te.text.substr(((_local_3[0].length + _local_3[1].length) + 1));
                                this.formatMsgEntry(_local_3[1]);
                                this.updateMsgEntry();
                            };
                            break;
                        case "c":
                            this.pmMode = 2;
                            this.chn.cur = this.chn.whisper;
                            this.mci.te.text = this.mci.te.text.substr(((_local_3[0].length + _local_3[1].length) + 1));
                            this.formatMsgEntry(this.pmSourceA[0]);
                            this.updateMsgEntry();
                            break;
                        case "g":
                            if (this.chn.guild.act)
                            {
                                this.chn.cur = this.chn.guild;
                                this.chn.lastPublic = this.chn.guild;
                                this.mci.te.text = this.mci.te.text.substr(3);
                            };
                            this.formatMsgEntry("");
                            this.updateMsgEntry();
                            break;
                    };
                };
                if (_local_4.charAt(0) == ">")
                {
                    if (this.pmSourceA.length)
                    {
                        this.pmMode = 1;
                        this.chn.cur = this.chn.whisper;
                        this.mci.te.text = this.mci.te.text.substr(2);
                        this.formatMsgEntry(this.pmSourceA[0]);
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
                    this.pmMode = 1;
                    this.chn.cur = this.chn.whisper;
                    this.mci.te.text = _local_7[1];
                    this.formatMsgEntry(_local_7[0]);
                    this.updateMsgEntry();
                };
            };
        }

        internal function openMsgEntry():*
        {
            this.pmI = 0;
            this.myMsgsI = 0;
            this.mci.tebg.addEventListener(MouseEvent.CLICK, this.chat_tebgClick);
            this.mci.te.visible = true;
            this.mci.te.type = TextFieldType.INPUT;
            this.rootClass.stage.focus = null;
            this.rootClass.stage.focus = this.mci.te;
            this.updateTouchHit();
            this.formatMsgEntry(this.pmNm);
            this.updateMsgEntry();
        }

        internal function openPMsg(_arg_1:*):*
        {
            this.pmNm = _arg_1;
            this.chn.cur = this.chn.whisper;
            this.openMsgEntry();
        }

        internal function closeMsgEntry():*
        {
            this.mci.tebg.addEventListener(MouseEvent.CLICK, this.chat_tebgClick);
            this.mci.te.text = "";
            this.mci.tt.text = "";
            this.mci.te.visible = false;
            this.mci.tt.visible = false;
            if (this.pmMode != 2)
            {
                this.chn.cur = this.chn.lastPublic;
            };
            this.mci.te.type = TextFieldType.DYNAMIC;
            this.rootClass.stage.focus = null;
            this.updateTouchHit();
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
                _arg_1 = _arg_1.split("#060:").join("&lt;");
            };
            if (_arg_1.indexOf(">") > -1)
            {
                _arg_1 = _arg_1.split(">").join("#062:");
            };
            if (((_arg_2) && (_arg_1.indexOf("#062:") > -1)))
            {
                _arg_1 = _arg_1.split("#062:").join("&gt;");
            };
            if (_arg_2)
            {
                _arg_1 = this.removeHTML(_arg_1);
            };
            return (_arg_1);
        }

        public function cleanChars(_arg_1:String):String
        {
            _arg_1 = _arg_1.replace(this.regExpMod, "");
            var _local_2:int;
            while (_local_2 < _arg_1.length)
            {
                if (this.legalChars.indexOf(_arg_1.charAt(_local_2)) < 0)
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
            if (((!(this.rootClass.world == null)) && (!(this.rootClass.world.myAvatar == null))))
            {
                if (((this.rootClass.world.myAvatar.items == null) || (this.rootClass.world.myAvatar.items.length < 1)))
                {
                    msgOK = false;
                    warningModal = false;
                    this.pushMsg("warning", "Character is still being loaded, please wait a moment.", "SERVER", "", 0);
                };
                if (this.rootClass.world.myAvatar.objData != null)
                {
                    uoData = this.rootClass.world.myAvatar.objData;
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
                this.rootClass.ui.ModalStack.addChild(modal);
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
            var str:* = this.rootClass.stripWhite(msg);
            if (str.length)
            {
                this.myMsgs.push(msg);
                if (this.myMsgs.length > 200)
                {
                    this.myMsgs.shift();
                };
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
                                this.pushMsg("server", ((("QV " + params[1]) + ": ") + this.rootClass.world.getQuestValue(parseInt(params[1]))), "SERVER", "", 0);
                            };
                            break;
                        case "debug":
                            if (Game.objLogin.iAccess >= 30)
                            {
                                optionHandler.cmd(this.rootClass, "@ Debugger");
                            };
                            break;
                        case "captest":
                            if (this.rootClass.world.myAvatar.hasStaffPermission("staff.debug.captest"))
                            {
                                this.rootClass.sfc.sendString(msg.substr((msg.indexOf(" ") + 1)));
                                this.pushMsg("server", ("Sent " + msg.substr((msg.indexOf(" ") + 1))), "SERVER", "", 0);
                            };
                            break;
                        case "multi":
                            msg = ("/" + msg.substr(7));
                            this.submitMsg(msg, typ, unm, true);
                            return;
                        case "reload":
                            cmd = null;
                            if (this.rootClass.world.myAvatar.hasStaffPermission("staff.map.reload"))
                            {
                                this.rootClass.world.reloadCurrentMap();
                            };
                            break;
                        case "cell":
                            cmd = null;
                            if (this.rootClass.world.myAvatar.hasStaffPermission("staff.map.move_cell"))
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
                                for each (cell in this.rootClass.world.map.currentScene.labels)
                                {
                                    if (cell.name == parta)
                                    {
                                        isCellOK = true;
                                        break;
                                    };
                                };
                                if (isCellOK)
                                {
                                    this.rootClass.world.moveToCell(parta, partb);
                                }
                                else
                                {
                                    this.rootClass.chatF.pushMsg("warning", (("Frame '" + parta) + "' does not exist."), "SERVER", "", 0);
                                };
                            };
                            break;
                        case "shop":
                            cmd = null;
                            if (this.rootClass.world.myAvatar.hasStaffPermission("staff.shop.open"))
                            {
                                if (params.length > 1)
                                {
                                    parta = int(params[1]);
                                }
                                else
                                {
                                    parta = 1;
                                };
                                this.rootClass.world.sendLoadShopRequest(parta);
                            };
                            break;
                        case "sound":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                if (params[1] == "off")
                                {
                                    this.rootClass.mixer.bSoundOn = false;
                                }
                                else
                                {
                                    if (params[1] == "on")
                                    {
                                        this.rootClass.mixer.bSoundOn = true;
                                    };
                                };
                            };
                            break;
                        case "ignore":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (tuoNm.toLowerCase() != this.rootClass.sfc.myUserName)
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
                            this.ignoreList.data.users = [];
                            this.pushMsg("warning", "Ignore List Cleared!", "SERVER", "", 0);
                            this.rootClass.sfc.sendXtMessage("zm", "cmd", ["ignoreList", "$clearAll"], "str", 1);
                            break;
                        case "report":
                        case "reportlang":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.rootClass.ui.mcPopup.fOpen("Report", {"unm":tuoNm});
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
                            this.rootClass.world.showGuildList();
                            break;
                        case "guildInvite":
                        case "gi":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.rootClass.world.guildInvite(tuoNm);
                            };
                            break;
                        case "guildremove":
                        case "gr":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                avt = this.rootClass.world.getAvatarByUserName(tuoNm);
                                if (((this.rootClass.world.myAvatar.objData.guildRank >= 2) || (avt.isMyAvatar)))
                                {
                                    modal = new ModalMC();
                                    modalO = {};
                                    modalO.strBody = (("Do you want to remove " + tuoNm) + " from the guild?");
                                    modalO.callback = this.rootClass.world.guildRemove;
                                    modalO.params = {"userName":tuoNm};
                                    modalO.btns = "dual";
                                    this.rootClass.ui.ModalStack.addChild(modal);
                                    modal.init(modalO);
                                };
                            };
                            break;
                        case "guildPromote":
                        case "gp":
                            cmd = null;
                            if (this.rootClass.world.myAvatar.objData.guildRank >= 2)
                            {
                                if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                                {
                                    tuoNm = params.slice(1).join(" ");
                                    this.rootClass.world.guildPromote(tuoNm);
                                };
                            };
                            break;
                        case "guildDemote":
                        case "gd":
                            cmd = null;
                            if (this.rootClass.world.myAvatar.objData.guildRank >= 2)
                            {
                                if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                                {
                                    tuoNm = params.slice(1).join(" ");
                                    this.rootClass.world.guildDemote(tuoNm);
                                };
                            };
                            break;
                        case "motd":
                            if (msg.length == 5)
                            {
                                if (this.rootClass.world.myAvatar.objData.guild != null)
                                {
                                    if (((!(this.rootClass.world.myAvatar.objData.guild.MOTD == null)) && (!(String(this.rootClass.world.myAvatar.objData.guild.MOTD) == "undefined"))))
                                    {
                                        this.pushMsg("guild", ("Message of the day: " + String(this.rootClass.world.myAvatar.objData.guild.MOTD)), "SERVER", "", 0);
                                    }
                                    else
                                    {
                                        this.pushMsg("guild", "No Message of the day has been set.", "SERVER", "", 0);
                                    };
                                };
                            }
                            else
                            {
                                this.rootClass.world.setGuildMOTD(msg.substr(5));
                            };
                            break;
                        case "gc":
                        case "guildcreate":
                            if (this.rootClass.world.myAvatar.isUpgraded())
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
                                        modalO.callback = this.rootClass.world.createGuild;
                                        modalO.params = {"guildName":guildName};
                                        modalO.btns = "dual";
                                        this.rootClass.ui.ModalStack.addChild(modal);
                                        modal.init(modalO);
                                    }
                                    else
                                    {
                                        this.rootClass.chatF.pushMsg("server", "Guild names must be 25 characters or less.", "SERVER", "", 0);
                                    };
                                }
                                else
                                {
                                    this.rootClass.chatF.pushMsg("server", "Please specify a name for your guild.", "SERVER", "", 0);
                                };
                            }
                            else
                            {
                                this.rootClass.chatF.pushMsg("server", "Only members may create guilds.", "SERVER", "", 0);
                            };
                            break;
                        case "renameGuild":
                        case "rg":
                            if (this.rootClass.world.myAvatar.objData.guildRank == 3)
                            {
                                if (this.rootClass.world.myAvatar.objData.intCoins >= 1000)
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
                                            modalO.callback = this.rootClass.world.renameGuild;
                                            modalO.params = {"guildName":guildName};
                                            modalO.btns = "dual";
                                            this.rootClass.ui.ModalStack.addChild(modal);
                                            modal.init(modalO);
                                        }
                                        else
                                        {
                                            this.rootClass.chatF.pushMsg("server", "Guild names must be 25 characters or less.", "SERVER", "", 0);
                                        };
                                    }
                                    else
                                    {
                                        this.rootClass.chatF.pushMsg("server", "Please specify a name for your guild.", "SERVER", "", 0);
                                    };
                                }
                                else
                                {
                                    this.rootClass.chatF.pushMsg("server", "You do not have enough ACs.", "SERVER", "", 0);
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
                                    this.rootClass.sfc.sendXtMessage("zm", "dynamic", [paramStr, params[1], params[2]], "str", 1);
                                }
                                catch(e)
                                {
                                    rootClass.sfc.sendXtMessage("zm", "dynamic", [paramStr, params[1]], "str", 1);
                                };
                            };
                            break;
                        case "guildreset":
                            this.rootClass.sfc.sendXtMessage("zm", "guild", ["guildreset"], "str", 1);
                            break;
                        case "yuki":
                            rmId = this.chn.cur.rid;
                            cmd = "message";
                            msg = this.cleanStr(msg, false, true);
                            xtArr.push(msg.substring((msg.indexOf("//yuki ") + 6), msg.length));
                            xtArr.push(this.chn.cur.str);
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
                            this.rootClass.sfc.sendXtMessage("zm", "guild", ["gi", s], "str", 1);
                            break;
                        case "invite":
                        case "pi":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (((!(this.rootClass.world.isPartyFull())) && (!(this.rootClass.world.isPartyMember(tuoNm)))))
                                {
                                    this.rootClass.world.partyInvite(tuoNm);
                                };
                            };
                            break;
                        case "ps":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.rootClass.world.partySummon(tuoNm);
                            };
                            break;
                        case "pk":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.rootClass.world.partyKick(tuoNm);
                            };
                            break;
                        case "duel":
                            cmd = null;
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                this.rootClass.world.sendDuelInvite(tuoNm);
                            };
                            break;
                        case "friends":
                            cmd = null;
                            this.rootClass.world.showFriendsList();
                            break;
                        case "friend":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                tuoNm = params.slice(1).join(" ");
                                if (tuoNm.toLowerCase() != this.rootClass.sfc.myUserName)
                                {
                                    this.rootClass.world.requestFriend(tuoNm);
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
                            if (((((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)) && (!(this.rootClass.world.uoTree[this.rootClass.sfc.myUserName].intState == 0))) && (this.rootClass.world.coolDown("tfer"))))
                            {
                                this.rootClass.world.returnInfo = null;
                                cmd = "cmd";
                                uName = this.rootClass.sfc.myUserName;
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
                                xtArr.push(this.rootClass.sfc.myUserName);
                                xtArr.push(strMap);
                            };
                            break;
                        case "roomid":
                            cmd = "cmd";
                            xtArr.push("roomID");
                            xtArr.push(this.rootClass.sfc.myUserName);
                            xtArr.push(params[1]);
                            break;
                        case "house":
                            cmd = null;
                            if (params[1] == null)
                            {
                                tuoNm = this.rootClass.sfc.myUserName;
                            }
                            else
                            {
                                tuoNm = params.slice(1).join(" ");
                            };
                            this.rootClass.world.gotoHouse(tuoNm);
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
                            if ((((this.rootClass.world.myAvatar.isStaff()) && (!(typeof(params[1]) == "undefined"))) && (params[1].length > 0)))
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
                                this.rootClass.world._SafeStr_1(params.slice(1).join(" "));
                            };
                            break;
                        case "pull":
                            if (((!(typeof(params[1]) == "undefined")) && (params[1].length > 0)))
                            {
                                cmd = null;
                                this.rootClass.world.pull(params.slice(1).join(" "));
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
                            cmd = null;
                            this.rootClass.world.toggleFPS();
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
                            if (((this.rootClass.world.myAvatar.isStaff()) && (params.length == 3)))
                            {
                                this.pushMsg("warning", ((((("geta " + params[1]) + ",") + params[2]) + ": ") + this.rootClass.world.getAchievement(params[1], params[2])), "SERVER", "", 0);
                            };
                            break;
                        case "seta":
                            if (((this.rootClass.world.myAvatar.isStaff()) && (params.length == 4)))
                            {
                                this.rootClass.world.setAchievement(params[1], params[2], params[3]);
                            };
                            break;
                        case "queststring":
                            if (this.rootClass.world.myAvatar.isStaff())
                            {
                                this.rootClass.world.loadQuestStringData();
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
                                trace(("[Chat] em send: " + emStr));
                                if (emStr.length > 0)
                                {
                                    rmId = this.chn.cur.rid;
                                    cmd = "em";
                                    xtArr.push(emStr);
                                    xtArr.push(this.chn.event.str);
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
                            this.rootClass.world.afkToggle();
                            break;
                        case "rest":
                            this.rootClass.world.rest();
                            break;
                        case "repairavatars":
                            cmd = null;
                            this.rootClass.world.repairAvatars();
                            break;
                        case "samba":
                            bAch = this.rootClass.world.getAchievement("ia0", 11);
                            if (!bAch)
                            {
                                this.pushMsg("warning", "You must learn this dance from Samba in Bloodtusk Ravine.", "SERVER", "", 0);
                                break;
                            };
                            if (!this.rootClass.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "danceweapon":
                            if (!this.rootClass.world.myAvatar.isUpgraded())
                            {
                                this.pushMsg("warning", "Requires membership to use this emote.", "SERVER", "", 0);
                                break;
                            };
                        case "useweapon":
                            if (!this.rootClass.world.myAvatar.isUpgraded())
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
                            if (!this.rootClass.world.myAvatar.isUpgraded())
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
                            if (((unm == "iterator") || (this.rootClass.world.myAvatar.isStaff())))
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
                }
                else
                {
                    if (typ != "whisper")
                    {
                        rmId = this.chn.cur.rid;
                        cmd = "message";
                        msg = this.cleanStr(msg, false, true);
                        xtArr.push(msg);
                        xtArr.push(this.chn.cur.str);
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
                    this.rootClass.world.myAvatar.pMC.mcChar.gotoAndPlay(this.rootClass.strToProperCase(uVars.strEmote));
                    this.rootClass.sfc.sendXtMessage("zm", cmd, [uVars.strEmote], "str", 1);
                }
                else
                {
                    if (((cmd == "mod") || (cmd == "cmd")))
                    {
                        if (xtArr.length)
                        {
                            this.rootClass.sfc.sendXtMessage("zm", cmd, xtArr, "str", 1);
                        };
                    }
                    else
                    {
                        if (cmd != "simple")
                        {
                            if (!((cmd == null) || (xtArr.length < 1)))
                            {
                                if (!this.rootClass.serialCmdMode)
                                {
                                    this.rootClass.world.afkPostpone();
                                    myAvatar = this.rootClass.world.myAvatar;
                                    profanityResult = {};
                                    profanityResult = this.nuProfanityCheck(this.cleanStr(xtArr[0]));
                                    if (this.iChat == 0)
                                    {
                                        this.pushMsg("warning", "This server only allows canned chat.", "SERVER", "", 0);
                                    }
                                    else
                                    {
                                        if (((((this.iChat == 1) && (!(this.rootClass.world.myAvatar.hasUpgraded()))) && (!(this.rootClass.world.myAvatar.isVerified()))) && (!(this.rootClass.world.myAvatar.isStaff()))))
                                        {
                                            this.pushMsg("warning", "Chat is a members-only feature at this time.", "SERVER", "", 0);
                                        }
                                        else
                                        {
                                            if (((((!(this.rootClass.world.myAvatar.hasUpgraded())) && (!(this.rootClass.world.myAvatar.isVerified()))) && (!(this.rootClass.world.myAvatar.isStaff()))) && (!(this.rootClass.world.myAvatar.isEmailVerified()))))
                                            {
                                                if (int(this.rootClass.world.myAvatar.objData.iAge) < 13)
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
                                                    if (((!(myAvatar.objData.dMutedTill == null)) && (myAvatar.objData.dMutedTill.getTime() > this.rootClass.date_server.getTime())))
                                                    {
                                                        iDiff = ((myAvatar.objData.dMutedTill.getTime() - this.rootClass.date_server.getTime()) / 1000);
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
                                                                if (((profanityResult.code) && (this.rootClass.uoPref.bProf)))
                                                                {
                                                                    xtArr[0] = this.maskStringBetween(xtArr[0], profanityResult.indeces);
                                                                };
                                                                if (!this.rootClass.uoPref.bProf)
                                                                {
                                                                    profanityResult = this.nuProfanityCheck(this.cleanStr(xtArr[0]), true);
                                                                    if (profanityResult.code)
                                                                    {
                                                                        xtArr[0] = this.maskStringBetween(xtArr[0], profanityResult.indeces);
                                                                    };
                                                                };
                                                                xtArr[0] = this.forceRemove(xtArr[0]);
                                                                this.rootClass.sfc.sendXtMessage("zm", cmd, xtArr, "str", rmId);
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
                                    this.rootClass.sfc.sendXtMessage("zm", cmd, xtArr, "str", rmId);
                                };
                            };
                        };
                    };
                };
            };
            if (!this.rootClass.serialCmdMode)
            {
                this.closeMsgEntry();
            };
        }

        private function checkFieldsVPos():*
        {
            var _local_1:* = this.mci.t1;
            _local_1.resetVPos = 0;
            if (this.panelIndex == (this.t1Arr.length - 1))
            {
                _local_1.resetVPos = 1;
            };
        }

        private function setFieldsVPos():*
        {
            var _local_1:* = this.mci.t1;
            if (_local_1.resetVPos)
            {
                this.panelIndex = (this.t1Arr.length - 1);
            };
            this.panelIndex = Math.min(this.panelIndex, (this.t1Arr.length - 1));
        }

        public function format_time():String
        {
            var _local_4:String;
            var _local_1:Number = this.rootClass.date_server.hours;
            var _local_2:Number = this.rootClass.date_server.minutes;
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

        private function html2Fields(_arg_1:*, _arg_2:*, _arg_3:*, _arg_4:*):*
        {
            var _local_5:* = this.mci.t1;
            switch (_arg_2)
            {
                case "=":
                default:
                    this.t1Arr = [{
                        "s":_arg_1,
                        "id":_arg_4
                    }];
                    return;
                case "+=":
                    this.t1Arr.push({
                        "s":_arg_1,
                        "id":_arg_4
                    });
            };
        }

        private function tsOn():Boolean
        {
            return (Boolean(((this.rootClass.litePreference.data.bChatFilter) && (this.rootClass.litePreference.data.dOptions["timeStamps"]))));
        }

        private function fmtLine(_arg_1:Array, _arg_2:Boolean):String
        {
            var _local_3:* = _arg_1[0];
            var _local_4:* = _arg_1[1];
            var _local_5:* = _arg_1[2];
            var _local_6:* = _arg_1[3];
            var _local_7:* = _arg_1[4];
            var _local_8:* = ((_arg_2) ? _arg_1[6] : "");
            var _local_9:* = '<font color="#';
            var _local_10:* = '">';
            var _local_11:* = "</font>";
            var _local_12:* = ((this.chn[_local_3].tag == "") ? "" : (("[" + this.chn[_local_3].tag) + "] "));
            var _local_13:* = "";
            var rankPrefixHtml:String = "";
            var rankChatColor:String = String(this.chn[_local_3].col);
            var rankAvatar:Avatar = null;
            _local_4 = _local_4.replace(this.regExpURL, "$({url,            var _local_12:* = ((this.chn[_local_3].tag == "") ? "" : (("[" + this.chn[_local_3].tag) + "] "));
            var _local_13:* = "";
            _local_4 = _local_4.replace(this.regExpURL, "$({url,$&})$");
            if (((!(_local_5 == null)) && (!(_local_5 == "SERVER"))))
            {
                _local_13 = (("$({user," + _local_5) + "})$: ");
            };
            if (_local_3 != "whisper")
            {
                if (_local_3 != "event")
                {
                    return ((((((((_local_8 + _local_9) + this.chn[_local_3].col) + _local_10) + _local_12) + _local_13) + _local_4) + _local_11) + "<br>");
                };
})$");
            if (((!(_local_5 == null)) && (!(_local_5 == "SERVER"))))
            {
                _local_13 = (("$({user," + _local_5) + "})$: ");
                if (_local_3 != "whisper")
                {
                    rankAvatar = this.rootClass.world.getAvatarByUserName(String(_local_5));
                    if (((rankAvatar != null) && (rankAvatar.objData != null)))
                    {
                        var rankPrefix:String = String(rankAvatar.objData.sStaffPrefix == null ? "" : rankAvatar.objData.sStaffPrefix);
                        var rankLabelColor:String = String(rankAvatar.objData.sStaffLabelColor == null ? "FFFFFF" : rankAvatar.objData.sStaffLabelColor).replace("#", "");
                        var rankColor:String = String(rankAvatar.objData.sStaffChatColor == null ? this.chn[_local_3].col : rankAvatar.objData.sStaffChatColor).replace("#", "");
                        if (rankColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(rankColor))
                        {
                            rankChatColor = rankColor;
                        };
                        if (rankPrefix.length > 0 && rankLabelColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(rankLabelColor))
                        {
                            rankPrefixHtml = '<font color="#' + rankLabelColor + '">[' + rankPrefix + '] </font>';
                        };
                    };
                };
            };
            if (_local_3 != "whisper")
            {
                if (_local_3 != "event")
                {
                    return ((((((((_local_8 + _local_9) + rankChatColor) + _local_10) + _local_12) + rankPrefixHtml) + _local_13) + _local_4) + _local_11) + "<br>");
                };
                return ((((((((((((((((_local_8 + _local_9) + "CCCCCC") + _local_10) + "*") + _local_9) + "FFFFFF") + _local_10) + _local_5) + _local_11) + _local_9) + "CCCCCC") + _local_10) + " ") + _local_4) + _local_11) + "*<br>");
            };
            if ((((_local_5 == this.rootClass.sfc.myUserName) || (this.isMyModHandle(_local_5))) && (_local_7 == 0)))
            {
                return ((((((((_local_8 + '<font color="#') + this.rootClass.modColor(this.chn[_local_3].col, "666666", "-")) + '">') + "To ") + _local_6) + ": ") + _local_4) + "</font><br>");
            };
            return ((((((_local_8 + '<font color="#') + this.chn[_local_3].col) + '">From ') + _local_13) + _local_4) + "</font><br>");
        }

        private function syncFields():void
        {
            var _local_1:Boolean = this.tsOn();
            if (_local_1 == this.t1Ts)
            {
                return;
            };
            this.t1Ts = _local_1;
            this.t1Arr = [];
            var _local_2:int;
            while (_local_2 < this.chatArray.length)
            {
                this.html2Fields(this.fmtLine(this.chatArray[_local_2], _local_1), "+=", this.chatArray[_local_2][0], int(this.chatArray[_local_2][5]));
                _local_2++;
            };
            this.clearLines();
        }

        private function clearLines():void
        {
            var _local_1:String;
            var _local_2:DisplayObject;
            for (_local_1 in this.lineMC)
            {
                _local_2 = this.lineMC[_local_1];
                if (((!(_local_2 == null)) && (!(_local_2.parent == null))))
                {
                    _local_2.parent.removeChild(_local_2);
                };
            };
            this.lineMC = {};
            this.drawnA = [];
        }

        public function writeText(_arg_1:int):void
        {
            var _local_2:DisplayObject;
            var _local_4:Object;
            var _local_5:int;
            var _local_8:int;
            var _local_9:int;
            this.syncFields();
            var _local_3:Object = {};
            var _local_6:int;
            var _local_7:int = Math.min(_arg_1, (this.t1Arr.length - 1));
            _local_8 = _local_7;
            while (_local_8 > -1)
            {
                _local_4 = this.t1Arr[_local_8];
                _local_9 = _local_4.id;
                if (!(_local_4.h > 0))
                {
                    this.tl.ti.htmlText = _local_4.s;
                    this.formatWithoutTextLinks(this.tl.ti);
                    _local_4.h = this.tl.height;
                };
                if (_local_8 < _local_7)
                {
                    _local_5 = ((_local_6 - _local_4.h) + 2);
                }
                else
                {
                    _local_5 = Math.round((this.tfHeight - _local_4.h));
                };
                if (_local_5 <= 0) break;
                _local_3[_local_9] = true;
                _local_2 = this.lineMC[_local_9];
                if (_local_2 == null)
                {
                    _local_2 = this.buildTextLinks(this.tl.ti, _local_4.s, this.mci.t1, this.drawnA, _local_9);
                    this.lineMC[_local_9] = _local_2;
                };
                _local_2.y = _local_5;
                _local_6 = _local_5;
                MovieClip(_local_2).mouseEnabled = false;
                _local_8--;
            };
            _local_8 = 0;
            while (_local_8 < this.drawnA.length)
            {
                _local_9 = this.drawnA[_local_8];
                if (!_local_3[_local_9])
                {
                    _local_2 = this.lineMC[_local_9];
                    delete this.lineMC[_local_9];
                    if (((!(_local_2 == null)) && (!(_local_2.parent == null))))
                    {
                        _local_2.parent.removeChild(_local_2);
                    };
                    this.drawnA.splice(_local_8, 1);
                    _local_8--;
                };
                _local_8++;
            };
        }

        private function formatWithoutTextLinks(_arg_1:TextField):void
        {
            var _local_7:String;
            var _local_8:String;
            var _local_9:String;
            var _local_10:String;
            var _local_11:Array;
            var _local_12:String;
            var _local_13:String;
            var _local_14:int;
            var _local_15:String;
            var _local_16:String;
            var _local_2:* = "$({";
            var _local_3:* = "})$";
            var _local_4:* = '<font color="#';
            var _local_5:* = '">';
            var _local_6:* = "</font>";
            while (((_arg_1.htmlText.indexOf(_local_2) > -1) && (_arg_1.htmlText.indexOf(_local_3) > -1)))
            {
                _local_7 = _arg_1.htmlText;
                _local_8 = _local_7.substr(0, _local_7.indexOf(_local_2));
                _local_9 = _local_7.substr((_local_7.indexOf(_local_3) + _local_3.length));
                _local_10 = _local_7.substr((_local_7.indexOf(_local_2) + _local_2.length));
                _local_11 = _local_10.substr(0, _local_10.indexOf(_local_3)).split(",");
                _local_12 = _local_11[0];
                _local_13 = _local_11[1];
                _local_14 = _arg_1.text.indexOf(_local_2);
                switch (_local_12)
                {
                    case "url":
                        _local_16 = _local_13;
                        _local_15 = ((((((_local_4 + "FFFF99") + _local_5) + "<u>") + _local_16) + "</u>") + _local_6);
                        break;
                    case "user":
                        _local_16 = _local_13;
                        _local_15 = ((((_local_4 + "FFFFFF") + _local_5) + _local_16) + _local_6);
                        break;
                    case "item":
                    case "quest":
                        _local_16 = (("[" + _local_13) + "]");
                        _local_15 = ((((_local_4 + "00CCFF") + _local_5) + _local_16) + _local_6);
                        break;
                };
                _arg_1.htmlText = ((_local_8 + _local_15) + _local_9);
            };
        }

        private function buildTextLinks(_arg_1:TextField, _arg_2:String, _arg_3:MovieClip, _arg_4:Array, _arg_5:int):DisplayObject
        {
            var _local_13:String;
            var _local_14:String;
            var _local_15:String;
            var _local_16:String;
            var _local_17:Array;
            var _local_18:String;
            var _local_19:String;
            var _local_20:int;
            var _local_21:String;
            var _local_22:String;
            var _local_23:Object;
            var _local_24:*;
            var _local_25:*;
            var _local_26:int;
            var _local_27:int;
            var _local_28:int;
            var _local_29:*;
            var _local_30:Rectangle;
            var _local_31:Rectangle;
            var _local_32:MovieClip;
            var _local_33:*;
            var _local_34:String;
            var _local_6:MovieClip = new MovieClip();
            _local_6.name = ("b" + _arg_5);
            var _local_7:* = "$({";
            var _local_8:* = "})$";
            var _local_9:* = '<font color="#';
            var _local_10:* = '">';
            var _local_11:* = "</font>";
            _arg_1.htmlText = _arg_2;
            while (((_arg_1.htmlText.indexOf(_local_7) > -1) && (_arg_1.htmlText.indexOf(_local_8) > -1)))
            {
                _local_13 = _arg_1.htmlText;
                _local_14 = _local_13.substr(0, _local_13.indexOf(_local_7));
                _local_15 = _local_13.substr((_local_13.indexOf(_local_8) + _local_8.length));
                _local_16 = _local_13.substr((_local_13.indexOf(_local_7) + _local_7.length));
                _local_17 = _local_16.substr(0, _local_16.indexOf(_local_8)).split(",");
                _local_18 = _local_17[0];
                _local_19 = _local_17[1];
                _local_19 = _local_19.split("&amp;").join("&");
                _local_20 = _arg_1.text.indexOf(_local_7);
                _local_23 = {};
                switch (_local_18)
                {
                    case "url":
                        _local_22 = _local_19;
                        _local_21 = ((((((_local_9 + "FFFF99") + _local_10) + "<u>") + _local_22) + "</u>") + _local_11);
                        _local_23.callback = this.urlClick;
                        break;
                    case "user":
                        _local_22 = _local_19;
                        _local_21 = ((((_local_9 + "FFFFFF") + _local_10) + _local_22) + _local_11);
                        _local_23.callback = this.pmClick;
                        break;
                    case "item":
                        _local_22 = (("[" + _local_19) + "]");
                        _local_21 = ((((_local_9 + "00CCFF") + _local_10) + _local_22) + _local_11);
                        _local_23.callback = null;
                        break;
                    case "quest":
                        _local_23.sName = _local_17[1];
                        _local_23.QuestID = _local_17[2];
                        _local_23.iLvl = _local_17[3];
                        _local_23.unm = _local_17[4];
                        _local_22 = (("[" + _local_19) + "]");
                        _local_21 = ((((_local_9 + "00CCFF") + _local_10) + _local_22) + _local_11);
                        _local_23.callback = this.rootClass.world.doCTAClick;
                        break;
                };
                _arg_1.htmlText = ((_local_14 + _local_21) + _local_15);
                _local_24 = _local_20;
                _local_25 = ((_local_20 + _local_22.length) - 1);
                _local_26 = _arg_1.getLineIndexOfChar(_local_24);
                _local_27 = _arg_1.getLineIndexOfChar(_local_25);
                _local_28 = _local_26;
                while (_local_28 <= _local_27)
                {
                    if (_local_28 == _local_26)
                    {
                        _local_29 = _arg_1.getCharBoundaries(_local_24);
                    }
                    else
                    {
                        _local_29 = _arg_1.getCharBoundaries(_arg_1.getLineOffset(_local_28));
                    };
                    if (_local_28 == _local_27)
                    {
                        _local_30 = _arg_1.getCharBoundaries(_local_25);
                    }
                    else
                    {
                        _local_30 = _arg_1.getCharBoundaries((_arg_1.getLineOffset((_local_28 + 1)) - 1));
                    };
                    _local_31 = new Rectangle(_local_29.x, _local_29.y, ((_local_30.x - _local_29.x) + _local_30.width), ((_local_30.y - _local_29.y) + _local_30.height));
                    _local_32 = new MovieClip();
                    _local_32.graphics.beginFill(52479);
                    _local_32.graphics.drawRect(0, 0, _local_31.width, _local_31.height);
                    _local_32.graphics.endFill();
                    _local_33 = _local_6.addChild(_local_32);
                    _local_33.alpha = 0;
                    _local_33.x = (_arg_1.x + _local_29.x);
                    _local_33.y = (_arg_1.y + _local_29.y);
                    for (_local_34 in _local_23)
                    {
                        if (_local_34 != "callback")
                        {
                            _local_33[_local_34] = _local_23[_local_34];
                        };
                    };
                    _local_33.str = _local_19;
                    _local_33.buttonMode = true;
                    _local_33.addEventListener(MouseEvent.CLICK, _local_23.callback, false, 0, true);
                    _local_28++;
                };
            };
            var _local_12:* = new uiTextLine();
            _local_12.ti.htmlText = this.tl.ti.htmlText;
            _local_12.ti.autoSize = "left";
            _local_12.ti.multiline = true;
            MovieClip(_local_12).mouseEnabled = false;
            MovieClip(_local_12).mouseChildren = false;
            _local_12.name = "bmp";
            if (_local_6.numChildren > 0)
            {
                _local_6.swapChildren(_local_6.getChildAt(0), _local_6.addChildAt(_local_12, 0));
            }
            else
            {
                _local_6.addChild(_local_12);
            };
            _arg_4.push(_arg_5);
            return (_arg_3.addChild(_local_6));
        }

        private function pmClick(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            if (_arg_1.shiftKey)
            {
                _local_2 = (_arg_1.currentTarget as MovieClip);
                this.openPMsg(_local_2.str);
            }
            else
            {
                this.rootClass.world.onWalkClick();
            };
        }

        private function urlClick(_arg_1:MouseEvent):void
        {
            var _local_2:* = (_arg_1.currentTarget as MovieClip);
            navigateToURL(new URLRequest(_local_2.str), "_blank");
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
            _local_5 = this.rootClass.stripMarks(_local_5);
            _local_5 = this.rootClass.stripDuplicateVowels(_local_5);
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
            _local_5 = this.rootClass.stripDuplicateVowels(this.removeHTML(this.cleanStr(_arg_1.toLowerCase())));
            _local_5 = this.rootClass.stripWhiteStrict(_local_5);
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
            var _local_8:Boolean;
            var _local_9:int;
            var _local_10:*;
            var _local_11:Object;
            var _local_12:String;
            var _local_13:Array;
            var _local_14:int;
            var _local_15:String;
            if (this.rootClass.litePreference.data.bChatFilter)
            {
                if (((this.rootClass.litePreference.data.dOptions["disRed"]) && (_arg_1 == "warning")))
                {
                    _local_8 = true;
                    if (_arg_2.indexOf("You are out of range!") > -1)
                    {
                        _local_8 = false;
                    }
                    else
                    {
                        if (_arg_2.indexOf("is not ready yet.") > -1)
                        {
                            _local_8 = false;
                        }
                        else
                        {
                            if (_arg_2.indexOf("No target selected!") > -1)
                            {
                                _local_8 = false;
                            }
                            else
                            {
                                if (_arg_2.indexOf("Not enough mana!") > -1)
                                {
                                    _local_8 = false;
                                };
                            };
                        };
                    };
                    if (!_local_8)
                    {
                        return;
                    };
                };
            };
            var _local_7:Boolean;
            if (((!(this.ignoreList.data.users == null)) && (this.ignoreList.data.users.indexOf(_arg_3) > -1)))
            {
                return;
            };
            if (_arg_3 != "SERVER")
            {
                _local_9 = 0;
                _local_10 = this.rootClass.stripWhite(_arg_2.toLowerCase());
                _local_11 = this.nuProfanityCheck(_arg_2.toLowerCase());
                if (((!(_arg_3.toLowerCase() == this.rootClass.sfc.myUserName)) && (_arg_6 == 0)))
                {
                    _local_12 = _arg_2.replace(new RegExp("[^a-z]", "gi"), "");
                    if (this.strContains(_local_12.toLowerCase(), ["aqwtrade", "qwtrade", "qwtrde", "qwtrd", "aqwtrad", "aqwtrde", "aqwtrd", "edartwqa", "aqwpirate", "aqwolf"]))
                    {
                        return;
                    };
                    if (((this.strContains(_local_10, this.illegalStrings)) || (this.strContains(_local_10, this.unsendable))))
                    {
                        _local_9 = 1;
                    };
                    _local_10 = this.rootClass.stripWhiteStrict(_arg_2.toLowerCase());
                    if (this.strContains(_local_10, ["email", "password"]))
                    {
                        _local_9 = 1;
                    };
                    if (((_arg_1 == "whisper") && (this.modWhisperCheck(_arg_2) > 0)))
                    {
                        _local_7 = true;
                    };
                    if (_local_9)
                    {
                        return;
                    };
                };
                if (((_local_11.code) && (this.rootClass.uoPref.bProf)))
                {
                    _arg_2 = this.maskStringBetween(_arg_2, _local_11.indeces);
                };
                if (!this.rootClass.uoPref.bProf)
                {
                    _local_11 = this.nuProfanityCheck(_arg_2.toLowerCase(), true);
                    if (_local_11.code)
                    {
                        _arg_2 = this.maskStringBetween(_arg_2, _local_11.indeces);
                    };
                };
                _arg_2 = this.forceRemove(_arg_2);
            };
            this.startWindowTimer();
            if (((_arg_3.toLowerCase() == this.rootClass.sfc.myUserName) && (this.rootClass.world.myAvatar.objData.intActivationFlag == 1)))
            {
                this.pushMsg("warning", "Confirm your email at https://account.aq.com/ to protect your account and remove this message. ", "SERVER", "", 0);
            };
            if (this.isChannel(_arg_1))
            {
                if (_arg_1 == "zone")
                {
                    _arg_3 = this.rootClass.strToProperCase(_arg_3);
                    if (((_arg_3 == "Eienyuki") && (_arg_6 == 1)))
                    {
                        this.popBubble("u:yorumi", ("Eienyuki: " + _arg_2), _arg_1);
                    }
                    else
                    {
                        this.popBubble(("u:" + _arg_3), _arg_2, _arg_1);
                    };
                };
                this.checkFieldsVPos();
                this.syncFields();
                _local_13 = [_arg_1, _arg_2, _arg_3, _arg_4, _arg_5, this.msgID, (('<font size="11" style="font-family:Arial;">' + this.format_time()) + "</font> ")];
                this.html2Fields(this.fmtLine(_local_13, this.t1Ts), "+=", _arg_1, this.msgID);
                this.chatArray.push(_local_13);
                this.msgID++;
                if (this.chatArray.length > this.lineLimit)
                {
                    _local_14 = (this.chatArray.length - this.lineLimit);
                    this.chatArray.splice(0, _local_14);
                    this.t1Arr.splice(0, _local_14);
                };
                this.setFieldsVPos();
                this.writeText(this.panelIndex);
            };
            if (_local_7)
            {
                this.pushMsg("warning", (("<font color='#FFFFFF'>" + _arg_3) + "</font> IS NOT A MODERATOR.  DO NOT GIVE ACCOUNT INFORMATION TO OTHER PLAYERS."), "SERVER", "", 0);
                _local_15 = (("<font color='#FF0000'>WARNING</font><br/><font color='#FFFFFF'>" + _arg_3.toUpperCase()) + "</font><font color='#FFFFFF'> IS NOT A MODERATOR.<br/>Do not give account information to other players.<font>");
                _local_15 = (_local_15 + "<br/><a href='event:link::https://aq.com/safety.asp'><font color='#66CCFF'><u>Click here</u></font></a> to learn more.");
                this.rootClass.ui.ToolTip.openWith({
                    "str":_local_15,
                    "lowerright":true,
                    "invert":true,
                    "closein":10000
                });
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
            _local_2 = ((" " + this.removeHTML(this.cleanStr(_arg_1.toLowerCase()))) + " ");
            _local_2 = this.rootClass.stripMarks(_local_2);
            _local_2 = this.rootClass.stripDuplicateVowels(_local_2);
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
            _local_2 = this.rootClass.stripDuplicateVowels(this.removeHTML(this.cleanStr(_arg_1.toLowerCase())));
            _local_2 = this.rootClass.stripWhiteStrict(_local_2);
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
            _local_2 = this.rootClass.stripDuplicateVowels(this.removeHTML(this.cleanStr(_arg_1.toLowerCase())));
            _local_2 = this.rootClass.stripWhiteStrictB(_local_2);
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
                if (this.legalCharsStrict.indexOf(_arg_1.charAt(_local_7)) > -1)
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

        public function modWhisperCheck(_arg_1:String):int
        {
            var _local_3:String;
            var _local_2:String = this.rootClass.stripWhiteStrict(this.removeHTML(_arg_1.toLowerCase()));
            for each (_local_3 in this.modWhisperCheckList)
            {
                if (_local_2.indexOf(_local_3) > -1)
                {
                    return (1);
                };
            };
            return (0);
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
            while (_local_2 < this.unsendable.length)
            {
                if (_arg_1.toLowerCase().indexOf(this.unsendable[_local_2]) > -1)
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        public function isIgnored(_arg_1:String):Boolean
        {
            return (this.ignoreList.data.users.indexOf(_arg_1.toLowerCase()) >= 0);
        }

        public function ignore(strName:String):void
        {
            var mc:* = undefined;
            if (this.ignoreList.data.users.indexOf(strName.toLowerCase()) == -1)
            {
                this.ignoreList.data.users.push(strName.toLowerCase());
                try
                {
                    this.ignoreList.flush();
                }
                catch(e:Error)
                {
                    trace(("[Chat] ERR ignore: ignoreList flush: " + e.message));
                };
                mc = this.rootClass.world.getAvatarByUserName(strName.toLowerCase());
                if (mc != null)
                {
                    mc.pMC.ignore.visible = true;
                };
                this.rootClass.sfc.sendXtMessage("zm", "cmd", ["ignoreList", this.ignoreList.data.users], "str", 1);
            };
            try
            {
                if (this.rootClass.ui.mcOFrame.fData.typ == "userListIgnore")
                {
                    this.rootClass.ui.mcOFrame.update();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function unignore(strName:String):void
        {
            var uind:* = this.ignoreList.data.users.indexOf(strName.toLowerCase());
            while (uind > -1)
            {
                this.ignoreList.data.users.splice(uind, 1);
                uind = this.ignoreList.data.users.indexOf(strName.toLowerCase());
            };
            try
            {
                this.ignoreList.flush();
            }
            catch(e:Error)
            {
                trace(("[Chat] ERR unignore: ignoreList flush: " + e.message));
            };
            var mc:* = this.rootClass.world.getAvatarByUserName(strName.toLowerCase());
            if (mc != null)
            {
                mc.pMC.ignore.visible = false;
            };
            this.rootClass.sfc.sendXtMessage("zm", "cmd", ["ignoreList", this.ignoreList.data.users], "str", 1);
            try
            {
                if (this.rootClass.ui.mcOFrame.fData.typ == "userListIgnore")
                {
                    this.rootClass.ui.mcOFrame.update();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function muteMe(_arg_1:int):void
        {
            var _local_2:Date = new Date();
            this.mute.ts = Number(_local_2.getTime());
            this.mute.cd = _arg_1;
            this.mute.timer.delay = _arg_1;
            this.mute.timer.start();
            this.pushMsg("warning", "You have been muted! Chat privileges are temporarily revoked.", "SERVER", "", 0);
        }

        public function unmuteMe(_arg_1:Event=null):void
        {
            this.mute.ts = 0;
            this.mute.cd = 0;
            this.mute.timer.reset();
            this.pushMsg("server", "You have been unmuted.  Chat privileges are restored.", "SERVER", "", 0);
        }

        public function amIMute():Boolean
        {
            var _local_2:Date;
            var _local_3:Number;
            var _local_1:Boolean;
            if (this.mute.ts > 0)
            {
                _local_2 = new Date();
                _local_3 = _local_2.getTime();
                if ((_local_3 - this.mute.ts) >= this.mute.cd)
                {
                    this.mute.ts = 0;
                    this.mute.cd = 0;
                }
                else
                {
                    _local_1 = true;
                };
            };
            return (_local_1);
        }

        public function isChannel(_arg_1:String):Boolean
        {
            var _local_2:*;
            for (_local_2 in this.chn)
            {
                if (_local_2.toLowerCase() == _arg_1.toLowerCase())
                {
                    return (true);
                };
            };
            return (false);
        }

        private function isMyModHandle(_arg_1:String):Boolean
        {
            if (((_arg_1.split("-")[0] == "Moderator") && (int((_arg_1.split("-")[1] == this.rootClass.world.modID)))))
            {
                return (true);
            };
            return (false);
        }


    }
}//package 

// _SafeStr_1 = "goto" (String#5678)


