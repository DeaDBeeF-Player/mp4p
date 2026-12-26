//
//  ParserTests.m
//  MP4P
//
//  Created by Oleksiy Yakovenko on 27/12/2016.
//  Copyright © 2016 Oleksiy Yakovenko. All rights reserved.
//

#import <XCTest/XCTest.h>
#import <mp4p/mp4p.h>

@interface ParserTests : XCTestCase

@end

@implementation ParserTests

- (void)setUp {
    [super setUp];
}

- (void)tearDown {
    [super tearDown];
}

- (void)test_findSample20PosInSimpleStreamWith1000ByteChunks_GivesPosition20000 {
    mp4p_stsc_entry_t entry = {
        1,1,1
    };
    mp4p_stsc_entry_t entries[1] = { entry };

    mp4p_stsc_t stsc = {
        .number_of_entries = 1,
        .entries = entries
    };

    mp4p_atom_t stsc_atom = {
        .type = "stsc",
        .data = &stsc
    };

    mp4p_stco_entry_t stco_entries[1] = {
        {.offset = 0}
    };

    mp4p_stco_t stco = {
        .number_of_entries = 1,
        .entries = stco_entries
    };

    mp4p_atom_t stco_atom = {
        .type = "stco",
        .data = &stco,
        .next = &stsc_atom
    };

    mp4p_stsz_t stsz = {
        .sample_size = 1000,
        .number_of_entries = 0,
        .entries = NULL
    };

    mp4p_atom_t stsz_atom = {
        .type = "stsz",
        .data = &stsz,
        .next = &stco_atom
    };

    mp4p_atom_t stbl_atom = {
        .type = "stbl",
        .subatoms = &stsz_atom
    };

    // this should find sample 0 in chunk 20
    uint64_t offs = mp4p_sample_offset(&stbl_atom, 20);

    XCTAssert(offs == 20000, @"Got %lld instead of expected 20000", offs);
}

- (void)test_findSample20PosInComplesStreamVariableChunks_GivesExpectedPosition {
    mp4p_stsc_entry_t entries[3] = {
        { 1, 5, 1 },
        { 3, 2, 2 },
        { 10, 3, 3 },
    };

    // subchunk: 7
    // off =

    mp4p_stco_entry_t stco_entries[] = {
        {.offset = 0},
        {.offset = 10000},
        {.offset = 20000},
        {.offset = 30000},
        {.offset = 40000},
        {.offset = 50000},
        {.offset = 60000},
        {.offset = 70000},
        {.offset = 80000},
    };

    mp4p_stsc_t stsc = {
        .number_of_entries = 3,
        .entries = entries
    };

    mp4p_atom_t stsc_atom = {
        .type = "stsc",
        .data = &stsc
    };

    mp4p_stco_t stco = {
        .number_of_entries = 1,
        .entries = stco_entries
    };

    mp4p_atom_t stco_atom = {
        .type = "stco",
        .data = &stco,
        .next = &stsc_atom
    };

    mp4p_stsz_t stsz = {
        .sample_size = 1000,
        .number_of_entries = 0,
        .entries = NULL
    };
    
    mp4p_atom_t stsz_atom = {
        .type = "stsz",
        .data = &stsz,
        .next = &stco_atom
    };
    
    mp4p_atom_t stbl_atom = {
        .type = "stbl",
        .subatoms = &stsz_atom
    };
    
    // this should find sample 0 in chunk 7
    uint64_t offs = mp4p_sample_offset(&stbl_atom, 20);
    
    XCTAssertEqual(offs, 70000);
}

//- (void)test_WriteMoovWithMetadataToBuffer_WrittenSizeMatchingCalculatedSize {
//    mp4p_atom_t *mp4file = mp4p_atom_new("ftyp");
//    mp4file->size = 32;
//    mp4p_atom_t *moov = mp4p_atom_new("moov");
//    moov->pos = 32;
//    mp4file->next = moov;
//    mp4p_atom_t *mdat = mp4p_atom_new("mdat");
//    moov->next = mdat;
//
//    mdat->data = "DataOfMdat";
//    mdat->pos = 200;
//    mdat->size = 18;
//
//    playItem_t *it = pl_item_alloc();
//
//    pl_append_meta(it, "title", "Title");
//    pl_append_meta(it, "artist", "Artist");
//    pl_append_meta(it, "album", "Album");
//    pl_append_meta(it, "my custom tag 1", "custom tag value 1");
//    pl_append_meta(it, "genre", "Folk");
//    pl_append_meta(it, "track", "5");
//    pl_append_meta(it, "numtracks", "15");
//    pl_append_meta(it, "disc", "3");
//    pl_append_meta(it, "numdiscs", "5");
//    pl_append_meta(it, "my custom tag 2", "custom tag value 2");
//
//    mp4p_atom_t *mp4file_tagged = mp4tagutil_modify_meta(mp4file, (DB_playItem_t *)it);
//
//    pl_item_unref (it);
//    mp4p_atom_dump (mp4file);
//
//    mp4p_atom_t *moov_modified = mp4p_atom_find(mp4file_tagged, "moov");
//
//    uint32_t size = mp4p_atom_to_buffer (moov_modified, NULL, 0);
//
//    XCTAssertNotEqual (size, 0);
//
//    char *buffer = malloc (size);
//    uint32_t written_size = mp4p_atom_to_buffer(moov_modified, buffer, size);
//
//    mp4p_atom_free_list (mp4file_tagged);
//    mp4p_atom_free_list (mp4file);
//
//    XCTAssertEqual (written_size, size);
//}

