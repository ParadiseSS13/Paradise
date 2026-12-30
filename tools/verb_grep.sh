# This allows you to get for all verb calls to track the direct inputs to make sure they get sanitised
grep  "/proc/\|/verb/\|VERB(" -r code | grep "as text\|as message\|as key\|as password"
