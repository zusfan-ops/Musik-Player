<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\M3uSource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

class PwaMediaController extends Controller
{
    private const JELLYFIN_URL = 'https://film.hallosemarang.com';
    private const JELLYFIN_API_KEY = '84984496841f4b2f942ce87f7a8e9c5f';
    private const JELLYFIN_USER_ID = 'cebe0f7a74b54354846fa7befbc474fe';
    private const GITHUB_M3U_API = 'https://api.github.com/repos/zusfan-ops/Musik-Player/contents/m3u?ref=main';

    public function jellyfinMovies(): JsonResponse
    {
        $movies = Cache::remember('pwa_jellyfin_movies_v1', 300, function () {
            try {
                $res = Http::timeout(10)
                    ->withHeaders([
                        'X-Emby-Token' => self::JELLYFIN_API_KEY,
                        'Accept' => 'application/json',
                    ])
                    ->get(self::JELLYFIN_URL . '/Users/' . self::JELLYFIN_USER_ID . '/Items', [
                        'IncludeItemTypes' => 'Movie',
                        'Recursive' => 'true',
                        'Fields' => 'Overview,ProductionYear,RunTimeTicks,Genres',
                        'SortBy' => 'DateCreated',
                        'SortOrder' => 'Descending',
                        'Limit' => '60',
                    ]);

                if (!$res->successful()) {
                    return [];
                }

                $items = $res->json('Items');
                if (!is_array($items)) {
                    return [];
                }

                return collect($items)
                    ->filter(fn ($it) => is_array($it) && !empty($it['Id']) && !empty($it['Name']))
                    ->map(function (array $it) {
                        $id = (string) $it['Id'];
                        $ticks = (int) ($it['RunTimeTicks'] ?? 0);
                        $mins = $ticks > 0 ? (int) round($ticks / 600000000) : 0;

                        return [
                            'id' => $id,
                            'title' => (string) $it['Name'],
                            'year' => isset($it['ProductionYear']) ? (string) $it['ProductionYear'] : '',
                            'runtime' => $mins > 0 ? $mins . ' mnt' : '',
                            'genres' => is_array($it['Genres'] ?? null) ? array_values($it['Genres']) : [],
                            'overview' => (string) ($it['Overview'] ?? ''),
                            'poster_url' => '/api/v1/pwa/jellyfin/image/' . $id,
                            'stream_url' => '/api/v1/pwa/jellyfin/stream/' . $id,
                        ];
                    })
                    ->values()
                    ->all();
            } catch (\Throwable) {
                return [];
            }
        });

        return response()->json(['data' => $movies]);
    }

    public function jellyfinImage(string $itemId): Response|JsonResponse
    {
        if (!preg_match('/^[a-fA-F0-9]{16,64}$/', $itemId)) {
            return response()->json(['message' => 'Invalid item ID.'], 400);
        }

        try {
            $res = Http::timeout(8)
                ->withHeaders(['X-Emby-Token' => self::JELLYFIN_API_KEY])
                ->get(self::JELLYFIN_URL . '/Items/' . $itemId . '/Images/Primary', [
                    'maxWidth' => 420,
                    'quality' => 85,
                ]);

            if (!$res->successful()) {
                return response()->json(['message' => 'Poster not found.'], 404);
            }

            $contentType = $res->header('Content-Type') ?: 'image/jpeg';

            return response($res->body(), 200, [
                'Content-Type' => $contentType,
                'Cache-Control' => 'public, max-age=86400',
            ]);
        } catch (\Throwable) {
            return response()->json(['message' => 'Failed to load poster.'], 502);
        }
    }

    public function jellyfinStream(string $itemId): RedirectResponse|JsonResponse
    {
        if (!preg_match('/^[a-fA-F0-9]{16,64}$/', $itemId)) {
            return response()->json(['message' => 'Invalid item ID.'], 400);
        }

        $url = self::JELLYFIN_URL . '/Videos/' . $itemId . '/stream.mp4?static=true&api_key=' . self::JELLYFIN_API_KEY;

        return redirect()->away($url);
    }