mp4p_atom_t *createFakeMP4File (void) {
    mp4p_atom_t *ftyp = mp4p_atom_new("ftyp");
    static uint8_t filler[24] = {0};
    ftyp->data = filler;
    ftyp->size = 24;

    mp4p_atom_t *moov = ftyp->next = mp4p_atom_new("moov");
    moov->pos = 24;
    moov->size = 8;

    mp4p_atom_t *mdat = moov->next = mp4p_atom_new("mdat");
    mdat->pos = 32;
    mdat->size = 1008;
    return ftyp;
}

//typedef struct {
//    mp4p_file_callbacks_t cb;
//    off_t pos;
//    off_t size;
//} fake_callbacks_t;
//
//static ssize_t _fake_read (struct mp4p_file_callbacks_s *stream, void *ptr, size_t size) {
//    fake_callbacks_t *cb = (fake_callbacks_t *)stream;
//    cb->pos += size;
//    return size;
//}
//static ssize_t _fake_write (struct mp4p_file_callbacks_s *stream, void *ptr, size_t size) {
//    fake_callbacks_t *cb = (fake_callbacks_t *)stream;
//    cb->pos += size;
//    return size;
//}
//static off_t _fake_seek (struct mp4p_file_callbacks_s *stream, off_t offset, int whence) {
//    fake_callbacks_t *cb = (fake_callbacks_t *)stream;
//    switch (whence) {
//        case SEEK_SET:
//            cb->pos = offset;
//            break;
//        case SEEK_CUR:
//            cb->pos += offset;
//            break;
//        case SEEK_END:
//            cb->pos = cb->size + offset;
//            break;
//        default:
//            return -1;
//    }
//    return cb->pos;
//}
//
//static off_t _fake_tell (struct mp4p_file_callbacks_s *stream) {
//    fake_callbacks_t *cb = (fake_callbacks_t *)stream;
//    return cb->pos;
//}
//
//static int _fake_truncate (struct mp4p_file_callbacks_s *stream, off_t length) {
//    fake_callbacks_t *cb = (fake_callbacks_t *)stream;
//    cb->size = length;
//    return 0;
//}
//
//static fake_callbacks_t _fake_file_cb = {
//    .cb.read = _fake_read,
//    .cb.write = _fake_write,
//    .cb.seek = _fake_seek,
//    .cb.tell = _fake_tell,
//    .cb.truncate = _fake_truncate,
//};
//
//- (void)test_SimulateWriteTags_GivesExpectedFileSize {
//    mp4p_atom_t *mp4file = createFakeMP4File();
//
//    fake_callbacks_t cb;
//    memcpy (&cb, &_fake_file_cb, sizeof (fake_callbacks_t));
//
//    cb.size = 1040;
//
//    playItem_t *it = pl_item_alloc();
//
//    pl_append_meta(it, "title", "Hello!");
//
//    mp4p_atom_t *mp4file_updated = mp4tagutil_modify_meta(mp4file, (DB_playItem_t *)it);
//    pl_item_unref (it);
//
//    int res = mp4p_update_metadata (&cb.cb, mp4file_updated);
//
//    XCTAssert (!res);
//    XCTAssertEqual(1134, cb.size);
//    mp4p_atom_free (mp4file);
//    mp4p_atom_free (mp4file_updated);
//}
//
//- (void)test_ReadMP4Opus_GivesExpectedFormatData {
//    char path[PATH_MAX];
//    snprintf (path, sizeof (path), "%s/TestData/opus.mp4", dbplugindir);
//    mp4p_file_callbacks_t *cb = mp4p_file_open_read (path);
//    mp4p_atom_t *mp4file = mp4p_open (cb);
//    mp4p_atom_t *opus = mp4p_atom_find(mp4file, "moov/trak/mdia/minf/stbl/stsd/Opus");
//    XCTAssertFalse(opus == NULL);
//    if (!opus) {
//        mp4p_file_close (cb);
//        return;
//    }
//    mp4p_Opus_t *Opus = opus->data;
//    XCTAssertEqual(48000, Opus->sample_rate);
//    mp4p_file_close (cb);
//}

