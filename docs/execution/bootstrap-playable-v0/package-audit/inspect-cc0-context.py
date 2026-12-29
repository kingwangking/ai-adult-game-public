import os, re, sys
root=sys.argv[1]
for rel in ['entities/enemies/g08/g08_training_sling.tres.remap','scripts/state_machine/icons/StateInputListener.svg.import']:
    p=os.path.join(root,rel)
    data=open(p,'rb').read()
    print(f'{rel}\tbytes={len(data)}\tsha256='+__import__('hashlib').sha256(data).hexdigest())
    text=data.decode('ascii','replace')
    for m in re.finditer(r'(?i)CC0|CC-BY|Creative Commons', text):
        left=text[max(0,m.start()-16):m.start()]
        right=text[m.end():m.end()+16]
        def cls(s):
            if not s: return 'boundary'
            if s[-1:].isalnum() or s[-1:] in '_-': return 'adjacent-alphanumeric-or-id-delimiter'
            return 'separator'
        print(f'  match_category={m.group(0).upper()} offset={m.start()} left_adjacent={cls(left)} right_adjacent={cls(right)}')