    public function m3uPlaylists(): JsonResponse
    {
        $backendSources = M3uSource::query()
            ->published()
            ->orderByDesc('updated_at')
            ->get()
            ->map(fn (M3uSource $src) => [
                'id' => 'db:' . $src->id,
                'name' => $src->name,
                'category' => $src->category ?: 'Playlist TV',
                'source' => 'server',
            ])
            ->all();

        $githubSources = Cache::remember('pwa_github_m3u_list_v1', 300, function () {
            try {
                $res = Http::timeout(10)
                    ->withHeaders([
                        'Accept' => 'application/vnd.github+json',
                        'User-Agent' => 'MediaCenter-PWA',
                    ])
                    ->get(self::GITHUB_M3U_API);

                if (!$res->successful()) {
                    return [];
                }

                $items = $res->json();
                if (!is_array($items)) {
                    return [];
                }

                return collect($items)
                    ->filter(function ($it) {
                        if (!is_array($it) || ($it['type'] ?? '') !== 'file') {
                            return false;
                        }
                        $name = strtolower((string) ($it['name'] ?? ''));

                        return str_ends_with($name, '.m3u') || str_ends_with($name, '.m3u8');
                    })
                    ->map(function (array $it) {
                        $rawName = (string) $it['name'];
                        $label = preg_replace('/\.(m3u8?|M3U8?)$/', '', $rawName) ?: $rawName;
                        $label = str_replace(['_', '-'], ' ', $label);

                        return [
                            'id' => 'gh:' . $rawName,
                            'name' => ucwords(trim($label)),
                            'category' => 'GitHub M3U',
                            'source' => 'github',
                        ];
                    })
                    ->values()
                    ->all();
            } catch (\Throwable) {
                return [];
            }
        });

        return response()->json([
            'data' => array_values(array_merge($backendSources, $githubSources)),
        ]);
    }

    public function m3uChannels(Request $request): JsonResponse
    {
        $id = trim((string) $request->query('id', ''));
        if ($id === '') {
            return response()->json(['message' => 'Parameter id wajib diisi.'], 422);
        }

        $content = '';

        if (str_starts_with($id, 'db:')) {
            $dbId = (int) substr($id, 3);
            $src = M3uSource::query()->published()->find($dbId);
            if (!$src) {
                return response()->json(['message' => 'Playlist tidak ditemukan.'], 404);
            }
            if ($src->source_type === 'file' && $src->file_path && Storage::disk('local')->exists($src->file_path)) {
                $content = (string) Storage::disk('local')->get($src->file_path);
            } elseif ($src->source_url && str_starts_with($src->source_url, 'https://')) {
                try {
                    $res = Http::timeout(10)->get($src->source_url);
                    if ($res->successful()) {
                        $content = $res->body();
                    }
                } catch (\Throwable) {
                    $content = '';
                }
            }
        } elseif (str_starts_with($id, 'gh:')) {
            $fileName = substr($id, 3);
            if (!preg_match('/^[a-zA-Z0-9._\- ]+\.(m3u8?|M3U8?)$/', $fileName)) {
                return response()->json(['message' => 'Nama file M3U tidak valid.'], 400);
            }
            $content = Cache::remember('pwa_gh_m3u_content_' . md5($fileName), 300, function () use ($fileName) {
                try {
                    $url = 'https://raw.githubusercontent.com/zusfan-ops/Musik-Player/main/m3u/' . rawurlencode($fileName);
                    $res = Http::timeout(10)->get($url);

                    return $res->successful() ? $res->body() : '';
                } catch (\Throwable) {
                    return '';
                }
            });
        } else {
            return response()->json(['message' => 'Format id playlist tidak valid.'], 400);
        }

        return response()->json([
            'data' => $this->parseM3u($content),
        ]);
    }

