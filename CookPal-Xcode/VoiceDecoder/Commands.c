#include "Commands.h"
#include <pocketsphinx.h>
#include <stdlib.h>
#include <limits.h>
#include <string.h>

char *cookpal_command(const char *model, const char *dictionary, const char *keywords,
                      const int16_t *samples, size_t count) {
    if (!samples || count < 3200) return NULL;
    ps_config_t *config = ps_config_init(NULL);
    if (!config) return NULL;
    ps_config_set_str(config, "loglevel", "ERROR");
    ps_config_set_str(config, "hmm", model);
    ps_config_set_str(config, "dict", dictionary);
    ps_config_set_str(config, "kws", keywords);
    ps_decoder_t *decoder = ps_init(config);
    ps_config_free(config);
    if (!decoder) return NULL;
    char *command = NULL;
    if (ps_start_utt(decoder) == 0 &&
        ps_process_raw(decoder, samples, count, 0, 0) >= 0 &&
        ps_end_utt(decoder) == 0) {
        const char *best = NULL;
        int best_score = INT_MIN;
        for (ps_seg_t *seg = ps_seg_iter(decoder); seg; seg = ps_seg_next(seg)) {
            int score = ps_seg_prob(seg, NULL, NULL, NULL);
            if (score > best_score) {
                best_score = score;
                best = ps_seg_word(seg);
            }
        }
        if (best) command = strdup(best);
    }
    ps_free(decoder);
    return command;
}
