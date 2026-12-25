<?php

namespace Tests\Feature;

use App\Models\GameSession;
use App\Models\GameSetting;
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
            'password' => Hash::make('TestingPassword123'),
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
            'access_level' => 0,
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
            'access_level' => 40,
        ]);
    }

    public function test_suspending_a_player_revokes_their_game_sessions(): void
    {
        $owner = $this->makeUser(100);
        $player = $this->makeUser();

        GameSession::create([
            'user_id' => $player->id,
            'token_hash' => hash('sha256', 'session-token-for-test'),
            'expires_at' => now()->addHours(8),
            'last_seen_at' => now(),
        ]);

        $this->actingAs($owner)
            ->put('/admin/players/'.$player->id, [
                'username' => $player->username,
                'email' => $player->email,
                'is_active' => '0',
            ])
            ->assertRedirect('/admin/players/'.$player->id.'/edit');

        $this->assertDatabaseHas('users', ['id' => $player->id, 'is_active' => 0]);
        $this->assertDatabaseMissing('game_sessions', ['user_id' => $player->id]);
    }

    public function test_inactive_staff_account_cannot_open_staff_dashboard(): void
    {
        $administrator = $this->makeUser(60, false);

        $this->actingAs($administrator)
            ->get('/admin')
            ->assertRedirect('/login');
    }

    public function test_administrator_can_save_client_settings_used_by_the_http_api(): void
    {
        $administrator = $this->makeUser(60);

        $settings = [
            'title' => 'Saerune QA',
            'client_file' => 'Game4000r10.swf',
            'client_version' => '2.0.0-test',
            'background_file' => 'Generic2.swf',
            'is_eu' => '0',
            'assets_file' => 'Assets_20261124.swf',
            'game_menu_file' => 'dynamic-gameMenu-17Jan22.swf',
            'book_file' => '',
            'map_ui_file' => 'interface/worldmap.swf',
            'max_bag_slots' => '35',
            'max_bank_slots' => '100',
            'max_house_slots' => '20',
            'max_friends' => '75',
            'max_loadout_slots' => '6',
            'book_lore_json' => '{}',
            'travel_map_json' => '{"maps":[]}',
        ];

        $this->actingAs($administrator)
            ->put('/admin/settings', ['settings' => $settings])
            ->assertRedirect('/admin/settings');

        $this->assertDatabaseHas('game_settings', [
            'key' => 'client_version',
            'value' => '2.0.0-test',
        ]);

        $this->getJson('/api/data/clientvars')
            ->assertOk()
            ->assertJsonPath('sVersion', '2.0.0-test')
            ->assertJsonPath('gMenu', 'dynamic-gameMenu-17Jan22.swf')
            ->assertJsonPath('sMap', 'interface/worldmap.swf')
            ->assertJsonPath('iMaxBankSlots', 100);
    }

    public function test_invalid_json_cannot_be_saved_as_game_data(): void
    {
        $administrator = $this->makeUser(60);

        $this->actingAs($administrator)
            ->from('/admin/settings')
            ->put('/admin/settings', [
                'settings' => [
                    'title' => 'Saerune',
                    'client_file' => 'Game4000r10.swf',
                    'client_version' => '1.0.0',
                    'background_file' => 'Generic2.swf',
                    'assets_file' => 'Assets_20261124.swf',
                    'game_menu_file' => 'dynamic-gameMenu-17Jan22.swf',
                    'max_bag_slots' => '30',
                    'max_bank_slots' => '40',
                    'max_house_slots' => '20',
                    'max_friends' => '50',
                    'max_loadout_slots' => '5',
                    'book_lore_json' => '{not-json}',
                    'travel_map_json' => '{"maps":[]}',
                ],
            ])
            ->assertSessionHasErrors('settings.book_lore_json');

        $this->assertDatabaseMissing('game_settings', ['key' => 'book_lore_json']);
    }

    public function test_game_login_returns_expected_client_fields_and_hashes_the_session_token(): void
    {
        $player = $this->makeUser();

        GameServer::create([
            'name' => 'Development Realm',
            'host' => '127.0.0.1',
            'port' => 5588,
            'is_enabled' => true,
            'is_online' => false,
            'display_order' => 0,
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

        $plainToken = $response->json('login.sToken');

        $this->assertIsString($plainToken);
        $this->assertSame(64, strlen($plainToken));
        $this->assertDatabaseHas('game_sessions', [
            'user_id' => $player->id,
            'token_hash' => hash('sha256', $plainToken),
        ]);
        $this->assertDatabaseMissing('game_sessions', [
            'user_id' => $player->id,
            'token_hash' => $plainToken,
        ]);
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

        $this->assertDatabaseMissing('game_sessions', ['user_id' => $player->id]);
    }

    public function test_disabled_realm_cannot_be_marked_online_in_its_saved_configuration(): void
    {
        $administrator = $this->makeUser(60);

        $this->actingAs($administrator)
            ->post('/admin/servers', [
                'name' => 'Test Realm',
                'host' => '127.0.0.1',
                'port' => 5588,
                'is_enabled' => '0',
                'is_online' => '1',
                'maintenance_message' => 'Testing',
                'display_order' => 1,
            ])
            ->assertRedirect('/admin/servers');

        $this->assertDatabaseHas('game_servers', [
            'name' => 'Test Realm',
            'is_enabled' => 0,
            'is_online' => 0,
        ]);
    }
}