    public function youtubeSearch(Request $request): JsonResponse
    {
        $query = trim((string) $request->query('q', 'Musik Pop Indonesia Terbaru'));
        if ($query === '') {
            $query = 'Musik Pop Indonesia Terbaru';
        }

        $cacheKey = 'pwa_yt_search_' . md5(strtolower($query));
        $videos = Cache::remember($cacheKey, 600, function () use ($query) {
            try {
                $res = Http::timeout(10)
                    ->withHeaders([
                        'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
                        'Accept-Language' => 'id-ID,id;q=0.9,en-US;q=0.8,en;q=0.7',
                    ])
                    ->get('https://www.youtube.com/results', ['search_query' => $query]);

                if (!$res->successful()) {
                    return [];
                }

                $html = $res->body();
                if (!preg_match('/var ytInitialData = (\{.+?\});<\/script>/s', $html, $matches)) {
                    return [];
                }

                $json = json_decode($matches[1], true);
                if (!is_array($json)) {
                    return [];
                }

                $contents = $json['contents']['twoColumnSearchResultsRenderer']['primaryContents']['sectionListRenderer']['contents'] ?? [];
                $results = [];

                foreach ($contents as $section) {
                    $items = $section['itemSectionRenderer']['contents'] ?? [];
                    foreach ($items as $item) {
                        $vr = $item['videoRenderer'] ?? null;
                        if (!is_array($vr) || empty($vr['videoId'])) {
                            continue;
                        }
                        $vid = (string) $vr['videoId'];
                        if (!preg_match('/^[a-zA-Z0-9_-]{6,20}$/', $vid)) {
                            continue;
                        }
                        $title = (string) ($vr['title']['runs'][0]['text'] ?? 'YouTube Video');
                        $author = (string) ($vr['ownerText']['runs'][0]['text'] ?? 'YouTube');
                        $duration = (string) ($vr['lengthText']['simpleText'] ?? '');
                        $results[] = [
                            'video_id' => $vid,
                            'title' => $title,
                            'author' => $author,
                            'duration' => $duration,
                            'thumbnail' => 'https://i.ytimg.com/vi/' . $vid . '/hqdefault.jpg',
                        ];
                        if (count($results) >= 24) {
                            break 2;
                        }
                    }
                }

                return $results;
            } catch (\Throwable) {
                return [];
            }
        });

        return response()->json(['data' => $videos]);
    }

    /**
     * @return array<int, array<string, string>>
     */
    private function parseM3u(string $content): array
    {
        if (trim($content) === '') {
            return [];
        }

        $lines = preg_split('/\r\n|\r|\n/', $content) ?: [];
        $channels = [];
        $currentTitle = '';
        $currentGroup = 'Umum';
        $currentLogo = '';

        foreach ($lines as $rawLine) {
            $line = trim($rawLine);
            if ($line === '') {
                continue;
            }
            if (str_starts_with($line, '#EXTINF:')) {
                if (preg_match('/group-title="([^"]*)"/i', $line, $gm)) {
                    $currentGroup = trim($gm[1]) ?: 'Umum';
                } else {
                    $currentGroup = 'Umum';
                }
                if (preg_match('/tvg-logo="([^"]*)"/i', $line, $lm)) {
                    $currentLogo = trim($lm[1]);
                } else {
                    $currentLogo = '';
                }
                $commaPos = strrpos($line, ',');
                $currentTitle = $commaPos !== false ? trim(substr($line, $commaPos + 1)) : 'Channel';
                continue;
            }
            if (str_starts_with($line, '#')) {
                continue;
            }
            if (preg_match('/^https?:\/\//i', $line)) {
                $channels[] = [
                    'title' => $currentTitle !== '' ? $currentTitle : 'Stream',
                    'group' => $currentGroup,
                    'logo' => $currentLogo,
                    'url' => $line,
                ];
                $currentTitle = '';
                $currentLogo = '';
                if (count($channels) >= 250) {
                    break;
                }
            }
        }

        return $channels;
    }
}