- (void)test_SttsSampleDuration_1EntryMultipleSamples_ReturnsCorrectDuration {
    mp4p_stts_entry_t entry = {
        .sample_count = 1000,
        .sample_duration = 50000
    };

    mp4p_stts_t stts = {
        .number_of_entries = 1,
        .entries = &entry
    };

    mp4p_atom_t atom = {
        .data = &stts
    };

    uint32_t mp4sample = mp4p_stts_sample_duration (&atom, 20);

    XCTAssertEqual (mp4sample, 50000);
}

- (void)test_SttsMP4SampleContainingSample_1EntryMultipleSamples_ReturnsCorrectMP4Sample {
    mp4p_stts_entry_t entry = {
        .sample_count = 1000,
        .sample_duration = 50000
    };

    mp4p_stts_t stts = {
        .number_of_entries = 1,
        .entries = &entry
    };

    mp4p_atom_t atom = {
        .data = &stts
    };

    uint64_t startsample = 0;
    uint32_t mp4sample = mp4p_stts_mp4sample_containing_sample (&atom, 1000000, &startsample);

    XCTAssertEqual (mp4sample, 20);
    XCTAssertEqual (startsample, 1000000);
}

- (void)test_SttsMP4SampleContainingSample_2EntryMultipleSamples_ReturnsCorrectMP4Sample {
    mp4p_stts_entry_t entries[] = {
        {
            .sample_count = 10,
            .sample_duration = 50000
        },
        {
            .sample_count = 10,
            .sample_duration = 50000
        },
    };

    mp4p_stts_t stts = {
        .number_of_entries = 2,
        .entries = entries
    };

    mp4p_atom_t atom = {
        .data = &stts
    };

    uint64_t startsample = 0;
    uint32_t mp4sample = mp4p_stts_mp4sample_containing_sample (&atom, 620000, &startsample);

    XCTAssertEqual (mp4sample, 12);
    XCTAssertEqual (startsample, 600000);
}

#pragma mark - Files in memory

typedef struct {
    const uint8_t *bytes;
    off_t length;
    off_t pos;
    int reads_left; // reading fails after that, so that an endless loop ends
} memory_file_t;

static ssize_t
_memory_read (mp4p_file_callbacks_t *stream, void *ptr, size_t size) {
    memory_file_t *file = stream->ptrhandle;
    if (file->reads_left-- <= 0 || file->pos >= file->length) {
        return 0;
    }
    size_t available = (size_t)(file->length - file->pos);
    if (size > available) {
        size = available;
    }
    memcpy (ptr, file->bytes + file->pos, size);
    file->pos += size;
    return size;
}

static off_t
_memory_seek (mp4p_file_callbacks_t *stream, off_t offset, int whence) {
    memory_file_t *file = stream->ptrhandle;
    file->pos = offset + (whence == SEEK_CUR ? file->pos : whence == SEEK_END ? file->length : 0);
    return file->pos;
}

static off_t
_memory_tell (mp4p_file_callbacks_t *stream) {
    memory_file_t *file = stream->ptrhandle;
    return file->pos;
}

static NSData *
_atom_with_size (uint32_t size, const char *type, NSData *content) {
    uint8_t header[8] = { size >> 24, (size >> 16) & 0xff, (size >> 8) & 0xff, size & 0xff };
    memcpy (header + 4, type, 4);
    NSMutableData *data = [NSMutableData dataWithBytes:header length:8];
    [data appendData:content];
    return data;
}

static NSData *
_atom (const char *type, NSData *content) {
    return _atom_with_size ((uint32_t)content.length + 8, type, content);
}

static NSData *
_join (NSArray<NSData *> *parts) {
    NSMutableData *data = [NSMutableData new];
    for (NSData *part in parts) {
        [data appendData:part];
    }
    return data;
}

static mp4p_atom_t *
_open (NSData *data) {
    memory_file_t file = { .bytes = data.bytes, .length = data.length, .reads_left = 1000 };
    mp4p_file_callbacks_t callbacks = {
        .ptrhandle = &file,
        .read = _memory_read,
        .seek = _memory_seek,
        .tell = _memory_tell,
    };
    return mp4p_open (&callbacks);
}

/// The types and sizes of the atoms, like "ftyp:16 moov:100(mvhd:92)"
static NSString *
_description (mp4p_atom_t *atoms) {
    NSMutableArray<NSString *> *items = [NSMutableArray new];
    for (mp4p_atom_t *atom = atoms; atom && items.count < 20; atom = atom->next) {
        NSString *subatoms = atom->subatoms ? [NSString stringWithFormat:@"(%@)", _description (atom->subatoms)] : @"";
        [items addObject:[NSString stringWithFormat:@"%.4s:%u%@", atom->type, atom->size, subatoms]];
    }
    return [items componentsJoinedByString:@" "];
}

