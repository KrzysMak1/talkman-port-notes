#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void *load_chromatix(void);

int __system_property_get(const char *key, char *value)
{
    assert(!strcmp(key, "persist.camera.talkman.winltm"));
    const char *mode = getenv("TALKMAN_LTM_TEST");
    strcpy(value, mode ? mode : "");
    return (int)strlen(value);
}

int main(void)
{
    void *data = load_chromatix();
    assert(data && data == load_chromatix());
    assert(fwrite(data, 0xe854, 1, stdout) == 1);
    return 0;
}
