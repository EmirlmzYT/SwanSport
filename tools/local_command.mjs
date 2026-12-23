import {spawnSync} from 'node:child_process';

export function windowsBatchLine(command,args) {
 const tokens=[command,...args];
 if(tokens.some(value=>/["&|<>^%!\r\n]/.test(value))) throw Error('Güvensiz Windows komut argümanı reddedildi.');
 return '"'+tokens.map(value=>'"'+value+'"').join(' ')+'"';
}

export function commandSpec(command,args,{platform=process.platform,locate=spawnSync}={}) {
 let executable=command;
 if(platform==='win32' && /\.(cmd|bat)$/.test(command)) {
  const result=locate('where.exe',[command],{encoding:'utf8'});
  executable=result.status===0 ? result.stdout?.split(/\r?\n/).find(Boolean) || command : command;
  return {command:'cmd.exe',args:['/d','/s','/c',windowsBatchLine(executable,args)],verbatim:true};
 }
 return {command:executable,args,verbatim:false};
}

export function localCommand(command,args,options={}) {
 const {stage='command',spawn=spawnSync,...spawnOptions}=options;
 const spec=commandSpec(command,args);
 const result=spawn(spec.command,spec.args,{encoding:'utf8',maxBuffer:32*1024*1024,
  windowsVerbatimArguments:spec.verbatim,...spawnOptions});
 if(result.error||result.status!==0) {
  const code=result.error?.code || (result.status===null ? 'NO_EXIT_CODE' : String(result.status));
  const output=String(result.stderr||result.stdout||'');
  const category=/ENOENT|not recognized|command not found/i.test(output+' '+code) ? 'CLI_NOT_FOUND'
   : /EADDRINUSE|address already in use|port is already allocated|bind.*(?:denied|failed|in use)/i.test(output) ? 'PORT_CONFLICT'
   : /docker.*(?:not running|not found|daemon)|Cannot connect to the Docker daemon/i.test(output) ? 'DOCKER_UNAVAILABLE'
   : /service.*(?:failed|unhealthy)|health check/i.test(output) ? 'SERVICE_START_FAILED' : 'COMMAND_FAILED';
  const ports=[...output.matchAll(/(?:127\.0\.0\.1:|localhost:|port\s+)(\d{2,5})/gi)]
   .map(match=>match[1]).filter((value,index,array)=>array.indexOf(value)===index).slice(0,3);
  throw Error(`${stage}: ${command} başarısız; exit=${code}; neden=${category}${ports.length?'; port='+ports.join(','):''}.`);
 }
 return result.stdout.trim();
}