- (void)test_open_lastAtomReachesToEndOfFile_isLoadedOnceWithSizeZero {
    NSData *ftyp = _atom ("ftyp", [NSMutableData dataWithLength:8]);
    NSData *moov = _atom ("moov", _atom ("test", [NSMutableData dataWithLength:4]));
    NSData *audio = [@"0000testaudiodata" dataUsingEncoding:NSASCIIStringEncoding];

    mp4p_atom_t *atoms = _open (_join (@[ftyp, moov, _atom_with_size (0, "mdat", audio)]));
    XCTAssertEqualObjects (_description (atoms), @"ftyp:16 moov:20(test:12) mdat:0");
    mp4p_atom_free_list (atoms);

    // also without content, and of a type which is otherwise loaded into memory
    atoms = _open (_join (@[ftyp, moov, _atom_with_size (0, "mdat", [NSData new])]));
    XCTAssertEqualObjects (_description (atoms), @"ftyp:16 moov:20(test:12) mdat:0");
    mp4p_atom_free_list (atoms);

    atoms = _open (_join (@[ftyp, moov, _atom_with_size (0, "test", audio)]));
    XCTAssertEqualObjects (_description (atoms), @"ftyp:16 moov:20(test:12) test:0");
    mp4p_atom_free_list (atoms);
}

- (void)test_open_lastAtomHas64BitSize_isLoadedOnceWithSizeOne {
    NSData *ftyp = _atom ("ftyp", [NSMutableData dataWithLength:8]);
    NSData *content = [@"\0\0\0\0\0\0\0\x20" "atoms like this" dataUsingEncoding:NSASCIIStringEncoding];
    mp4p_atom_t *atoms = _open (_join (@[ftyp, _atom_with_size (1, "mdat", content)]));
    XCTAssertEqualObjects (_description (atoms), @"ftyp:16 mdat:1");
    mp4p_atom_free_list (atoms);
}

- (void)test_open_atomSizeIsSmallerThanItsHeader_loadingEndsThere {
    NSData *ftyp = _atom ("ftyp", [NSMutableData dataWithLength:8]);
    for (uint32_t size = 2; size < 8; size++) {
        mp4p_atom_t *atoms = _open (_join (@[ftyp, _atom_with_size (size, "test", [NSMutableData dataWithLength:20])]));
        XCTAssertEqualObjects (_description (atoms), @"ftyp:16", @"%u", size);
        mp4p_atom_free_list (atoms);
    }
}

- (void)test_open_subatomSizeIsSmallerThanItsHeader_nextAtomOfParentIsLoaded {
    NSData *mdat = _atom ("mdat", [NSMutableData dataWithLength:4]);
    NSData *first = _atom ("test", [NSMutableData dataWithLength:4]);
    for (uint32_t size = 0; size < 8; size++) {
        for (NSString *type in @[@"test", @"stsz", @"mdat"]) {
            NSData *child = _atom_with_size (size, type.UTF8String, [NSMutableData dataWithLength:20]);
            mp4p_atom_t *atoms = _open (_join (@[_atom ("moov", _join (@[first, child])), mdat]));
            XCTAssertEqualObjects (_description (atoms), @"moov:48(test:12) mdat:12", @"%u %@", size, type);
            mp4p_atom_free_list (atoms);
        }
    }
}

#pragma mark - Samples of one size

- (void)test_open_samplesOfOneSize_areFoundAndWrittenBack {
    const uint8_t stsz_bytes[] = { 0, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3 };
    const uint8_t stsc_bytes[] = { 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0, 1 };
    const uint8_t stco_bytes[] = { 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0 };
    NSData *file = _atom ("stbl", _join (@[
        _atom ("stsz", [NSData dataWithBytes:stsz_bytes length:sizeof (stsz_bytes)]),
        _atom ("stsc", [NSData dataWithBytes:stsc_bytes length:sizeof (stsc_bytes)]),
        _atom ("stco", [NSData dataWithBytes:stco_bytes length:sizeof (stco_bytes)]),
    ]));
    mp4p_atom_t *stbl = _open (file);
    mp4p_stsz_t *stsz = mp4p_atom_find (stbl, "stbl/stsz")->data;
    XCTAssertEqual (stsz->number_of_entries, 3);
    XCTAssertEqual (mp4p_sample_size (stbl, 2), 100);
    XCTAssertEqual (mp4p_sample_offset (stbl, 2), 256 + 200);

    mp4p_atom_update_size (stbl);
    NSMutableData *written = [NSMutableData dataWithLength:stbl->size];
    XCTAssertEqual (mp4p_atom_to_buffer (stbl, written.mutableBytes, stbl->size), stbl->size);
    XCTAssertEqualObjects (written, file);
    mp4p_atom_free_list (stbl);
}

@end
