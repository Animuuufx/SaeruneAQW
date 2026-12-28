<?php

namespace Tests\Feature;

use App\Models\GameServer;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AdminManagementTest extends TestCase
{
    use RefreshDatabase;

    private int $sequence = 0;

    private function makeUser(int $level = 0, bool $active = true): User
    {
        $this->sequence++;

        return User::create([
            'username' => 'tester'.$this->sequence,
            'email' => 'tester'.$this->sequence.'@saerune.test',
            'password' => 'TestingPassword123',
            'access_level' => $level,
            'is_active' => $active,
        ]);
    }

    public function test_moderator_cannot_open_player_management(): void
    {
        $moderator = $this->makeUser(40);

        $this->actingAs($moderator)
            ->get('/admin/players')
            ->assertForbidden();
    }

    public function test_administrator_cannot_assign_staff_access_levels(): void
    {
        $administrator = $this->makeUser(60);
        $player = $this->makeUser();

        $this->actingAs($administrator)
            ->put('/admin/players/'.$player->id, [
                'username' => $player->username,
                'email' => $player->email,
                'is_active' => '1',
                'access_level' => 60,
            ])
            ->assertForbidden();

        $this->assertDatabaseHas('users', [
            'id' => $player->id,
            'Access' => 0,
        ]);
    }

    public function test_owner_can_promote_a_player_to_moderator(): void
    {
        $owner = $this->makeUser(100);
        $player = $this->makeUser();

        $this->actingAs($owner)
            ->put('/admin/players/'.$player->id, [
                'username' => $player->username,
                'email' => $player->email,
                'is_active' => '1',
                'access_level' => 40,
            ])
            ->assertRedirect('/admin/players/'.$player->id.'/edit');

        $this->assertDatabaseHas('users', [
            'id' => $player->id,
            'Access' => 40,
        ]);
    }

    public function test_suspending_a_player_sets_the_legacy_activation_flag_to_zero(): void
    {
        $owner = $this->makeUser(100);
        $player = $this->makeUser();

        $this->actingAs($owner)
            ->put('/admin/players/'.$player->id, [
                'username' => $player->username,
                'email' => $player->email,
                'is_active' => '0',
            ])
            ->assertRedirect('/admin/players/'.$player->id.'/edit');

        $this->assertDatabaseHas('users', [
            'id' => $player->id,
            'ActivationFlag' => 0,
        ]);
    }

    public function test_inactive_staff_account_cannot_open_staff_dashboard(): void
    {
        $administrator = $this->makeUser(60, false);

        $this->actingAs($administrator)
            ->get('/admin')
            ->assertRedirect('/login');
    }

    public function test_administrator_can_update_existing_loader_and_game_settings(): void
    {
        $administrator = $this->makeUser(60);

        $settings = [
            'sTitle' => 'Saerune QA',
            'sFile' => 'Game4000r10.swf',
            'sVersion' => '2.0.0-test',
            'sBG' => 'Generic2.swf',
            'sAssets' => 'Assets_20261124.swf',
            'gMenu' => 'dynamic-gameMenu-17Jan22.swf',
            'sBook' => '',
            'iMaxBagSlots' => '35',
            'iMaxBankSlots' => '100',
            'iMaxHouseSlots' => '20',
            'iMaxFriends' => '75',
            'iMaxLoadoutSlots' => '6',
        ];

        $this->actingAs($administrator)
            ->put('/admin/settings', ['settings' => $settings])
            ->assertRedirect('/admin/settings');

        $this->assertDatabaseHas('settings_login', [
            'name' => 'sVersion',
            'value' => '2.0.0-test',
            'location' => 'loader',
        ]);

        $this->getJson('/api/data/clientvars')
            ->assertOk()
            ->assertJsonPath('sVersion', '2.0.0-test')
            ->assertJsonPath('gMenu', 'dynamic-gameMenu-17Jan22.swf')
            ->assertJsonPath('iMaxBankSlots', 100);
    }

    public function test_game_login_returns_the_hash_expected_by_the_java_emulator(): void
    {
        $player = $this->makeUser();

        GameServer::create([
            'name' => 'Development Realm',
            'host' => '127.0.0.1',
            'port' => 5588,
            'is_enabled' => true,
            'is_online' => true,
            'maintenance_message' => 'Ready',
        ]);

        $response = $this->postJson('/api/login/now', [
            'user' => $player->username,
            'pass' => 'TestingPassword123',
            'option' => '0',
        ]);

        $response->assertOk()
            ->assertJsonPath('login.bSuccess', 1)
            ->assertJsonPath('login.unm', $player->username)
            ->assertJsonPath('login.iAccess', 0)
            ->assertJsonPath('servers.0.sName', 'Development Realm')
            ->assertJsonPath('servers.0.sIP', '127.0.0.1')
            ->assertJsonPath('servers.0.iPort', 5588);

        $returnedToken = $response->json('login.sToken');

        $this->assertSame($player->getAuthPassword(), $returnedToken);
        $this->assertTrue(Hash::check('TestingPassword123', $returnedToken));
        $this->assertSame(60, strlen($returnedToken));
    }

    public function test_game_login_rejects_suspended_accounts(): void
    {
        $player = $this->makeUser(0, false);

        $this->postJson('/api/login/now', [
            'user' => $player->username,
            'pass' => 'TestingPassword123',
            'option' => '0',
        ])
            ->assertOk()
            ->assertJsonPath('login.bSuccess', 0);
    }

    public function test_disabled_legacy_server_is_not_returned_to_the_client(): void
    {
        GameServer::create([
            'name' => 'Disabled Realm',
            'host' => '127.0.0.1',
            'port' => 5588,
            'is_enabled' => false,
            'is_online' => false,
            'maintenance_message' => 'Offline',
        ]);

        $player = $this->makeUser();

        $this->postJson('/api/login/now', [
            'user' => $player->username,
            'pass' => 'TestingPassword123',
        ])
            ->assertOk()
            ->assertJsonPath('login.bSuccess', 1)
            ->assertJsonCount(0, 'servers');
    }

    public function test_registration_creates_a_legacy_user_record(): void
    {
        $this->post('/register', [
            'username' => 'newadventurer',
            'email' => 'newadventurer@saerune.test',
            'password' => 'StrongPassword123',
            'password_confirmation' => 'StrongPassword123',
        ])->assertRedirect('/account');

        $this->assertDatabaseHas('users', [
            'Name' => 'newadventurer',
            'Email' => 'newadventurer@saerune.test',
            'Access' => 1,
            'ActivationFlag' => 5,
            'HouseInfo' => '',
        ]);
    }
}
