@extends('layouts.app')
@section('title', 'Play')
@section('content')
<section class="page-heading"><div class="eyebrow">ENTER THE REALM</div><h1>Prepare to <em>play.</em></h1><p>The website and HTTP API foundation is in place. The game server and compiled client are separate milestones.</p></section>
<div class="content-panel play-panel"><div class="panel-kicker">GAME CLIENT</div><h2>Client not published yet</h2><p class="muted-paragraph">The loader source and original client source are preserved in the repository. Once the client build and game server are ready, this page will become the entry point to the realm.</p>
    <div class="play-checks"><div><span>○</span><span>Website and account API foundation</span><b class="state-ready">In place</b></div><div><span>○</span><span>Compiled game client in public/gamefiles</span><b>Pending</b></div><div><span>○</span><span>Game server and realm availability</span><b>Pending</b></div></div>
</div>
@endsection
