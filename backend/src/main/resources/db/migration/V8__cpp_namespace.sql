-- Keep the include directives first in full programs.
update practice_contents
set code = replace(
    case when content_type = 'SNIPPET' then
        replace(code, '#include <vector>', '#include <vector>
using namespace std;')
    else
        'using namespace std;

' || code
    end,
    'std::', ''
)
where active and language_id = (select id from programming_languages where slug = 'cpp');
