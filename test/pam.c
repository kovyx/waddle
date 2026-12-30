// Asks a distro's password rules about a password the way Quickshell does.  pam RULES USER PASSWORD
#include <security/pam_appl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int talk(int n, const struct pam_message **m, struct pam_response **r, void *pw) {
    *r = calloc(n, sizeof **r);
    for (int i = 0; i < n; i++) if (m[i]->msg_style == PAM_PROMPT_ECHO_OFF) (*r)[i].resp = strdup(pw);
    return PAM_SUCCESS;
}
int main(int c, char **v) {
    struct pam_conv conv = { talk, v[3] }; pam_handle_t *h = NULL;
    int r = pam_start_confdir(v[1], v[2], &conv, "/etc/pam.d", &h);
    if (r == PAM_SUCCESS) r = pam_authenticate(h, 0);
    printf("%s\n", r == PAM_SUCCESS ? "open" : "closed"); return r != PAM_SUCCESS;
}
