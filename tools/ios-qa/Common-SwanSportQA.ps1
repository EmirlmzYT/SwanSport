$ErrorActionPreference = 'Stop'
$SwanRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path

function Get-SwanQAContainers {
    $endpoint = docker context inspect --format '{{json .Endpoints.docker.Host}}'
    if ($LASTEXITCODE -ne 0 -or $endpoint -notmatch '^("npipe:|"unix:)') {
        throw 'Yerel Docker context gerekli.'
    }
    $ids = @(docker ps -aq --filter 'label=com.supabase.cli.project=ss002qb')
    if ($LASTEXITCODE -ne 0 -or -not $ids.Count) { throw 'Mevcut ss002qb konteynerleri bulunamadı.' }
    $items = @(docker inspect @ids | ConvertFrom-Json)
    foreach ($item in $items) {
        if ($item.Config.Labels.'com.docker.compose.project' -ne 'ss002qb') {
            throw 'Docker proje etiketi uyuşmuyor.'
        }
    }
    $db = $items | Where-Object Name -eq '/supabase_db_ss002qb'
    if (-not $db -or -not ($db.Mounts | Where-Object Name -eq 'supabase_db_ss002qb')) {
        throw 'Beklenen kalıcı veritabanı volume bulunamadı.'
    }
    return $items
}

function Get-SwanQABaseline {
    $null = Get-SwanQAContainers
    $query = @'
select json_build_object(
  'club', c.name,
  'active_athletes', (select count(*) from public.athletes a where a.club_id=c.id and a.status='active'),
  'teams', (select count(*) from public.teams t where t.club_id=c.id),
  'rosters', (select json_agg(json_build_object('team',t.name,'count',
    (select count(*) from public.team_memberships m where m.team_id=t.id)) order by t.name)
    from public.teams t where t.club_id=c.id),
  'guardian_links', (select count(*) from public.guardians g join public.athletes a on a.id=g.athlete_id where a.club_id=c.id)
) from public.clubs c where c.name='SS003 Test Akademisi';
'@
    $json = $query | docker exec -i supabase_db_ss002qb psql -U postgres -d postgres -v ON_ERROR_STOP=1 -At
    if ($LASTEXITCODE -ne 0 -or -not $json) { throw 'SS003 salt okunur sorgusu başarısız.' }
    $baseline = $json | ConvertFrom-Json
    if ($baseline.active_athletes -ne 20 -or $baseline.teams -ne 2 -or
        @($baseline.rosters | Where-Object count -eq 10).Count -ne 2) {
        throw 'SS003 kadro baseline değerleri beklenenle eşleşmiyor.'
    }
    return $baseline
}

function Get-SwanQAPublicKey {
    $workdir = if ($env:SWANSPORT_SS002QB_WORKDIR) { $env:SWANSPORT_SS002QB_WORKDIR } else {
        Join-Path (Split-Path $SwanRoot -Parent) 'ss002db/tools/local-test-center'
    }
    $raw = & npx.cmd --yes supabase@2.121.0 status --workdir $workdir --output json 2>$null
    if ($LASTEXITCODE -ne 0) { throw 'Yerel Supabase durumu okunamadı.' }
    $status = $raw | ConvertFrom-Json
    if ($status.API_URL -ne 'http://127.0.0.1:59421' -or -not $status.ANON_KEY) {
        throw 'Beklenen yerel QA gateway bulunamadı.'
    }
    return $status.ANON_KEY
}
